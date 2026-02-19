module Alerts
  module Adapters
    class BaseAdapter
      def call(_event)
        raise NotImplementedError
      end

      protected

      def log(message)
        Rails.logger.info("[Alerts] #{message}")
      end
    end
  end
end
