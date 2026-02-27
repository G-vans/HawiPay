require "test_helper"

class ApiV1CircleCallbacksTest < ActionDispatch::IntegrationTest
  setup do
    @secret_before = ENV["CIRCLE_WEBHOOK_SECRET"]
    ENV["CIRCLE_WEBHOOK_SECRET"] = "test-secret"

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

  teardown do
    ENV["CIRCLE_WEBHOOK_SECRET"] = @secret_before
  end

  test "marks execution as completed when signature valid" do
    payload = { data: { id: @execution.external_id, status: "completed" } }
    signature = OpenSSL::HMAC.hexdigest("SHA256", ENV["CIRCLE_WEBHOOK_SECRET"], payload.to_json)

    post "/api/v1/circle/callback", params: payload, as: :json, headers: { "X-Circle-Signature" => signature }
    assert_response :success
    assert @execution.reload.completed?
  end

  test "rejects invalid signature" do
    post "/api/v1/circle/callback", params: { data: { id: @execution.external_id, status: "completed" } }, as: :json, headers: { "X-Circle-Signature" => "bad" }
    assert_response :unauthorized
  end
end
