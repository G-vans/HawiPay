module Api
  module V1
    class OpportunityPresenter
      def initialize(opportunity)
        @opportunity = opportunity
      end

      def as_json(*_args)
        return {} unless @opportunity

        {
          provider: @opportunity.provider,
          source_currency: @opportunity.source_currency,
          destination_currency: @opportunity.destination_currency,
          effective_rate: @opportunity.effective_rate.to_f,
          savings_bps: @opportunity.savings_bps,
          percentile_rank: @opportunity.percentile_rank,
          volatility_bps: @opportunity.volatility_bps,
          threshold_rate: @opportunity.threshold_rate,
          threshold_hit: @opportunity.threshold_hit,
          summary: @opportunity.summary,
          details: @opportunity.details
        }
      end
    end
  end
end
