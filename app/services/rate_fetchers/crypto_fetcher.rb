module RateFetchers
  class CryptoFetcher < BaseFetcher
    COINGECKO_URL = "https://api.coingecko.com/api/v3/simple/price".freeze
    FX_URL = "https://api.exchangerate.host/latest".freeze

    def initialize(source_currency: "GBP", destination_currency: "KES")
      @source_currency = source_currency
      @destination_currency = destination_currency
    end

    def call
      with_fallback do
        usdc_vs_dest = fetch_usdc_price
        fx_pair = fetch_fx_pair

        rate = fx_pair * usdc_vs_dest
        fee_flat_cents = 50
        fee_percent = BigDecimal("0.2")
        effective_rate = apply_fees(rate, fee_flat_cents, fee_percent)

        Result.new(
          provider: "crypto",
          source_currency: @source_currency,
          destination_currency: @destination_currency,
          rate: rate,
          fee_flat_cents: fee_flat_cents,
          fee_percent: fee_percent,
          effective_rate: effective_rate,
          recorded_at: timestamp,
          raw_payload: {
            usdc_vs_destination: usdc_vs_dest,
            fx_pair: fx_pair
          }
        )
      end
    end

    private

    def fetch_usdc_price
      response = http_client.get(COINGECKO_URL, ids: "usd-coin", vs_currencies: @destination_currency.downcase)
      raise FetchError, "CoinGecko #{response.status}" unless response.success?

      body = JSON.parse(response.body)
      price = body.dig("usd-coin", @destination_currency.downcase)
      raise FetchError, "CoinGecko missing price" unless price

      BigDecimal(price.to_s)
    end

    def fetch_fx_pair
      response = http_client.get(FX_URL, base: @source_currency, symbols: "USD")
      raise FetchError, "FX API #{response.status}" unless response.success?

      body = JSON.parse(response.body)
      rate = body.dig("rates", "USD")
      raise FetchError, "FX API missing rate" unless rate

      BigDecimal(rate.to_s)
    end

    def apply_fees(rate, fee_flat_cents, fee_percent)
      rate - (rate * fee_percent / 100) - BigDecimal(fee_flat_cents) / 100
    end

    def stubbed_result
      Result.new(
        provider: "crypto",
        source_currency: @source_currency,
        destination_currency: @destination_currency,
        rate: BigDecimal("167.80"),
        fee_flat_cents: 50,
        fee_percent: BigDecimal("0.2"),
        effective_rate: BigDecimal("167.20"),
        recorded_at: timestamp,
        raw_payload: { simulated: true }
      )
    end
  end
end
