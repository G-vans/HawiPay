module RateFetchers
  class MpesaFetcher < BaseFetcher
    def initialize(source_currency: "GBP", destination_currency: "KES", endpoint: ENV["MPESA_RATES_URL"])
      @source_currency = source_currency
      @destination_currency = destination_currency
      @endpoint = endpoint
      @token = ENV["MPESA_RATES_TOKEN"]
    end

    def call
      return stubbed_result if @endpoint.blank?

      with_fallback do
        response = http_client.get(@endpoint) do |req|
          req.headers["Authorization"] = "Bearer #{@token}" if @token.present?
          req.headers["User-Agent"] = "HawiPay/1.0"
        end
        raise FetchError, "M-Pesa API #{response.status}" unless response.success?

        payload = JSON.parse(response.body)
        rate_payload = extract_payload(payload)
        mid_rate = BigDecimal(rate_payload.fetch("rate").to_s)
        fee_flat_cents = rate_payload.fetch("fee_flat_cents", 250).to_i
        fee_percent = BigDecimal(rate_payload.fetch("fee_percent", 0.8).to_s)
        effective_rate = apply_fees(mid_rate, fee_flat_cents, fee_percent)

        Result.new(
          provider: "mpesa",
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

    def extract_payload(payload)
      return payload.fetch("data") if payload.is_a?(Hash) && payload.key?("data")
      return payload.first if payload.is_a?(Array)

      payload
    end

    def apply_fees(rate, fee_flat_cents, fee_percent)
      rate - (rate * fee_percent / 100) - BigDecimal(fee_flat_cents) / 100
    end

    def stubbed_result
      Result.new(
        provider: "mpesa",
        source_currency: @source_currency,
        destination_currency: @destination_currency,
        rate: BigDecimal("164.10"),
        fee_flat_cents: 250,
        fee_percent: BigDecimal("0.8"),
        effective_rate: BigDecimal("162.70"),
        recorded_at: timestamp,
        raw_payload: { simulated: true }
      )
    end
  end
end
