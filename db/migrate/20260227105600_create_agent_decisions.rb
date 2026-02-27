class CreateAgentDecisions < ActiveRecord::Migration[8.1]
  def change
    create_table :agent_decisions do |t|
      t.references :alert_subscription, null: false, foreign_key: true
      t.references :alert_event, foreign_key: true
      t.string :action, null: false
      t.string :actor, null: false, default: "agent"
      t.decimal :effective_rate, precision: 18, scale: 8
      t.decimal :savings_bps, precision: 12, scale: 2
      t.boolean :auto_executed, default: false, null: false
      t.jsonb :context, default: {}, null: false

      t.timestamps
    end

    add_index :agent_decisions, :action
    add_index :agent_decisions, :actor
  end
end
