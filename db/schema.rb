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

ActiveRecord::Schema[8.1].define(version: 2026_12_10_000000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.uuid "record_id", null: false
    t.uuid "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id", unique: true
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.uuid "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "beds", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "identifier", null: false
    t.decimal "area_m2"
    t.uuid "greenhouse_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["greenhouse_id", "identifier"], name: "index_beds_on_greenhouse_id_and_identifier", unique: true
  end

  create_table "crops", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.date "planting_date", null: false
    t.date "ending_date"
    t.decimal "planted_area_m2"
    t.text "notes"
    t.uuid "bed_id", null: false
    t.uuid "variety_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["bed_id"], name: "index_crops_on_bed_id"
    t.index ["planting_date", "id"], name: "index_crops_on_planting_date_and_id"
    t.index ["variety_id"], name: "index_crops_on_variety_id"
  end

  create_table "farms", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "location"
    t.decimal "lat"
    t.decimal "lon"
    t.uuid "grower_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["grower_id"], name: "index_farms_on_grower_id"
  end

  create_table "forecasts", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.date "target_week", null: false
    t.integer "stems_p10"
    t.integer "stems_p50", null: false
    t.integer "stems_p90"
    t.date "issued_on", null: false
    t.string "model_version"
    t.uuid "crop_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["crop_id"], name: "index_forecasts_on_crop_id"
    t.index ["target_week", "id"], name: "index_forecasts_on_target_week_and_id"
  end

  create_table "greenhouses", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "identifier", null: false
    t.uuid "farm_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["farm_id", "identifier"], name: "index_greenhouses_on_farm_id_and_identifier", unique: true
  end

  create_table "growers", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "harvests", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.date "harvest_date", null: false
    t.string "grade", default: "standard", null: false
    t.integer "stems", null: false
    t.text "notes"
    t.uuid "crop_id", null: false
    t.uuid "recorded_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["crop_id"], name: "index_harvests_on_crop_id"
    t.index ["harvest_date", "id"], name: "index_harvests_on_harvest_date_and_id"
    t.index ["recorded_by_id"], name: "index_harvests_on_recorded_by_id"
  end

  create_table "memberships", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "role", default: "staff", null: false
    t.uuid "grower_id", null: false
    t.uuid "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["grower_id", "user_id"], name: "index_memberships_on_grower_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_memberships_on_user_id_unique", unique: true
  end

  create_table "scan_photos", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "caption"
    t.uuid "scan_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["scan_id"], name: "index_scan_photos_on_scan_id"
  end

  create_table "scans", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.datetime "captured_at", null: false
    t.string "source", default: "phone", null: false
    t.string "status", default: "uploaded", null: false
    t.integer "stems_ready_to_cut"
    t.jsonb "stage_counts"
    t.string "model_version"
    t.text "notes"
    t.uuid "crop_id", null: false
    t.uuid "captured_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["captured_at", "id"], name: "index_scans_on_captured_at_and_id"
    t.index ["captured_by_id"], name: "index_scans_on_captured_by_id"
    t.index ["crop_id"], name: "index_scans_on_crop_id"
  end

  create_table "user_lockouts", id: :uuid, default: nil, force: :cascade do |t|
    t.string "key", null: false
    t.datetime "deadline", null: false
    t.datetime "email_last_sent"
  end

  create_table "user_login_failures", id: :uuid, default: nil, force: :cascade do |t|
    t.integer "number", default: 1, null: false
  end

  create_table "user_password_hashes", id: :uuid, default: nil, force: :cascade do |t|
    t.string "password_hash", null: false
  end

  create_table "user_password_reset_keys", id: :uuid, default: nil, force: :cascade do |t|
    t.string "key", null: false
    t.datetime "deadline", null: false
    t.datetime "email_last_sent", default: -> { "CURRENT_TIMESTAMP" }, null: false
  end

  create_table "user_remember_keys", id: :uuid, default: nil, force: :cascade do |t|
    t.string "key", null: false
    t.datetime "deadline", null: false
  end

  create_table "users", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "language", default: "en", null: false
    t.boolean "admin", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "email", limit: 254, null: false
    t.integer "account_status", default: 2, null: false
    t.index ["email"], name: "users_email_unique", unique: true
    t.check_constraint "account_status = ANY (ARRAY[1, 2])", name: "users_account_status_allowed"
    t.check_constraint "email::text = lower(btrim(email::text))", name: "users_email_canonical"
  end

  create_table "varieties", id: :uuid, default: -> { "uuidv7()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "flower_type", null: false
    t.string "color"
    t.text "notes"
    t.uuid "grower_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["grower_id", "name"], name: "index_varieties_on_grower_id_and_name", unique: true
    t.index ["name", "id"], name: "index_varieties_on_name_and_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "beds", "greenhouses"
  add_foreign_key "crops", "beds"
  add_foreign_key "crops", "varieties"
  add_foreign_key "farms", "growers"
  add_foreign_key "forecasts", "crops"
  add_foreign_key "greenhouses", "farms"
  add_foreign_key "harvests", "crops"
  add_foreign_key "harvests", "users", column: "recorded_by_id"
  add_foreign_key "memberships", "growers"
  add_foreign_key "memberships", "users"
  add_foreign_key "scan_photos", "scans"
  add_foreign_key "scans", "crops"
  add_foreign_key "scans", "users", column: "captured_by_id"
  add_foreign_key "user_lockouts", "users", column: "id", name: "user_lockouts_users_fk", on_delete: :cascade
  add_foreign_key "user_login_failures", "users", column: "id", name: "user_login_failures_users_fk", on_delete: :cascade
  add_foreign_key "user_password_hashes", "users", column: "id", name: "user_password_hashes_users_fk", on_delete: :cascade
  add_foreign_key "user_password_reset_keys", "users", column: "id", name: "user_password_reset_keys_users_fk", on_delete: :cascade
  add_foreign_key "user_remember_keys", "users", column: "id", name: "user_remember_keys_users_fk", on_delete: :cascade
  add_foreign_key "varieties", "growers"
end
