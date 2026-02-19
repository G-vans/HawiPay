module Alerts
  module Adapters
    class LoggerAdapter < BaseAdapter
      def call(event)
        log("#{event.provider} -> #{event.payload[:target]} | #{event.payload[:summary]}")
      end
    end
  end
end
