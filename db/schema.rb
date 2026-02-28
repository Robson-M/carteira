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

ActiveRecord::Schema[8.0].define(version: 2026_02_28_173300) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "assets", force: :cascade do |t|
    t.string "asset_name"
    t.decimal "investment_amount"
    t.decimal "monthly_contribution_per_asset"
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "percentage_asset"
    t.decimal "amount_asset"
    t.decimal "target_value"
    t.index ["category_id"], name: "index_assets_on_category_id"
  end

  create_table "categories", force: :cascade do |t|
    t.string "category_name"
    t.decimal "category_percentage"
    t.decimal "allocated"
    t.decimal "value"
    t.decimal "monthly_contribution"
    t.bigint "portfolio_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["portfolio_id"], name: "index_categories_on_portfolio_id"
  end

  create_table "portfolios", force: :cascade do |t|
    t.decimal "total_investment_value"
    t.decimal "monthly_total_contribution"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name_portfolio"
    t.string "description_portfolio"
  end

  add_foreign_key "assets", "categories"
  add_foreign_key "categories", "portfolios"
end
