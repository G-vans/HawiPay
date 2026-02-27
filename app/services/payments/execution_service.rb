module Payments
  class ExecutionService
    def initialize(corridor:, amount_cents:, source_currency:, destination_currency:, route: "circle_x402", client: Payments::CircleClient.new)
      @corridor = corridor
      @amount_cents = amount_cents
      @source_currency = source_currency
      @destination_currency = destination_currency
      @route = route
      @client = client
    end

    def call
      execution = @corridor.payment_executions.create!(
        amount_cents: @amount_cents,
        source_currency: @source_currency,
        destination_currency: @destination_currency,
        route: @route,
        request_payload: request_payload
      )

      response = @client.submit_transfer(execution)
      execution.update!(
        status: response.fetch(:status, "submitted"),
        external_id: response[:external_id],
        response_payload: response[:response_payload] || {}
      )

      schedule_callback(execution, response)
      execution
    rescue StandardError => e
      execution&.update!(status: :failed, error_message: e.message)
      raise
    end

    private

    def request_payload
      {
        amount_cents: @amount_cents,
        source_currency: @source_currency,
        destination_currency: @destination_currency,
        route: @route
      }
    end

    def schedule_callback(execution, _response)
      delay_seconds = ENV.fetch("CIRCLE_CALLBACK_DELAY_SECONDS", 8).to_i
      ::CircleCallbackJob.set(wait: delay_seconds.seconds).perform_later(execution.id)
    end
  end
end
