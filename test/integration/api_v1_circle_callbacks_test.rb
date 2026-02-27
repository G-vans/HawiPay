require "test_helper"

class ApiV1CircleCallbacksTest < ActionDispatch::IntegrationTest
  setup do
    corridor = Corridor.create!(name: "GBP→KES", source_currency: "GBP", destination_currency: "KES")
    @execution = corridor.payment_executions.create!(
      amount_cents: 10_000,
      source_currency: "GBP",
      destination_currency: "KES",
      route: "circle_x402",
      status: :submitted,
      external_id: "ext-123",
      request_payload: {},
      response_payload: {}
    )
  end

  test "marks execution as completed" do
    post "/api/v1/circle/callback", params: { data: { id: @execution.external_id, status: "completed" } }
    assert_response :success
    assert @execution.reload.completed?
  end
end
