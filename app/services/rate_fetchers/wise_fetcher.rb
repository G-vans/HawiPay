module RateFetchers
  class WiseFetcher < BaseFetcher
    BASE_URL = "https://api.transferwise.com/v1/rates".freeze

    def initialize(source_currency: "GBP", destination_currency: "KES")
      @source_currency = source_currency
      @destination_currency = destination_currency
      @api_key = ENV["WISE_API_KEY"]
    end

    def call
      return stubbed_result if @api_key.blank?

      with_fallback do
        response = http_client.get(BASE_URL, source: @source_currency, target: @destination_currency) do |req|
          req.headers["Authorization"] = "Bearer #{@api_key}"
          req.headers["User-Agent"] = "HawiPay/1.0"
        end

        raise FetchError, "Wise API #{response.status}" unless response.success?

        payload = JSON.parse(response.body)
        rate_payload = Array(payload).first
        raise FetchError, "Wise payload empty" unless rate_payload

        mid_rate = BigDecimal(rate_payload.fetch("rate").to_s)
        fee_flat_cents = estimated_fee_flat_cents
        fee_percent = estimated_fee_percent
        effective_rate = apply_fees(mid_rate, fee_flat_cents, fee_percent)

        Result.new(
          provider: "wise",
          source_currency: @source_currency,
          destination_currency: @destination_currency,
          rate: mid_rate,
          fee_flat_cents: fee_flat_cents,
          fee_percent: fee_percent,
          effective_rate: effective_rate,
          recorded_at: timestamp,
          raw_payload: rate_payload
        )
      end
    end

    private

    def estimated_fee_flat_cents
      ENV.fetch("WISE_FEE_FLAT_CENTS", 150).to_i
    end

    def estimated_fee_percent
      BigDecimal(ENV.fetch("WISE_FEE_PERCENT", 0.45).to_s)
    end

    def apply_fees(rate, fee_flat_cents, fee_percent)
      rate - (rate * fee_percent / 100) - BigDecimal(fee_flat_cents) / 100
    end

    def stubbed_result
      Result.new(
        provider: "wise",
        source_currency: @source_currency,
        destination_currency: @destination_currency,
        rate: BigDecimal("166.25"),
        fee_flat_cents: 150,
        fee_percent: BigDecimal("0.45"),
        effective_rate: BigDecimal("165.55"),
        recorded_at: timestamp,
        raw_payload: { simulated: true }
      )
    end
  end
end
