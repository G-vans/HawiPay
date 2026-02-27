require "open3"

module Alerts
  module Adapters
    class WhatsAppAdapter < BaseAdapter
      def initialize(sender: ENV["WHATSAPP_SENDER"], api_url: ENV["WHATSAPP_API_URL"], token: ENV["WHATSAPP_API_TOKEN"], transport: ENV["WHATSAPP_TRANSPORT"], wacli_path: ENV.fetch("WACLI_PATH", "wacli"))
        @sender = sender
        @api_url = api_url
        @token = token
        @transport = transport&.to_sym
        @wacli_path = wacli_path
      end

      def call(event)
        case resolved_transport
        when :wacli
          send_via_wacli(event)
        when :api
          send_via_api(event)
        else
          log("[stub] WhatsApp to #{event.payload[:target]}: #{event.payload[:summary]}")
        end
      end

      private

      def resolved_transport
        return :wacli if @transport == :wacli && ensure_wacli!
        return :api if @transport == :api && api_configured?

        return :api if api_configured?
        return :wacli if wacli_available?

        :stub
      end

      def api_configured?
        @api_url.present? && @token.present? && @sender.present?
      end

      def ensure_wacli!
        return true if wacli_available?

        raise Alerts::DeliveryError, "wacli transport requested but #{@wacli_path} not found"
      end

      def wacli_available?
        return false if @wacli_path.blank?

        @wacli_available ||= system("which #{@wacli_path} > /dev/null 2>&1")
      end

      def send_via_api(event)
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

      def send_via_wacli(event)
        message = render_message(event)
        stdout, stderr, status = Open3.capture3(@wacli_path, "send", "text", "--to", event.payload[:target].to_s, "--message", message)
        return if status.success?

        raise Alerts::DeliveryError, "wacli failed: #{stderr.presence || stdout || status.exitstatus}"
      end

      def render_message(event)
        <<~MSG.strip
          HawiPay Alert
          #{event.payload[:summary]}
          Savings: #{event.payload[:savings_bps]} bps
          Rate: #{event.payload[:effective_rate]}

          Reply:
          • EXECUTE [amount]
          • SNOOZE [minutes]
          • THRESHOLD +/-0.1%
          • SUMMARY
        MSG
      end
    end
  end
end
