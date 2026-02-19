class AlertDispatchJob < ApplicationJob
  queue_as :alerts

  def perform
    opportunity = Decision::OpportunityBuilder.new(latest_rates).call
    Alerts::Dispatcher.new(opportunity: opportunity).call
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
