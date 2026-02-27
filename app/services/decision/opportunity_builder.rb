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
      :percentile_rank,
      :volatility_bps,
      :threshold_rate,
      :threshold_hit,
      keyword_init: true
    )

    DEFAULT_LOOKBACK_HOURS = 24

    # Rates should represent one corridor (e.g., GBP→KES). Corridor metadata controls
    # alert semantics: threshold_rate determines when an alert should upgrade from "nice to know"
    # to "actionable". Future corridors (e.g., USD→KES) can carry different thresholds without
    # changing the agent logic — this builder simply enriches the opportunity payload to tell
    # the downstream alert layer whether the policy line was crossed.
    def initialize(rates, corridor: nil, lookback_hours: DEFAULT_LOOKBACK_HOURS)
      @rates = rates.compact
      @corridor = corridor
      @lookback_hours = lookback_hours
    end

    def call
      return nil if @rates.blank?

      ranked = @rates.sort_by(&:effective_rate).reverse
      best = ranked.first
      baseline = best.baseline_effective_rate || compute_baseline(ranked)
      savings_bps = compute_savings(best.effective_rate, baseline)

      Opportunity.new(
        provider: best.provider,
        source_currency: best.source_currency,
        destination_currency: best.destination_currency,
        effective_rate: best.effective_rate,
        savings_bps: savings_bps,
        summary: build_summary(best, savings_bps),
        details: build_details(ranked, savings_bps, baseline),
        percentile_rank: best.percentile_rank,
        volatility_bps: best.volatility_bps,
        threshold_rate: corridor_threshold,
        threshold_hit: threshold_hit?(best.effective_rate)
      )
    end

    private

    attr_reader :corridor, :lookback_hours

    def compute_baseline(ranked)
      candidates = ranked[1..]&.map(&:effective_rate)
      return nil unless candidates.present?

      candidates.sum / candidates.size
    end

    def compute_savings(effective_rate, baseline)
      return 0 unless baseline.present? && baseline.positive?

      ((effective_rate - baseline) / baseline * 10_000).round(2)
    end

    def build_summary(best, savings_bps)
      base = "#{best.provider.upcase} best at #{best.effective_rate.to_f.round(4)} KES"
      base += " (#{savings_bps} bps over avg)" if savings_bps.nonzero?
      if threshold_hit?(best.effective_rate)
        base += " • Threshold met"
      end
      base
    end

    def build_details(ranked, savings_bps, baseline)
      {
        compared_providers: ranked.map do |rate|
          {
            provider: rate.provider,
            effective_rate: rate.effective_rate,
            fee_percent: rate.fee_percent,
            fee_flat_cents: rate.fee_flat_cents,
            percentile_rank: rate.percentile_rank,
            volatility_bps: rate.volatility_bps
          }
        end,
        savings_bps: savings_bps,
        baseline_effective_rate: baseline,
        history_window_hours: lookback_hours
      }
    end

    def corridor_threshold
      corridor&.threshold_rate
    end

    def threshold_hit?(effective_rate)
      threshold = corridor_threshold
      return false if threshold.blank?

      effective_rate.to_f >= threshold.to_f
    end
  end
end
