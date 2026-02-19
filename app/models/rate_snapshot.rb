class RateSnapshot < ApplicationRecord
  validates :provider, :source_currency, :destination_currency, :rate, :effective_rate, :recorded_at, presence: true

  scope :recent_first, -> { order(recorded_at: :desc) }
  scope :for_currency_pair, lambda { |source, dest|
    where(source_currency: source, destination_currency: dest)
  }

  def true_cost
    rate + (rate * fee_percent / 100.0) + (fee_flat_cents / 100.0)
  end
end
