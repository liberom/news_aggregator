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

ActiveRecord::Schema[7.2].define(version: 2025_11_22_104517) do
  create_table "articles", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "title"
    t.text "description"
    t.text "content"
    t.string "source"
    t.string "url"
    t.string "image_url"
    t.datetime "published_at"
    t.string "author"
    t.string "country"
    t.integer "political_leaning"
    t.datetime "saved_at"
    t.string "category"
    t.index ["user_id"], name: "index_articles_on_user_id"
  end

  create_table "feed_preferences", force: :cascade do |t|
    t.integer "user_id", null: false
    t.boolean "include_left"
    t.boolean "include_center"
    t.boolean "include_right"
    t.text "categories"
    t.text "countries"
    t.index ["user_id"], name: "index_feed_preferences_on_user_id"
  end

  create_table "feeds", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name"
    t.string "query"
    t.string "category"
    t.string "country"
    t.boolean "include_left"
    t.boolean "include_center"
    t.boolean "include_right"
    t.boolean "is_default"
    t.index ["user_id"], name: "index_feeds_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "articles", "users"
  add_foreign_key "feed_preferences", "users"
  add_foreign_key "feeds", "users"
end
