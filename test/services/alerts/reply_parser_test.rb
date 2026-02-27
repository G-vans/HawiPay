require "test_helper"

class AlertsReplyParserTest < ActiveSupport::TestCase
  test "parses execute without id" do
    result = Alerts::ReplyParser.call("EXECUTE")
    assert_equal :execute, result.action
    assert_nil result.alert_id
  end

  test "parses execute with numeric id" do
    result = Alerts::ReplyParser.call("EXEC 42")
    assert_equal :execute, result.action
    assert_equal 42, result.alert_id
  end

  test "parses snooze with default" do
    result = Alerts::ReplyParser.call("SNOOZE")
    assert_equal :snooze, result.action
    assert_equal Alerts::ReplyParser::DEFAULT_SNOOZE_MINUTES, result.snooze_minutes
  end

  test "parses snooze with custom minutes" do
    result = Alerts::ReplyParser.call("SNOOZE 30")
    assert_equal 30, result.snooze_minutes
  end

  test "parses threshold delta in percent" do
    result = Alerts::ReplyParser.call("THRESHOLD +0.2%")
    assert_equal :threshold, result.action
    assert_in_delta 20.0, result.threshold_delta_bps
  end

  test "parses threshold delta in bps" do
    result = Alerts::ReplyParser.call("THRESHOLD -15 bps")
    assert_in_delta(-15, result.threshold_delta_bps)
  end

  test "parses summary command" do
    result = Alerts::ReplyParser.call("SUMMARY")
    assert_equal :summary, result.action
  end

  test "marks unknown commands" do
    result = Alerts::ReplyParser.call("HELLO")
    assert_equal :unknown, result.action
  end
end
