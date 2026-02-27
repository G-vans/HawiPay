module Api
  module V1
    class CircleCallbacksController < ApplicationController
      def create
        return render(json: { errors: ["invalid signature"] }, status: :unauthorized) unless signature_valid?

        execution = PaymentExecution.find_by(external_id: payload_id)
        unless execution
          render json: { errors: ["execution not found"] }, status: :not_found and return
        end

        status = params.dig(:data, :status) || "completed"
        case status
        when "completed", "success"
          execution.update!(status: :completed, response_payload: merged_payload(execution))
        when "failed"
          execution.update!(status: :failed, error_message: params.dig(:data, :error_message))
        else
          execution.update!(status: :submitted, response_payload: merged_payload(execution))
        end

        head :ok
      rescue StandardError => e
        render json: { errors: [e.message] }, status: :unprocessable_entity
      end

      private

      def payload_id
        params.dig(:data, :id) || params[:id]
      end

      def signature_valid?
        verifier = Payments::CircleSignatureVerifier.new
        return true if verifier.secret_blank?

        verifier.valid?(request.headers["X-Circle-Signature"], request.raw_post)
      end

      def merged_payload(execution)
        execution.response_payload.merge(callback: params)
      end
    end
  end
end
