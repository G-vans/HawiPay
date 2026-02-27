module Payments
  class PolicyGate
    class Violation < StandardError
      attr_reader :code

      def initialize(code, message)
        super(message)
        @code = code
      end
    end

    PolicyResult = Struct.new(:requires_manual_approval, :flags, keyword_init: true)

    def initialize(amount_cents:, auto_initiated:, corridor: nil)
      @amount_cents = amount_cents.to_i
      @auto_initiated = auto_initiated
      @corridor = corridor
    end

    def call
      flags = {}

      if auto_initiated? && amount_cents > max_auto_amount
        flags[:auto_cap_exceeded] = amount_cents
        raise Violation.new(:auto_cap, "Amount exceeds auto-execution cap")
      end

      if amount_cents > manual_confirmation_threshold
        flags[:manual_confirmation_required] = amount_cents
      end

      if daily_total + amount_cents > daily_cap
        flags[:daily_cap_hit] = daily_total + amount_cents
        raise Violation.new(:daily_cap, "Daily transfer cap exceeded")
      end

      PolicyResult.new(
        requires_manual_approval: flags.key?(:manual_confirmation_required),
        flags: flags
      )
    end

    private

    attr_reader :amount_cents, :corridor

    def auto_initiated?
      @auto_initiated
    end

    def max_auto_amount
      ENV.fetch("CIRCLE_MAX_AUTO_AMOUNT_CENTS", 100_00).to_i
    end

    def manual_confirmation_threshold
      ENV.fetch("CIRCLE_MANUAL_CONFIRM_THRESHOLD_CENTS", 2_000_00).to_i
    end

    def daily_cap
      ENV.fetch("CIRCLE_DAILY_CAP_CENTS", 10_000_00).to_i
    end

    def daily_total
      @daily_total ||= PaymentExecution.today.sum(:amount_cents)
    end
  end
end
