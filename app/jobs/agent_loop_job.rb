class AgentLoopJob < ApplicationJob
  queue_as :agents

  def perform
    Agents::HawipayLoop.call
  end
end
