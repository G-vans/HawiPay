class CreateAlertSubscriptions < ActiveRecord::Migration[8.1]
  def change
    create_table :alert_subscriptions do |t|
      t.references :corridor, null: false, foreign_key: true
      t.string :channel, null: false
      t.string :target, null: false
      t.integer :min_savings_bps, default: 0, null: false
      t.boolean :auto_execute, default: false, null: false
      t.jsonb :metadata, default: {}, null: false

      t.timestamps
    end

    add_index :alert_subscriptions, [:channel, :target]
  end
end
