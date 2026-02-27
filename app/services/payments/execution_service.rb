module Payments
  class ExecutionService
    def initialize(corridor:, amount_cents:, source_currency:, destination_currency:, route: "circle_x402", client: Payments::CircleClient.new, initiated_by: "agent", auto_initiated: true, policy_gate: Payments::PolicyGate)
      @corridor = corridor
      @amount_cents = amount_cents
      @source_currency = source_currency
      @destination_currency = destination_currency
      @route = route
      @client = client
      @initiated_by = initiated_by
      @auto_initiated = auto_initiated
      @policy_gate = policy_gate
    end

    def call
      policy_result = enforce_policy!

      execution = @corridor.payment_executions.create!(
        amount_cents: @amount_cents,
        source_currency: @source_currency,
        destination_currency: @destination_currency,
        route: @route,
        request_payload: request_payload,
        initiated_by: @initiated_by,
        requires_manual_approval: policy_result.requires_manual_approval,
        policy_flags: policy_result.flags
      )

      return execution if execution.requires_manual_approval?

      response = @client.submit_transfer(execution)
      execution.update!(
        status: response.fetch(:status, "submitted"),
        external_id: response[:external_id],
        response_payload: response[:response_payload] || {}
      )

      schedule_callback(execution, response)
      execution
    rescue Payments::PolicyGate::Violation => e
      raise Payments::ExecutionError, e.message
    rescue StandardError => e
      execution&.update!(status: :failed, error_message: e.message)
      raise
    end

    private

    def enforce_policy!
      @policy_gate.new(amount_cents: @amount_cents, auto_initiated: @auto_initiated, corridor: @corridor).call
    end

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
