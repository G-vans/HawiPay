# frozen_string_literal: true

require "json"

namespace :hawipay do
  namespace :demo do
    desc "Seed sample data for screenshots and demos"
    task seed: :environment do
      corridor = Corridor.find_or_create_by!(name: "GBP→KES") do |c|
        c.source_currency = "GBP"
        c.destination_currency = "KES"
        c.threshold_rate = 162.5
        c.preferred_route = "wise"
      end

      # Ensure a couple of subscriptions exist
      AlertSubscription.find_or_create_by!(corridor: corridor, channel: "whatsapp", target: "+254712345678") do |sub|
        sub.min_savings_bps = 50
        sub.metadata = { amount_cents: 75_00 }
      end

      AlertSubscription.find_or_create_by!(corridor: corridor, channel: "telegram", target: "-1001234567890") do |sub|
        sub.min_savings_bps = 30
        sub.auto_execute = true
        sub.metadata = { amount_cents: 150_00 }
      end

      snapshots = RateIngestion::Poller.call(source_currency: "GBP", destination_currency: "KES")
      puts "Seeded #{snapshots.size} rate snapshots"

      opportunity = Decision::OpportunityBuilder.new(snapshots, corridor: corridor).call
      events = Alerts::Dispatcher.new(opportunity: opportunity).call
      puts "Dispatched #{events.count} alerts"

      Agents::HawipayLoop.call(opportunity: opportunity)
      puts "Agent loop logged #{AgentDecision.count} decisions total"
    end

    desc "Print key metrics as JSON"
    task metrics: :environment do
      data = {
        alerts_last_24h: AlertEvent.where("created_at >= ?", 24.hours.ago).count,
        active_subscriptions: AlertSubscription.active.count,
        executions_total: PaymentExecution.count,
        executions_today_cents: PaymentExecution.today.sum(:amount_cents),
        avg_savings_bps: AgentDecision.average(:savings_bps)&.to_f,
        auto_executions_today: AgentDecision.where(action: "auto_execute").where("created_at >= ?", Time.current.beginning_of_day).count
      }

      puts JSON.pretty_generate(data)
    end

    desc "Print recent agent timeline"
    task timeline: :environment do
      AgentDecision.recent.limit(20).each do |decision|
        puts "[#{decision.created_at.iso8601}] #{decision.actor} -> #{decision.action} | rate=#{decision.effective_rate} | savings=#{decision.savings_bps}bps"
      end
    end
  end
end
