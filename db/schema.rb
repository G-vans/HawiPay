# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_02_19_132058) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "alert_events", force: :cascade do |t|
    t.bigint "alert_subscription_id", null: false
    t.datetime "created_at", null: false
    t.datetime "dispatched_at"
    t.text "error_message"
    t.jsonb "payload", default: {}, null: false
    t.string "provider", null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["alert_subscription_id"], name: "index_alert_events_on_alert_subscription_id"
    t.index ["dispatched_at"], name: "index_alert_events_on_dispatched_at"
    t.index ["status"], name: "index_alert_events_on_status"
  end

  create_table "alert_subscriptions", force: :cascade do |t|
    t.boolean "auto_execute", default: false, null: false
    t.string "channel", null: false
    t.bigint "corridor_id", null: false
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}, null: false
    t.integer "min_savings_bps", default: 0, null: false
    t.string "target", null: false
    t.datetime "updated_at", null: false
    t.index ["channel", "target"], name: "index_alert_subscriptions_on_channel_and_target"
    t.index ["corridor_id"], name: "index_alert_subscriptions_on_corridor_id"
  end

  create_table "corridors", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "contact_channel"
    t.string "contact_identifier"
    t.datetime "created_at", null: false
    t.string "destination_currency", null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "name", null: false
    t.string "preferred_route"
    t.string "source_currency", null: false
    t.decimal "threshold_rate", precision: 12, scale: 6
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_corridors_on_active"
    t.index ["source_currency", "destination_currency"], name: "index_corridors_on_source_currency_and_destination_currency"
  end

  create_table "rate_snapshots", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "destination_currency", null: false
    t.decimal "effective_rate", precision: 18, scale: 8, null: false
    t.integer "fee_flat_cents", default: 0, null: false
    t.decimal "fee_percent", precision: 5, scale: 4, default: "0.0", null: false
    t.string "provider", null: false
    t.decimal "rate", precision: 18, scale: 8, null: false
    t.jsonb "raw_payload", default: {}, null: false
    t.datetime "recorded_at", null: false
    t.string "source_currency", null: false
    t.datetime "updated_at", null: false
    t.index ["provider", "recorded_at"], name: "index_rate_snapshots_on_provider_and_recorded_at"
    t.index ["source_currency", "destination_currency", "recorded_at"], name: "index_rate_snapshots_on_currency_and_time"
  end

  add_foreign_key "alert_events", "alert_subscriptions"
  add_foreign_key "alert_subscriptions", "corridors"
end
