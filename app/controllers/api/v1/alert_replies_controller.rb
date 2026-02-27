module Api
  module V1
    class AlertRepliesController < ApplicationController
      def create
        event = AlertEvent.find(params.require(:alert_event_id))
        handler = Alerts::ReplyHandler.new(event: event, raw_message: params.require(:message))
        result = handler.call
        render json: { data: result }, status: :created
      rescue ActiveRecord::RecordNotFound
        render json: { errors: ["Alert event not found"] }, status: :not_found
      rescue StandardError => e
        render json: { errors: [e.message] }, status: :unprocessable_entity
      end
    end
  end
end
