class AddAgentFieldsToAlertSubscriptions < ActiveRecord::Migration[8.1]
  def change
    add_column :alert_subscriptions, :snoozed_until, :datetime
    add_column :alert_subscriptions, :threshold_offset_bps, :decimal, precision: 10, scale: 2, default: 0, null: false
  end
end
