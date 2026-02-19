class CreatePaymentExecutions < ActiveRecord::Migration[8.1]
  def change
    create_table :payment_executions do |t|
      t.references :corridor, null: false, foreign_key: true
      t.integer :amount_cents, null: false
      t.string :source_currency, null: false
      t.string :destination_currency, null: false
      t.string :route, null: false
      t.string :status, null: false, default: "pending"
      t.string :external_id
      t.jsonb :request_payload, null: false, default: {}
      t.jsonb :response_payload, null: false, default: {}
      t.text :error_message

      t.timestamps
    end

    add_index :payment_executions, :status
    add_index :payment_executions, :external_id
  end
end
