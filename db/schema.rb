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

ActiveRecord::Schema[8.1].define(version: 2026_04_14_024225) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "bookings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "end_date", null: false
    t.bigint "hirer_id", null: false
    t.bigint "rv_listing_id", null: false
    t.date "start_date", null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["hirer_id"], name: "index_bookings_on_hirer_id"
    t.index ["rv_listing_id"], name: "index_bookings_on_rv_listing_id"
  end

  create_table "messages", force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.bigint "rv_listing_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["rv_listing_id"], name: "index_messages_on_rv_listing_id"
    t.index ["user_id"], name: "index_messages_on_user_id"
  end

  create_table "rv_listings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description", null: false
    t.string "location", null: false
    t.bigint "owner_id", null: false
    t.decimal "price_per_day", precision: 10, scale: 2, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id"], name: "index_rv_listings_on_owner_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "api_token", null: false
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["api_token"], name: "index_users_on_api_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "bookings", "rv_listings"
  add_foreign_key "bookings", "users", column: "hirer_id"
  add_foreign_key "messages", "rv_listings"
  add_foreign_key "messages", "users"
  add_foreign_key "rv_listings", "users", column: "owner_id"
end
