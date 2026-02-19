class AlertEvent < ApplicationRecord
  belongs_to :alert_subscription

  enum :status, {
    pending: "pending",
    dispatched: "dispatched",
    failed: "failed"
  }, validate: true

  scope :recent, -> { order(created_at: :desc) }
end
