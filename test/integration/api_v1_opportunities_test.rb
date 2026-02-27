require "test_helper"

class ApiV1OpportunitiesTest < ActionDispatch::IntegrationTest
  setup do
    Corridor.create!(
      name: "GBP→KES",
      source_currency: "GBP",
      destination_currency: "KES",
      threshold_rate: 162.5
    )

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

  test "returns enriched opportunity payload" do
    get "/api/v1/opportunities"
    assert_response :success

    body = JSON.parse(response.body)
    data = body.fetch("data")

    assert_equal "GBP", data.fetch("source_currency")
    assert data.fetch("percentile_rank").present?
    assert_includes [true, false], data.fetch("threshold_hit")
    assert_equal 162.5, data.fetch("threshold_rate").to_f
    assert data.fetch("details").fetch("baseline_effective_rate")
  end
end
