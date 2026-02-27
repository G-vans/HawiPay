class AlertSubscription < ApplicationRecord
  belongs_to :corridor
  has_many :alert_events, dependent: :destroy
  has_many :agent_decisions, dependent: :destroy

  CHANNELS = %w[whatsapp telegram email].freeze

  validates :channel, :target, presence: true
  validates :channel, inclusion: { in: CHANNELS }
  validates :min_savings_bps, numericality: { greater_than_or_equal_to: 0 }

  scope :active, -> { joins(:corridor).where(corridors: { active: true }) }

  def contact_label
    "#{channel}: #{target}"
  end

  def snoozed?
    snoozed_until.present? && snoozed_until.future?
  end

  def effective_min_savings_bps
    min_savings_bps + threshold_offset_bps.to_f
  end

  def preferred_amount_cents
    metadata.with_indifferent_access.fetch(:amount_cents, ENV.fetch("AGENT_DEFAULT_AMOUNT_CENTS", 50_00)).to_i
  end

  def bump_threshold!(delta_bps)
    update!(threshold_offset_bps: threshold_offset_bps.to_f + delta_bps.to_f)
  end

  def snooze_for!(minutes)
    update!(snoozed_until: minutes.minutes.from_now)
  end
end
