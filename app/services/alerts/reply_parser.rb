module Alerts
  class ReplyParser
    Result = Struct.new(
      :action,
      :alert_id,
      :snooze_minutes,
      :threshold_delta_bps,
      :raw,
      keyword_init: true
    )

    DEFAULT_SNOOZE_MINUTES = 15

    def self.call(input)
      new(input).call
    end

    def initialize(input)
      @input = input.to_s.strip
    end

    def call
      return Result.new(action: :unknown, raw: nil) if @input.blank?

      case @input
      when /^EXEC(?:UTE)?\b/i
        parse_execute
      when /^SNOOZE\b/i
        parse_snooze
      when /^THRESHOLD\b/i
        parse_threshold
      when /^SUMMARY\b/i
        Result.new(action: :summary, raw: @input)
      else
        Result.new(action: :unknown, raw: @input)
      end
    end

    private

    def parse_execute
      alert_id = @input[/EXEC(?:UTE)?\s+(#?)(\d+)/i, 2]&.to_i
      Result.new(action: :execute, alert_id: alert_id, raw: @input)
    end

    def parse_snooze
      minutes = @input[/SNOOZE\s+(\d{1,3})/i, 1]&.to_i
      minutes = DEFAULT_SNOOZE_MINUTES if minutes.nil? || minutes.zero?
      Result.new(action: :snooze, snooze_minutes: minutes, raw: @input)
    end

    def parse_threshold
      delta = extract_threshold_delta
      Result.new(action: :threshold, threshold_delta_bps: delta, raw: @input)
    end

    def extract_threshold_delta
      match = @input.match(/THRESHOLD\s+([+\-]?\d+(?:\.\d+)?)(\s*(bps|%))?/i)
      return nil unless match

      value = match[1].to_f
      unit = match[3]&.downcase
      if unit == "%"
        (value * 100).round(2)
      else
        value.round(2)
      end
    end
  end
end
