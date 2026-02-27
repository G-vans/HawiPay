class AddPolicyFieldsToPaymentExecutions < ActiveRecord::Migration[8.1]
  def change
    change_table :payment_executions, bulk: true do |t|
      t.string :initiated_by, null: false, default: "agent"
      t.boolean :requires_manual_approval, null: false, default: false
      t.string :approved_by
      t.jsonb :policy_flags, null: false, default: {}
    end

    add_index :payment_executions, :initiated_by
    add_index :payment_executions, :requires_manual_approval
  end
end
