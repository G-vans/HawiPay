module RateFetchers
  class MpesaFetcher < BaseFetcher
    def initialize(source_currency: "GBP", destination_currency: "KES")
      @source_currency = source_currency
      @destination_currency = destination_currency
    end

    def call
      # TODO: Hook into Safaricom Daraja or partner aggregator API
      Result.new(
        provider: "mpesa",
        source_currency: @source_currency,
        destination_currency: @destination_currency,
        rate: BigDecimal("164.10"),
        fee_flat_cents: 250,
        fee_percent: 0.8,
        effective_rate: BigDecimal("162.70"),
        raw_payload: { simulated: true, fetched_at: timestamp }
      )
    end
  end
end
