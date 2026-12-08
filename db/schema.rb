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

ActiveRecord::Schema[8.0].define(version: 2026_12_08_150000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "assets", force: :cascade do |t|
    t.string "name", null: false
    t.decimal "balance", precision: 15, scale: 2, default: "0.0", null: false
    t.decimal "monthly_contribution", precision: 15, scale: 2, default: "0.0", null: false
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "target_percentage", precision: 5, scale: 2, default: "0.0", null: false
    t.decimal "quantity", precision: 15, scale: 4, default: "0.0", null: false
    t.decimal "target_price", precision: 15, scale: 2, default: "0.0", null: false
    t.decimal "invested_amount", precision: 15, scale: 2, default: "0.0", null: false
    t.integer "position", default: 0, null: false
    t.index "category_id, lower((name)::text)", name: "index_assets_on_category_and_name", unique: true
    t.index ["category_id", "position"], name: "index_assets_on_category_id_and_position"
    t.check_constraint "balance >= 0::numeric", name: "assets_balance_check"
    t.check_constraint "invested_amount >= 0::numeric", name: "assets_invested_amount_check"
    t.check_constraint "monthly_contribution >= 0::numeric", name: "assets_monthly_contribution_check"
    t.check_constraint "quantity >= 0::numeric", name: "assets_quantity_check"
    t.check_constraint "target_percentage >= 0::numeric AND target_percentage <= 100::numeric", name: "assets_target_percentage_check"
    t.check_constraint "target_price >= 0::numeric", name: "assets_target_price_check"
  end

  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.decimal "target_percentage", precision: 5, scale: 2, default: "0.0", null: false
    t.decimal "allocated_value", precision: 15, scale: 2, default: "0.0", null: false
    t.decimal "monthly_contribution", precision: 15, scale: 2, default: "0.0", null: false
    t.bigint "portfolio_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "position", default: 0, null: false
    t.index "portfolio_id, lower((name)::text)", name: "index_categories_on_portfolio_and_name", unique: true
    t.index ["portfolio_id", "position"], name: "index_categories_on_portfolio_id_and_position"
    t.check_constraint "allocated_value >= 0::numeric", name: "categories_allocated_value_check"
    t.check_constraint "monthly_contribution >= 0::numeric", name: "categories_monthly_contribution_check"
    t.check_constraint "target_percentage >= 0::numeric AND target_percentage <= 100::numeric", name: "categories_target_percentage_check"
  end

  create_table "portfolios", force: :cascade do |t|
    t.decimal "total_value", precision: 15, scale: 2, default: "0.0", null: false
    t.decimal "monthly_contribution", precision: 15, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name", null: false
    t.text "description"
    t.check_constraint "monthly_contribution >= 0::numeric", name: "portfolios_monthly_contribution_check"
    t.check_constraint "total_value >= 0::numeric", name: "portfolios_total_value_check"
  end

  add_foreign_key "assets", "categories", on_delete: :cascade
  add_foreign_key "categories", "portfolios", on_delete: :cascade
end
