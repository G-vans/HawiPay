module Alerts
  class Dispatcher
    def initialize(opportunity:, subscriptions: AlertSubscription.includes(:corridor).all, adapters: default_adapters)
      @opportunity = opportunity
      @subscriptions = subscriptions
      @adapters = adapters
    end

    def call
      return [] unless @opportunity

      delivered = @subscriptions.filter_map do |subscription|
        next unless eligible?(subscription)

        event = subscription.alert_events.create!(
          provider: subscription.channel,
          payload: build_payload(subscription),
          status: :pending
        )

        deliver(event, subscription)
        event
      rescue StandardError => e
        Rails.logger.error("[Alerts::Dispatcher] Failed to enqueue #{subscription.id}: #{e.message}")
        nil
      end

      Rails.logger.info("[Alerts::Dispatcher] Dispatched #{delivered.compact.size} alerts for opportunity #{@opportunity.provider}")
      delivered
    end

    private

    def eligible?(subscription)
      corridor = subscription.corridor
      return false unless corridor&.active?
      return false unless corridor.source_currency == @opportunity.source_currency && corridor.destination_currency == @opportunity.destination_currency
      return false if subscription.snoozed?
      return false if subscription.effective_min_savings_bps.positive? && (@opportunity.savings_bps || 0) < subscription.effective_min_savings_bps

      true
    end

    def build_payload(subscription)
      {
        summary: @opportunity.summary,
        details: @opportunity.details,
        effective_rate: @opportunity.effective_rate,
        savings_bps: @opportunity.savings_bps,
        target: subscription.target
      }
    end

    def deliver(event, subscription)
      adapter = @adapters[event.provider]
      unless adapter
        event.update!(status: :failed, error_message: "No adapter for #{event.provider}")
        return
      end

      ActiveSupport::Notifications.instrument(
        "alerts.dispatch",
        provider: event.provider,
        subscription_id: subscription.id,
        target: subscription.target,
        corridor_id: subscription.corridor_id
      ) do
        adapter.call(event)
      end

      event.update!(status: :dispatched, dispatched_at: Time.current)
    rescue StandardError => e
      event.update!(status: :failed, error_message: e.message)
    end

    def default_adapters
      {
        "whatsapp" => Alerts::Adapters::WhatsAppAdapter.new,
        "telegram" => Alerts::Adapters::TelegramAdapter.new,
        "email" => Alerts::Adapters::LoggerAdapter.new
      }
    end
  end
end
