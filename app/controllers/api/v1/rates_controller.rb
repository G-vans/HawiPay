module Api
  module V1
    class RatesController < ApplicationController
      GBP_TO_KES = %w[GBP KES].freeze
      PROVIDER_FETCHERS = {
        "wise" => RateFetchers::WiseFetcher,
        "mpesa" => RateFetchers::MpesaFetcher,
        "crypto" => RateFetchers::CryptoFetcher
      }.freeze

      def index
        snapshots = ensure_snapshots
        render json: {
          data: snapshots.values.map { |snapshot| Api::V1::RatePresenter.new(snapshot).as_json }
        }
      end

      private

      def ensure_snapshots
        source_currency, destination_currency = GBP_TO_KES
        latest = RateSnapshot.for_currency_pair(source_currency, destination_currency)
                              .where("recorded_at >= ?", 15.minutes.ago)
                              .order(recorded_at: :desc)
                              .group_by(&:provider)
                              .transform_values(&:first)

        missing_providers = PROVIDER_FETCHERS.keys - latest.keys
        missing_providers.each do |provider|
          fetcher = PROVIDER_FETCHERS[provider]
          next unless fetcher

          result = fetcher.call(source_currency: source_currency, destination_currency: destination_currency)
          latest[provider] = persist_snapshot(result)
        end

        latest
      end

      def persist_snapshot(result)
        RateSnapshot.create!(
          provider: result.provider,
          source_currency: result.source_currency,
          destination_currency: result.destination_currency,
          rate: result.rate,
          fee_flat_cents: result.fee_flat_cents,
          fee_percent: result.fee_percent,
          effective_rate: result.effective_rate,
          raw_payload: result.raw_payload,
          recorded_at: result.recorded_at || Time.current
        )
      end
    end
  end
end
