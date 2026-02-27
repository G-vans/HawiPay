class AlertDispatchJob < ApplicationJob
  queue_as :alerts

  def perform
    opportunity = Decision::OpportunityBuilder.new(latest_rates, corridor: active_corridor).call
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

  def active_corridor
    Corridor.active.find_by(source_currency: "GBP", destination_currency: "KES")
  end
end
