module RateIngestion
  class Poller
    DEFAULT_PAIR = %w[GBP KES].freeze
    FETCHERS = {
      "wise" => RateFetchers::WiseFetcher,
      "mpesa" => RateFetchers::MpesaFetcher,
      "crypto" => RateFetchers::CryptoFetcher
    }.freeze

    class << self
      def call(...)
        new(...).call
      end
    end

    def initialize(source_currency: DEFAULT_PAIR.first, destination_currency: DEFAULT_PAIR.last, fetchers: FETCHERS)
      @source_currency = source_currency
      @destination_currency = destination_currency
      @fetchers = fetchers
    end

    def call
      @fetchers.filter_map do |_provider, fetcher|
        persist_snapshot(fetcher.call(source_currency: @source_currency, destination_currency: @destination_currency))
      rescue StandardError => e
        Rails.logger.error("[RateIngestion::Poller] #{fetcher.name} failed: #{e.message}")
        nil
      end
    end

    private

    def persist_snapshot(result)
      RateSnapshot.create!(
        provider: result.provider,
        source_currency: result.source_currency,
        destination_currency: result.destination_currency,
        rate: result.rate,
        fee_flat_cents: result.fee_flat_cents,
        fee_percent: result.fee_percent,
        effective_rate: result.effective_rate,
        recorded_at: result.recorded_at || Time.current,
        raw_payload: result.raw_payload
      )
    end
  end
end
