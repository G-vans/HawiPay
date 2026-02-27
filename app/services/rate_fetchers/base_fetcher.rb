require "faraday"
require "json"

module RateFetchers
  class FetchError < StandardError; end

  class BaseFetcher
    Result = Struct.new(
      :provider,
      :source_currency,
      :destination_currency,
      :rate,
      :fee_flat_cents,
      :fee_percent,
      :effective_rate,
      :recorded_at,
      :raw_payload,
      keyword_init: true
    )

    class << self
      def call(*args, **kwargs)
        new(*args, **kwargs).call
      end
    end

    def call
      raise NotImplementedError, "subclasses must implement #call"
    end

    protected

    def timestamp
      @timestamp ||= Time.current
    end

    def http_client
      @http_client ||= Faraday.new do |conn|
        conn.options.open_timeout = 2
        conn.options.timeout = 5
        conn.request :retry,
          max: 3,
          interval: 0.25,
          interval_randomness: 0.5,
          backoff_factor: 2,
          retry_statuses: [429, 500, 502, 503, 504]
        conn.response :follow_redirects
        conn.adapter Faraday.default_adapter
      end
    end

    def with_fallback(provider: default_provider)
      perform_fetch(provider: provider) { yield }
    rescue StandardError => e
      Rails.logger.warn(
        JSON.generate(
          event: "rate_fetch_fallback",
          provider: provider,
          source_currency: source_currency,
          destination_currency: destination_currency,
          error_class: e.class.name,
          error_message: e.message
        )
      )
      emit_metric(provider: provider, status: :fallback, error_class: e.class.name, error_message: e.message)
      stubbed_result
    end

    def perform_fetch(provider: default_provider)
      started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      yield.tap do |result|
        emit_metric(
          provider: provider,
          status: :ok,
          duration_ms: elapsed_ms(started_at),
          fallback: false
        )
      end
    rescue StandardError => e
      emit_metric(
        provider: provider,
        status: :error,
        duration_ms: elapsed_ms(started_at),
        fallback: false,
        error_class: e.class.name,
        error_message: e.message
      )
      raise
    end

    def emit_metric(provider:, **payload)
      base_payload = {
        provider: provider,
        source_currency: source_currency,
        destination_currency: destination_currency
      }.merge(payload)
      ActiveSupport::Notifications.instrument("rate_fetch.hawipay", base_payload)
    end

    def elapsed_ms(started_at)
      ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at) * 1000).round(2)
    end

    def source_currency
      @source_currency
    end

    def destination_currency
      @destination_currency
    end

    def default_provider
      self.class.name.demodulize.sub("Fetcher", "").underscore
    end

    def stubbed_result
      raise NotImplementedError, "subclasses must implement #stubbed_result"
    end
  end
end
