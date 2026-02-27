# frozen_string_literal: true

# Subscribe to rate-related instrumentation so we have structured logs that can be scraped
# by log-based metrics tools (or forwarded to Prometheus via promtail/vector later).
ActiveSupport::Notifications.subscribe("rate_fetch.hawipay") do |_name, _start, _finish, _id, payload|
  Rails.logger.info(
    JSON.generate(
      event: "rate_fetch",
      provider: payload[:provider],
      status: payload[:status],
      duration_ms: payload[:duration_ms],
      fallback: payload[:fallback],
      source_currency: payload[:source_currency],
      destination_currency: payload[:destination_currency],
      error_class: payload[:error_class],
      error_message: payload[:error_message]
    )
  )
end

ActiveSupport::Notifications.subscribe("rate_ingestion.poller") do |_name, _start, _finish, _id, payload|
  Rails.logger.info(
    JSON.generate(
      event: "rate_ingestion",
      provider: payload[:provider],
      status: payload[:status],
      duration_ms: payload[:duration_ms],
      source_currency: payload[:source_currency],
      destination_currency: payload[:destination_currency],
      error_class: payload[:error_class],
      error_message: payload[:error_message]
    )
  )
end

ActiveSupport::Notifications.subscribe("alerts.dispatch") do |_name, start, finish, _id, payload|
  Rails.logger.info(
    JSON.generate(
      event: "alert_dispatch",
      provider: payload[:provider],
      subscription_id: payload[:subscription_id],
      target: payload[:target],
      corridor_id: payload[:corridor_id],
      duration_ms: ((finish - start) * 1000).round(2)
    )
  )
end
