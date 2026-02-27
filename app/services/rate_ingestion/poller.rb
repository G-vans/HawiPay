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
      results = []
      @fetchers.each do |provider, fetcher|
        started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
        begin
          snapshot = fetcher.call(source_currency: @source_currency, destination_currency: @destination_currency)
          results << persist_snapshot(snapshot)
          emit_poll_metric(provider: provider, status: :persisted, duration_ms: elapsed_ms(started_at))
        rescue StandardError => e
          Rails.logger.error("[RateIngestion::Poller] #{fetcher.name} failed: #{e.message}")
          emit_poll_metric(provider: provider, status: :error, duration_ms: elapsed_ms(started_at), error_class: e.class.name, error_message: e.message)
        end
      end
      results.compact
    end

    private

    def persist_snapshot(result)
      snapshot = RateSnapshot.create!(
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

      RateSnapshots::AnalyticsCalculator.call(snapshot)
    end

    def emit_poll_metric(provider:, **payload)
      base_payload = {
        provider: provider,
        source_currency: @source_currency,
        destination_currency: @destination_currency
      }.merge(payload)
      ActiveSupport::Notifications.instrument("rate_ingestion.poller", base_payload)
    end

    def elapsed_ms(started_at)
      ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at) * 1000).round(2)
    end
  end
end
