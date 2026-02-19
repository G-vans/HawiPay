class CreateAlertEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :alert_events do |t|
      t.references :alert_subscription, null: false, foreign_key: true
      t.string :provider, null: false
      t.jsonb :payload, default: {}, null: false
      t.datetime :dispatched_at
      t.string :status, null: false, default: "pending"
      t.text :error_message

      t.timestamps
    end

    add_index :alert_events, :status
    add_index :alert_events, :dispatched_at
  end
end
