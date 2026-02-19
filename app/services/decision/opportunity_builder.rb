module Decision
  class OpportunityBuilder
    Opportunity = Struct.new(
      :provider,
      :source_currency,
      :destination_currency,
      :effective_rate,
      :savings_bps,
      :summary,
      :details,
      keyword_init: true
    )

    def initialize(rates)
      @rates = rates.compact
    end

    def call
      return nil if @rates.blank?

      ranked = @rates.sort_by(&:effective_rate).reverse
      best = ranked.first
      baseline = ranked[1..]&.map(&:effective_rate)&.then { |vals| vals.presence && (vals.sum / vals.size) }
      savings_bps = if baseline.present?
                      ((best.effective_rate - baseline) / baseline * 10_000).round(2)
                    else
                      0
                    end

      Opportunity.new(
        provider: best.provider,
        source_currency: best.source_currency,
        destination_currency: best.destination_currency,
        effective_rate: best.effective_rate,
        savings_bps: savings_bps,
        summary: "#{best.provider.upcase} is currently best with effective rate #{best.effective_rate}",
        details: build_details(ranked, savings_bps)
      )
    end

    private

    def build_details(ranked, savings_bps)
      {
        compared_providers: ranked.map do |rate|
          {
            provider: rate.provider,
            effective_rate: rate.effective_rate,
            fee_percent: rate.fee_percent,
            fee_flat_cents: rate.fee_flat_cents
          }
        end,
        savings_bps: savings_bps
      }
    end
  end
end
