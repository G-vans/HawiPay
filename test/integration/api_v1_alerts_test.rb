require "test_helper"

class ApiV1AlertsTest < ActionDispatch::IntegrationTest
  setup do
    corridor = Corridor.create!(name: "GBP->KES", source_currency: "GBP", destination_currency: "KES")
    subscription = AlertSubscription.create!(corridor: corridor, channel: "email", target: "test@example.com", min_savings_bps: 0, auto_execute: false)
    subscription.alert_events.create!(provider: "email", payload: { summary: "Test" }, status: :dispatched, dispatched_at: Time.current)
  end

  test "returns recent alerts" do
    get "/api/v1/alerts"
    assert_response :success

    body = JSON.parse(response.body)
    assert body.dig("data", 0, "provider").present?
  end
end
