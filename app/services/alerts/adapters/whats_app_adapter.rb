module Alerts
  module Adapters
    class WhatsAppAdapter < BaseAdapter
      def initialize(sender: ENV["WHATSAPP_SENDER"], api_url: ENV["WHATSAPP_API_URL"], token: ENV["WHATSAPP_API_TOKEN"])
        @sender = sender
        @api_url = api_url
        @token = token
      end

      def call(event)
        if @api_url.blank? || @token.blank?
          log("[stub] WhatsApp to #{event.payload[:target]}: #{event.payload[:summary]}")
          return
        end

        response = Faraday.post(@api_url) do |req|
          req.headers["Authorization"] = "Bearer #{@token}"
          req.headers["Content-Type"] = "application/json"
          req.body = {
            from: @sender,
            to: event.payload[:target],
            message: render_message(event)
          }.to_json
        end

        raise Alerts::DeliveryError, "WhatsApp #{response.status}" unless response.success?
      end

      private

      def render_message(event)
        <<~MSG.strip
          HawiPay Alert:
          #{event.payload[:summary]}
          Savings: #{event.payload[:savings_bps]} bps
          Rate: #{event.payload[:effective_rate]}
        MSG
      end
    end
  end
end
