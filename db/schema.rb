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

ActiveRecord::Schema[8.0].define(version: 2027_01_01_100000) do
  create_table "guides", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.string "welcome_note"
    t.string "country", null: false
    t.string "city", null: false
    t.text "arrival"
    t.text "wifi"
    t.text "parking"
    t.text "house_rules"
    t.integer "visit_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "share_token", null: false
    t.index ["share_token"], name: "index_guides_on_share_token", unique: true
    t.index ["user_id", "slug"], name: "index_guides_on_user_id_and_slug", unique: true
    t.index ["user_id"], name: "index_guides_on_user_id"
  end

  create_table "map_points", force: :cascade do |t|
    t.string "country"
    t.string "city"
    t.decimal "latitude"
    t.decimal "longitude"
    t.date "start_date"
    t.date "end_date"
    t.string "short_description"
    t.string "long_description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.string "name", null: false
    t.string "kind", default: "eat", null: false
    t.datetime "confirmed_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.integer "source_user_id"
    t.integer "source_place_id"
    t.integer "position", null: false
    t.integer "guide_id"
    t.datetime "photo_updated_at"
    t.integer "imported_from_id"
    t.index ["guide_id", "imported_from_id"], name: "index_map_points_on_guide_and_imported_from", unique: true, where: "imported_from_id IS NOT NULL"
    t.index ["guide_id"], name: "index_map_points_on_guide_id"
    t.index ["imported_from_id"], name: "index_map_points_on_imported_from_id"
    t.index ["source_place_id"], name: "index_map_points_on_source_place_id"
    t.index ["source_user_id"], name: "index_map_points_on_source_user_id"
    t.index ["user_id", "city", "position"], name: "index_map_points_on_user_city_position"
    t.index ["user_id", "source_place_id"], name: "index_map_points_on_user_and_source_place", unique: true, where: "source_place_id IS NOT NULL"
    t.index ["user_id"], name: "index_map_points_on_user_id"
  end

  create_table "place_photos", force: :cascade do |t|
    t.integer "map_point_id", null: false
    t.binary "data", limit: 1048576, null: false
    t.string "content_type", default: "image/jpeg", null: false
    t.integer "byte_size", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["map_point_id"], name: "index_place_photos_on_map_point_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "handle", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["handle"], name: "index_users_on_handle", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "guides", "users"
  add_foreign_key "map_points", "guides", on_delete: :cascade
  add_foreign_key "map_points", "map_points", column: "imported_from_id", on_delete: :nullify
  add_foreign_key "map_points", "users", column: "source_user_id", on_delete: :nullify
  add_foreign_key "place_photos", "map_points", on_delete: :cascade
end
