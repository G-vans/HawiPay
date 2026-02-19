class CreateRateSnapshots < ActiveRecord::Migration[8.1]
  def change
    create_table :rate_snapshots do |t|
      t.string :provider, null: false
      t.string :source_currency, null: false
      t.string :destination_currency, null: false
      t.decimal :rate, precision: 18, scale: 8, null: false
      t.integer :fee_flat_cents, default: 0, null: false
      t.decimal :fee_percent, precision: 5, scale: 4, default: 0, null: false
      t.decimal :effective_rate, precision: 18, scale: 8, null: false
      t.jsonb :raw_payload, default: {}, null: false
      t.datetime :recorded_at, null: false

      t.timestamps
    end

    add_index :rate_snapshots, [:provider, :recorded_at]
    add_index :rate_snapshots, [:source_currency, :destination_currency, :recorded_at], name: "index_rate_snapshots_on_currency_and_time"
  end
end
