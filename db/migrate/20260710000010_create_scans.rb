class CreateScans < ActiveRecord::Migration[8.1]
  def change
    create_table "scans", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.datetime "captured_at", null: false
      t.string "source", default: "phone", null: false
      t.string "status", default: "uploaded", null: false
      t.integer "stems_ready_to_cut"
      t.jsonb "stage_counts"
      t.string "model_version"
      t.text "notes"
      t.uuid "crop_id", null: false
      t.uuid "captured_by_id"
      t.timestamps null: false
      t.index ["crop_id"], name: "index_scans_on_crop_id"
      t.index ["captured_by_id"], name: "index_scans_on_captured_by_id"
      t.index ["captured_at", "id"], name: "index_scans_on_captured_at_and_id"
    end
  end
end
