module Alerts
  module Adapters
    class TelegramAdapter < BaseAdapter
      TELEGRAM_API_BASE = "https://api.telegram.org".freeze

      def initialize(bot_token: ENV["TELEGRAM_BOT_TOKEN"])
        @bot_token = bot_token
      end

      def call(event)
        if @bot_token.blank?
          log("[stub] Telegram to #{event.payload[:target]}: #{event.payload[:summary]}")
          return
        end

        chat_id = event.payload[:target]
        message = render_message(event)
        response = Faraday.post("#{TELEGRAM_API_BASE}/bot#{@bot_token}/sendMessage") do |req|
          req.headers["Content-Type"] = "application/json"
          req.body = { chat_id: chat_id, text: message, parse_mode: "Markdown" }.to_json
        end

        raise Alerts::DeliveryError, "Telegram #{response.status}" unless response.success?
      end

      private

      def render_message(event)
        <<~MSG
          *HawiPay Alert*
          #{event.payload[:summary]}
          Savings: #{event.payload[:savings_bps]} bps
          Rate: #{event.payload[:effective_rate]}

          _Commands:_
          EXECUTE [amount]
          SNOOZE [minutes]
          THRESHOLD +/-0.1%
          SUMMARY
        MSG
      end
    end
  end
end
