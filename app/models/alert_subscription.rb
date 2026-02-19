class AlertSubscription < ApplicationRecord
  belongs_to :corridor
  has_many :alert_events, dependent: :destroy

  CHANNELS = %w[whatsapp telegram email].freeze

  validates :channel, :target, presence: true
  validates :channel, inclusion: { in: CHANNELS }
  validates :min_savings_bps, numericality: { greater_than_or_equal_to: 0 }

  def contact_label
    "#{channel}: #{target}"
  end
end
