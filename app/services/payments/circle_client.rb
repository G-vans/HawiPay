module Payments
  class CircleClient
    API_BASE = ENV.fetch("CIRCLE_API_BASE", "https://api.circle.com").freeze

    def initialize(api_key: ENV["CIRCLE_API_KEY"], profile_id: ENV["CIRCLE_PROFILE_ID"], destination_address: ENV["CIRCLE_DESTINATION_ADDRESS"], destination_chain: ENV.fetch("CIRCLE_DESTINATION_CHAIN", "ETH"))
      @api_key = api_key
      @profile_id = profile_id
      @destination_address = destination_address
      @destination_chain = destination_chain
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
        idempotencyKey: "hawipay-#{execution.id}-#{execution.created_at.to_i}",
        source: source_wallet,
        destination: destination_payload(execution),
        amount: {
          amount: format_amount(execution.amount_cents),
          currency: execution.source_currency
        },
        toAmount: {
          currency: execution.destination_currency
        },
        description: "HawiPay payout #{execution.corridor.currency_pair}"
      }
    end

    def source_wallet
      {
        type: "wallet",
        id: @profile_id.presence || ENV.fetch("CIRCLE_SOURCE_WALLET_ID", "demo-wallet")
      }
    end

    def destination_payload(execution)
      metadata = execution.corridor&.metadata || {}
      destination = metadata.with_indifferent_access[:circle_destination] || {}

      if destination[:type] == "wallet"
        { type: "wallet", id: destination[:id] }
      else
        {
          type: "blockchain",
          address: destination[:address].presence || @destination_address || "demo-address",
          chain: destination[:chain].presence || @destination_chain
        }
      end
    end

    def format_amount(cents)
      (cents / 100.0).round(2)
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
