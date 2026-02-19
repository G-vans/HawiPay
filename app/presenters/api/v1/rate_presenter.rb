module Api
  module V1
    class RatePresenter
      def initialize(rate_snapshot)
        @rate_snapshot = rate_snapshot
      end

      def as_json(*_args)
        {
          provider: @rate_snapshot.provider,
          source_currency: @rate_snapshot.source_currency,
          destination_currency: @rate_snapshot.destination_currency,
          rate: @rate_snapshot.rate.to_f,
          effective_rate: @rate_snapshot.effective_rate.to_f,
          fee_flat_cents: @rate_snapshot.fee_flat_cents,
          fee_percent: @rate_snapshot.fee_percent.to_f,
          recorded_at: @rate_snapshot.recorded_at.iso8601
        }
      end
    end
  end
end
