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
        conn.response :follow_redirects
        conn.adapter Faraday.default_adapter
      end
    end

    def with_fallback
      yield
    rescue StandardError => e
      Rails.logger.warn("[RateFetchers] #{self.class.name} falling back to stub: #{e.message}")
      stubbed_result
    end

    def stubbed_result
      raise NotImplementedError, "subclasses must implement #stubbed_result"
    end
  end
end
