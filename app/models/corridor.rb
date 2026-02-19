class Corridor < ApplicationRecord
  has_many :alert_subscriptions, dependent: :destroy

  validates :name, :source_currency, :destination_currency, presence: true
  validates :threshold_rate, numericality: { greater_than: 0 }, allow_nil: true

  scope :active, -> { where(active: true) }

  def currency_pair
    [source_currency, destination_currency].join("→")
  end
end
