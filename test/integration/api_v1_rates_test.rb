require "test_helper"

class ApiV1RatesTest < ActionDispatch::IntegrationTest
  setup do
    RateSnapshot.create!(
      provider: "wise",
      source_currency: "GBP",
      destination_currency: "KES",
      rate: 165.0,
      fee_flat_cents: 100,
      fee_percent: 0.5,
      effective_rate: 164.5,
      raw_payload: {},
      recorded_at: Time.current
    )
  end

  test "returns rates payload" do
    get "/api/v1/rates"
    assert_response :success

    body = JSON.parse(response.body)
    assert_includes body.keys, "data"
    assert_equal "wise", body.dig("data", 0, "provider")
  end
end
