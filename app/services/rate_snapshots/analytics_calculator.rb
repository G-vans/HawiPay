module RateSnapshots
  class AnalyticsCalculator
    LOOKBACK = 24.hours

    class << self
      def call(snapshot)
        new(snapshot).call
      end
    end

    def initialize(snapshot)
      @snapshot = snapshot
    end

    def call
      history = historical_scope.pluck(:effective_rate).map { |rate| BigDecimal(rate.to_s) }
      return snapshot unless history.any?

      percentile = percentile_for(snapshot.effective_rate, history)
      volatility = volatility_bps(history)
      baseline = baseline_rate

      snapshot.update!(
        percentile_rank: percentile,
        volatility_bps: volatility,
        baseline_effective_rate: baseline
      )

      snapshot
    end

    private

    attr_reader :snapshot

    def historical_scope
      RateSnapshot.where(provider: snapshot.provider, source_currency: snapshot.source_currency, destination_currency: snapshot.destination_currency)
                  .where(recorded_at: (LOOKBACK.ago..snapshot.recorded_at))
    end

    def percentile_for(value, dataset)
      return nil if dataset.empty?

      sorted = dataset.sort
      rank = sorted.count { |v| v <= value }
      ((rank.to_f / sorted.size) * 100).round(2)
    end

    def volatility_bps(dataset)
      return nil if dataset.size < 2

      min, max = dataset.minmax
      return 0 if min.zero?

      (((max - min) / min) * 10_000).round(2)
    end

    def baseline_rate
      RateSnapshot.where.not(id: snapshot.id)
                  .where(source_currency: snapshot.source_currency, destination_currency: snapshot.destination_currency)
                  .where(provider: RateIngestion::Poller::FETCHERS.keys)
                  .where("recorded_at >= ?", LOOKBACK.ago)
                  .average(:effective_rate)&.to_d
    end
  end
end
