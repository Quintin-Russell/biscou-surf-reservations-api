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

ActiveRecord::Schema[8.1].define(version: 2026_11_27_183300) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"

  create_table "accommodation_locations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "capacity"
    t.string "city"
    t.datetime "created_at", null: false
    t.string "location"
    t.string "name"
    t.string "property_type"
    t.datetime "updated_at", null: false
  end

  create_table "accommodations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "accommodation_location_id"
    t.string "accommodation_type"
    t.integer "bed_number"
    t.integer "capacity"
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "activities", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.decimal "base_cost", precision: 8, scale: 2, null: false
    t.datetime "created_at", null: false
    t.string "description"
    t.decimal "duration", precision: 5, scale: 2, null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "activity_availabilities", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "activity_id", null: false
    t.decimal "cost", precision: 8, scale: 2, null: false
    t.datetime "created_at", null: false
    t.date "end_date", null: false
    t.date "start_date", null: false
    t.datetime "updated_at", null: false
    t.index ["activity_id"], name: "index_activity_availabilities_on_activity_id"
  end

  create_table "activity_instructors", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "activity_availability_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["activity_availability_id", "user_id"], name: "index_activity_instructors_on_availability_and_user", unique: true
    t.index ["activity_availability_id"], name: "index_activity_instructors_on_activity_availability_id"
    t.index ["user_id"], name: "index_activity_instructors_on_user_id"
  end

  create_table "events", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "action", null: false
    t.datetime "created_at", null: false
    t.jsonb "data", default: {}, null: false
    t.string "event_type", null: false
    t.datetime "processed_at"
    t.string "source"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index "((data ->> 'reservation_id'::text))", name: "index_events_on_data_reservation_id"
    t.index ["created_at"], name: "index_events_on_created_at_unprocessed", where: "(processed_at IS NULL)"
    t.index ["data"], name: "index_events_on_data", opclass: :jsonb_path_ops, using: :gin
    t.index ["type"], name: "index_events_on_type"
  end

  create_table "sessions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.inet "ip_address"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["expires_at"], name: "index_sessions_on_expires_at"
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "first_name"
    t.string "last_name"
    t.string "nationality"
    t.string "password_digest"
    t.string "permission"
    t.string "phone_number"
    t.string "role"
    t.datetime "updated_at", null: false
  end

  add_foreign_key "activity_availabilities", "activities"
  add_foreign_key "activity_instructors", "activity_availabilities"
  add_foreign_key "activity_instructors", "users"
  add_foreign_key "sessions", "users", on_delete: :cascade
end
