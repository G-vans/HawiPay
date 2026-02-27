module Api
  module V1
    class CircleCallbacksController < ApplicationController
      def create
        execution = PaymentExecution.find_by(external_id: payload_id)
        unless execution
          render json: { errors: ["execution not found"] }, status: :not_found and return
        end

        status = params.dig(:data, :status) || "completed"
        case status
        when "completed", "success"
          execution.update!(status: :completed, response_payload: execution.response_payload.merge(callback: params))
        when "failed"
          execution.update!(status: :failed, error_message: params.dig(:data, :error_message))
        else
          execution.update!(status: :submitted, response_payload: execution.response_payload.merge(callback: params))
        end

        head :ok
      rescue StandardError => e
        render json: { errors: [e.message] }, status: :unprocessable_entity
      end

      private

      def payload_id
        params.dig(:data, :id) || params[:id]
      end
    end
  end
end
