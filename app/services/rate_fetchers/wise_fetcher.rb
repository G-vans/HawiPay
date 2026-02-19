module RateFetchers
  class WiseFetcher < BaseFetcher
    def initialize(source_currency: "GBP", destination_currency: "KES")
      @source_currency = source_currency
      @destination_currency = destination_currency
    end

    def call
      # TODO: Replace with real Wise API call + fees breakdown
      Result.new(
        provider: "wise",
        source_currency: @source_currency,
        destination_currency: @destination_currency,
        rate: BigDecimal("166.25"),
        fee_flat_cents: 150,
        fee_percent: 0.45,
        effective_rate: BigDecimal("165.55"),
        raw_payload: { simulated: true, fetched_at: timestamp }
      )
    end
  end
end
