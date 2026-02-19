class PaymentExecution < ApplicationRecord
  belongs_to :corridor

  enum :status, {
    pending: "pending",
    submitted: "submitted",
    completed: "completed",
    failed: "failed"
  }, validate: true

  validates :amount_cents, numericality: { greater_than: 0 }
  validates :source_currency, :destination_currency, :route, presence: true

  scope :recent, -> { order(created_at: :desc) }
end
