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

        corridor = Corridor.active.find_by(source_currency: GBP_TO_KES.first, destination_currency: GBP_TO_KES.last)
        opportunity = Decision::OpportunityBuilder.new(rates, corridor: corridor).call
        render json: { data: Api::V1::OpportunityPresenter.new(opportunity).as_json }
      end
    end
  end
end
