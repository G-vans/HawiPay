require "test_helper"

class PaymentsPolicyGateTest < ActiveSupport::TestCase
  setup do
    PaymentExecution.delete_all
  end

  test "raises when auto-execution exceeds cap" do
    gate = Payments::PolicyGate.new(amount_cents: 200_00, auto_initiated: true)
    assert_raises(Payments::PolicyGate::Violation) { gate.call }
  end

  test "requires manual approval when above threshold" do
    gate = Payments::PolicyGate.new(amount_cents: 300_000, auto_initiated: false)
    result = gate.call
    assert result.requires_manual_approval
    assert result.flags.key?(:manual_confirmation_required)
  end
end
