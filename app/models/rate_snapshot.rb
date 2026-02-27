class RateSnapshot < ApplicationRecord
  validates :provider, :source_currency, :destination_currency, :rate, :effective_rate, :recorded_at, presence: true

  scope :recent_first, -> { order(recorded_at: :desc) }
  scope :for_currency_pair, lambda { |source, dest|
    where(source_currency: source, destination_currency: dest)
  }

  after_commit :compute_analytics, on: :create

  def true_cost
    rate + (rate * fee_percent / 100.0) + (fee_flat_cents / 100.0)
  end

  private

  def compute_analytics
    RateSnapshots::AnalyticsCalculator.call(self)
  rescue StandardError => e
    Rails.logger.error("[RateSnapshot] analytics failed: #{e.message}")
  end
end
