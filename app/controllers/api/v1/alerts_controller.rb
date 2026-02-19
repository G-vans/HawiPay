module Api
  module V1
    class AlertsController < ApplicationController
      def index
        events = AlertEvent.recent.limit(50)
        render json: { data: events.map { |event| serialize(event) } }
      end

      private

      def serialize(event)
        {
          id: event.id,
          subscription_id: event.alert_subscription_id,
          provider: event.provider,
          status: event.status,
          dispatched_at: event.dispatched_at&.iso8601,
          payload: event.payload
        }
      end
    end
  end
end
