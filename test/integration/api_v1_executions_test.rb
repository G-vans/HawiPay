require "test_helper"

class ApiV1ExecutionsTest < ActionDispatch::IntegrationTest
  setup do
    @corridor = Corridor.create!(name: "GBP→KES", source_currency: "GBP", destination_currency: "KES")
  end

  test "creates payment execution" do
    post "/api/v1/executions", params: {
      execution: {
        corridor_id: @corridor.id,
        amount_cents: 10_000,
        source_currency: "GBP",
        destination_currency: "KES",
        route: "circle_x402"
      }
    }

    assert_response :created
    body = JSON.parse(response.body)
    assert_equal @corridor.id, body.dig("data", "corridor_id")
    assert_equal "submitted", body.dig("data", "status")
  end

  test "returns pending when manual approval required" do
    post "/api/v1/executions", params: {
      execution: {
        corridor_id: @corridor.id,
        amount_cents: 600_000,
        source_currency: "GBP",
        destination_currency: "KES",
        route: "circle_x402"
      }
    }

    assert_response :created
    body = JSON.parse(response.body)
    assert_equal "pending", body.dig("data", "status")
  end

  test "lists executions" do
    @corridor.payment_executions.create!(
      amount_cents: 10_000,
      source_currency: "GBP",
      destination_currency: "KES",
      route: "circle_x402",
      response_payload: {},
      request_payload: {}
    )

    get "/api/v1/executions"
    assert_response :success
    body = JSON.parse(response.body)
    assert body.dig("data", 0, "id").present?
  end
end
