require "test_helper"

class ApiV1OpportunitiesTest < ActionDispatch::IntegrationTest
  setup do
    %w[wise mpesa crypto].each_with_index do |provider, idx|
      RateSnapshot.create!(
        provider: provider,
        source_currency: "GBP",
        destination_currency: "KES",
        rate: 160 + idx,
        fee_flat_cents: 100,
        fee_percent: 0.5,
        effective_rate: 160 + idx,
        raw_payload: {},
        recorded_at: Time.current
      )
    end
  end

  test "returns best opportunity payload" do
    get "/api/v1/opportunities"
    assert_response :success

    body = JSON.parse(response.body)
    assert body.dig("data", "provider").present?
    assert body.dig("data", "effective_rate").positive?
  end
end
