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

ActiveRecord::Schema[8.1].define(version: 2026_12_04_203611) do
  create_table "card_sets", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.string "set_type"
    t.date "released_at"
    t.string "icon_svg_uri"
    t.string "parent_set_code"
    t.boolean "digital", default: false, null: false
    t.integer "illustration_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_card_sets_on_code", unique: true
  end

  create_table "printings", force: :cascade do |t|
    t.string "set_code", null: false
    t.string "illustration_id", null: false
    t.index ["illustration_id"], name: "index_printings_on_illustration_id"
    t.index ["set_code", "illustration_id"], name: "index_printings_on_set_code_and_illustration_id", unique: true
  end

  create_table "ratings", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "illustration_id", null: false
    t.integer "level", null: false
    t.string "scryfall_id"
    t.string "name"
    t.string "artist"
    t.string "set_name"
    t.string "year"
    t.string "art_url"
    t.string "normal_url"
    t.string "large_url"
    t.string "scryfall_uri"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "illustration_id"], name: "index_ratings_on_user_id_and_illustration_id", unique: true
    t.index ["user_id", "level"], name: "index_ratings_on_user_id_and_level"
  end

  create_table "seen_illustrations", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "illustration_id", null: false
    t.datetime "created_at", null: false
    t.index ["user_id", "illustration_id"], name: "index_seen_illustrations_on_user_id_and_illustration_id", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "username"
    t.boolean "share_favorites", default: false, null: false
    t.index "lower(username)", name: "index_users_on_lower_username", unique: true
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "ratings", "users"
  add_foreign_key "seen_illustrations", "users"
  add_foreign_key "sessions", "users"
end
