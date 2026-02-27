module Agents
  class DecisionLogger
    class << self
      def record!(subscription:, action:, actor:, opportunity:, alert_event: nil, auto_executed: false, context: {})
        AgentDecision.create!(
          alert_subscription: subscription,
          alert_event: alert_event,
          action: action,
          actor: actor,
          effective_rate: opportunity&.effective_rate,
          savings_bps: opportunity&.savings_bps,
          auto_executed: auto_executed,
          context: context
        )
      end
    end
  end
end
