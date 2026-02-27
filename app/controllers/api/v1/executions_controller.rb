module Api
  module V1
    class ExecutionsController < ApplicationController
      def index
        executions = PaymentExecution.recent.limit(25)
        render json: { data: executions.map { |execution| presenter(execution) } }
      end

      def create
        corridor = Corridor.find(execution_params[:corridor_id])
        execution = Payments::ExecutionService.new(
          corridor: corridor,
          amount_cents: execution_params[:amount_cents],
          source_currency: execution_params[:source_currency],
          destination_currency: execution_params[:destination_currency],
          route: execution_params[:route] || "circle_x402",
          initiated_by: "api",
          auto_initiated: false
        ).call

        render json: { data: presenter(execution) }, status: :created
      rescue ActiveRecord::RecordNotFound
        render json: { errors: ["Corridor not found"] }, status: :not_found
      rescue StandardError => e
        render json: { errors: [e.message] }, status: :unprocessable_entity
      end

      private

      def execution_params
        params.require(:execution).permit(:corridor_id, :amount_cents, :source_currency, :destination_currency, :route)
      end

      def presenter(execution)
        Api::V1::ExecutionPresenter.new(execution).as_json
      end
    end
  end
end
