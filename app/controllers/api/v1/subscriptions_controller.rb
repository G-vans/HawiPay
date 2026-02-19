module Api
  module V1
    class SubscriptionsController < ApplicationController
      def create
        subscription = AlertSubscription.find_or_initialize_by(channel: subscription_params[:channel], target: subscription_params[:target])
        subscription.assign_attributes(subscription_params)
        if subscription.save
          render json: { data: subscription_response(subscription) }, status: :created
        else
          render json: { errors: subscription.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def subscription_params
        params.require(:subscription).permit(:corridor_id, :channel, :target, :min_savings_bps, :auto_execute)
      end

      def subscription_response(subscription)
        {
          id: subscription.id,
          corridor_id: subscription.corridor_id,
          channel: subscription.channel,
          target: subscription.target,
          min_savings_bps: subscription.min_savings_bps,
          auto_execute: subscription.auto_execute
        }
      end
    end
  end
end
