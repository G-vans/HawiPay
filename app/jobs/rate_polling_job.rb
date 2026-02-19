class RatePollingJob < ApplicationJob
  queue_as :rates

  def perform
    RateIngestion::Poller.call
  end
end
