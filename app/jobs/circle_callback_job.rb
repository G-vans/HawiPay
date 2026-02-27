class CircleCallbackJob < ApplicationJob
  queue_as :executions

  def perform(execution_id)
    execution = PaymentExecution.find_by(id: execution_id)
    return unless execution&.submitted?

    execution.update!(
      status: :completed,
      response_payload: execution.response_payload.merge({ callback_received_at: Time.current.iso8601 })
    )
  rescue StandardError => e
    execution&.update!(status: :failed, error_message: e.message)
    raise
  end
end
