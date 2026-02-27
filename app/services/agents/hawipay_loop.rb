module Agents
  class HawipayLoop
    DEFAULT_LOOKBACK = 30.minutes

    def self.call(**kwargs)
      new(**kwargs).call
    end

    def initialize(logger: Rails.logger, opportunity: nil, subscriptions: AlertSubscription.active.includes(:corridor))
      @logger = logger
      @opportunity = opportunity
      @subscriptions = subscriptions
    end

    def call
      @opportunity ||= build_opportunity
      return unless @opportunity

      actionable_subscriptions.each do |subscription|
        if should_auto_execute?(subscription)
          execute_for(subscription)
        else
          log_observation(subscription)
        end
      end
    end

    private

    attr_reader :logger

    def build_opportunity
      rates = RateSnapshot
              .where("recorded_at >= ?", DEFAULT_LOOKBACK.ago)
              .recent_first
              .group_by(&:provider)
              .values
              .map(&:first)

      corridor = Corridor.active.find_by(source_currency: "GBP", destination_currency: "KES")
      Decision::OpportunityBuilder.new(rates, corridor: corridor).call
    end

    def actionable_subscriptions
      @subscriptions.select do |subscription|
        next false unless subscription.corridor&.matches_pair?(@opportunity.source_currency, @opportunity.destination_currency)
        next false if subscription.snoozed?
        next false unless passes_threshold?(subscription)

        true
      end
    end

    def passes_threshold?(subscription)
      return true if @opportunity.savings_bps.blank?

      @opportunity.savings_bps >= subscription.effective_min_savings_bps
    end

    def should_auto_execute?(subscription)
      subscription.auto_execute? && @opportunity.threshold_hit
    end

    def execute_for(subscription)
      execution = Payments::ExecutionService.new(
        corridor: subscription.corridor,
        amount_cents: subscription.preferred_amount_cents,
        source_currency: subscription.corridor.source_currency,
        destination_currency: subscription.corridor.destination_currency,
        initiated_by: "agent",
        auto_initiated: true
      ).call

      action = execution.requires_manual_approval? ? "auto_execution_needs_manual_review" : "auto_execute"
      Agents::DecisionLogger.record!(
        subscription: subscription,
        action: action,
        actor: "agent",
        opportunity: @opportunity,
        alert_event: subscription.alert_events.recent.first,
        auto_executed: !execution.requires_manual_approval?,
        context: { execution_id: execution.id }
      )

      logger.info("[Agents::HawipayLoop] #{action} for subscription #{subscription.id} (execution ##{execution.id})")
      execution
    rescue StandardError => e
      Agents::DecisionLogger.record!(
        subscription: subscription,
        action: "auto_execute_failed",
        actor: "agent",
        opportunity: @opportunity,
        alert_event: subscription.alert_events.recent.first,
        auto_executed: false,
        context: { error: e.message }
      )
      logger.error("[Agents::HawipayLoop] Failed auto execution for subscription #{subscription.id}: #{e.message}")
    end

    def log_observation(subscription)
      Agents::DecisionLogger.record!(
        subscription: subscription,
        action: "observed",
        actor: "agent",
        opportunity: @opportunity,
        alert_event: subscription.alert_events.recent.first,
        auto_executed: false,
        context: { reason: "threshold_not_met_or_manual" }
      )
    end
  end
end
