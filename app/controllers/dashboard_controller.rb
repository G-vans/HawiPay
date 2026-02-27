class DashboardController < ActionController::Base
  protect_from_forgery with: :exception

  def show
    @opportunity = Decision::OpportunityBuilder.new(latest_rates).call
    @rate_snapshots = RateSnapshot.recent_first.limit(5)
    @alert_events = AlertEvent.recent.limit(10)
    @executions = PaymentExecution.recent.limit(10)
    render layout: false
  end

  private

  def latest_rates
    RateSnapshot.where("recorded_at >= ?", 30.minutes.ago)
                .recent_first
                .group_by(&:provider)
                .values
                .map(&:first)
  end
end
