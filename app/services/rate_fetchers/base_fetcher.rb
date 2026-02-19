module RateFetchers
  class BaseFetcher
    Result = Struct.new(
      :provider,
      :source_currency,
      :destination_currency,
      :rate,
      :fee_flat_cents,
      :fee_percent,
      :effective_rate,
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
  end
end
