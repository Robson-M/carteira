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

ActiveRecord::Schema[8.0].define(version: 2025_09_03_132410) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "actives", force: :cascade do |t|
    t.string "asset_name"
    t.string "asset_type"
    t.decimal "value_invested_per_asset"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "amount_of_assets"
    t.decimal "target_value"
    t.date "deadline_to_purchase"
    t.decimal "fees_and_costs"
  end

  create_table "values", force: :cascade do |t|
    t.decimal "total_amount_to_invest"
    t.decimal "percentage_of_asset_types"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end
end
