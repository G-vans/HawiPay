module Alerts
  class ReplyHandler
    def initialize(event:, raw_message:, parser: Alerts::ReplyParser)
      @event = event
      @subscription = event.alert_subscription
      @parser = parser
      @raw_message = raw_message
    end

    def call
      parsed = @parser.call(@raw_message)
      case parsed.action
      when :execute
        handle_execute
      when :snooze
        handle_snooze(parsed.snooze_minutes)
      when :threshold
        handle_threshold(parsed.threshold_delta_bps)
      when :summary
        handle_summary
      else
        { status: "ignored", message: "Unrecognized command" }
      end
    end

    private

    attr_reader :event, :subscription

    def handle_execute
      execution = Payments::ExecutionService.new(
        corridor: subscription.corridor,
        amount_cents: subscription.preferred_amount_cents,
        source_currency: subscription.corridor.source_currency,
        destination_currency: subscription.corridor.destination_currency,
        initiated_by: "human",
        auto_initiated: false
      ).call

      status = execution.requires_manual_approval? ? "queued_for_manual_review" : "executed"

      Agents::DecisionLogger.record!(
        subscription: subscription,
        action: "execute",
        actor: "human",
        opportunity: current_opportunity,
        alert_event: event,
        auto_executed: false,
        context: { execution_id: execution.id, status: status }
      )

      { status: status, execution_id: execution.id }
    end

    def handle_snooze(minutes)
      minutes ||= Alerts::ReplyParser::DEFAULT_SNOOZE_MINUTES
      subscription.snooze_for!(minutes)
      Agents::DecisionLogger.record!(
        subscription: subscription,
        action: "snooze",
        actor: "human",
        opportunity: current_opportunity,
        alert_event: event,
        auto_executed: false,
        context: { minutes: minutes }
      )
      { status: "snoozed", snoozed_until: subscription.snoozed_until }
    end

    def handle_threshold(delta_bps)
      return { status: "ignored", message: "No delta provided" } unless delta_bps

      subscription.bump_threshold!(delta_bps)
      Agents::DecisionLogger.record!(
        subscription: subscription,
        action: "threshold",
        actor: "human",
        opportunity: current_opportunity,
        alert_event: event,
        auto_executed: false,
        context: { delta_bps: delta_bps, new_threshold: subscription.effective_min_savings_bps }
      )

      { status: "threshold_updated", effective_min_savings_bps: subscription.effective_min_savings_bps }
    end

    def handle_summary
      opportunity = current_opportunity
      return { status: "no_data" } unless opportunity

      { status: "summary", data: Api::V1::OpportunityPresenter.new(opportunity).as_json }
    end

    def current_opportunity
      @current_opportunity ||= begin
        rates = RateSnapshot.where("recorded_at >= ?", 30.minutes.ago)
                             .recent_first
                             .group_by(&:provider)
                             .values
                             .map(&:first)
        Decision::OpportunityBuilder.new(rates, corridor: subscription.corridor).call
      end
    end
  end
end
