class CreateCorridors < ActiveRecord::Migration[8.1]
  def change
    create_table :corridors do |t|
      t.string :name, null: false
      t.string :source_currency, null: false
      t.string :destination_currency, null: false
      t.decimal :threshold_rate, precision: 12, scale: 6
      t.string :preferred_route
      t.string :contact_channel
      t.string :contact_identifier
      t.boolean :active, default: true, null: false
      t.jsonb :metadata, default: {}, null: false

      t.timestamps
    end

    add_index :corridors, [:source_currency, :destination_currency]
    add_index :corridors, :active
  end
end
