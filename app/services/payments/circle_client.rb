module Payments
  class CircleClient
    API_BASE = ENV.fetch("CIRCLE_API_BASE", "https://api.circle.com").freeze

    def initialize(api_key: ENV["CIRCLE_API_KEY"], profile_id: ENV["CIRCLE_PROFILE_ID"])
      @api_key = api_key
      @profile_id = profile_id
    end

    def submit_transfer(execution)
      return stub_response(execution) if @api_key.blank?

      response = http_client.post("/v1/businessAccount/transfer") do |req|
        req.headers["Authorization"] = "Bearer #{@api_key}"
        req.headers["Content-Type"] = "application/json"
        req.body = build_body(execution).to_json
      end

      raise Payments::ExecutionError, "Circle #{response.status}" unless response.success?

      body = response.body.is_a?(Hash) ? response.body : JSON.parse(response.body)
      {
        status: "submitted",
        external_id: body.dig("data", "id") || SecureRandom.uuid,
        response_payload: body
      }
    rescue StandardError => e
      raise Payments::ExecutionError, e.message
    end

    private

    def http_client
      @http_client ||= Faraday.new(API_BASE) do |conn|
        conn.response :json, content_type: /json/
        conn.adapter Faraday.default_adapter
      end
    end

    def build_body(execution)
      {
        idempotencyKey: "hawipay-#{execution.id}",
        source: { type: "wallet", id: @profile_id || "demo-wallet" },
        destination: { type: "blockchain", address: "demo-address" },
        amount: {
          amount: (execution.amount_cents / 100.0).round(2),
          currency: execution.source_currency
        }
      }
    end

    def stub_response(execution)
      {
        status: "submitted",
        external_id: "stub-#{SecureRandom.uuid}",
        response_payload: {
          simulated: true,
          submitted_at: Time.current.iso8601,
          amount: execution.amount_cents,
          source_currency: execution.source_currency,
          destination_currency: execution.destination_currency
        }
      }
    end
  end
end
