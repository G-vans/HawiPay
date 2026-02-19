module Api
  module V1
    class OpportunitiesController < ApplicationController
      GBP_TO_KES = %w[GBP KES].freeze

      def index
        rates = RateSnapshot.for_currency_pair(*GBP_TO_KES)
                             .where("recorded_at >= ?", 30.minutes.ago)
                             .recent_first
                             .group_by(&:provider)
                             .values
                             .map(&:first)

        opportunity = Decision::OpportunityBuilder.new(rates).call
        render json: { data: Api::V1::OpportunityPresenter.new(opportunity).as_json }
      end
    end
  end
end
