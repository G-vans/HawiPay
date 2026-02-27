class AgentDecision < ApplicationRecord
  belongs_to :alert_subscription
  belongs_to :alert_event, optional: true

  validates :action, :actor, presence: true

  scope :recent, -> { order(created_at: :desc) }
end
