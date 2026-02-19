module RateFetchers
  class CryptoFetcher < BaseFetcher
    def initialize(source_currency: "GBP", destination_currency: "KES")
      @source_currency = source_currency
      @destination_currency = destination_currency
    end

    def call
      # TODO: Pull USDC/USDT price via on-chain oracle or DEX aggregator
      Result.new(
        provider: "crypto",
        source_currency: @source_currency,
        destination_currency: @destination_currency,
        rate: BigDecimal("167.80"),
        fee_flat_cents: 50,
        fee_percent: 0.2,
        effective_rate: BigDecimal("167.20"),
        raw_payload: { simulated: true, fetched_at: timestamp }
      )
    end
  end
end
