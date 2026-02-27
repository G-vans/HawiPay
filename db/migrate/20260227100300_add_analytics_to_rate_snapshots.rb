class AddAnalyticsToRateSnapshots < ActiveRecord::Migration[8.1]
  def change
    change_table :rate_snapshots, bulk: true do |t|
      t.decimal :percentile_rank, precision: 6, scale: 2
      t.decimal :volatility_bps, precision: 12, scale: 2
      t.decimal :baseline_effective_rate, precision: 18, scale: 8
    end

    add_index :rate_snapshots, :percentile_rank
    add_index :rate_snapshots, :recorded_at
  end
end
