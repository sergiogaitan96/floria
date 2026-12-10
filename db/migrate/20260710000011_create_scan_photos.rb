class CreateScanPhotos < ActiveRecord::Migration[8.1]
  def change
    create_table "scan_photos", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "caption"
      t.uuid "scan_id", null: false
      t.timestamps null: false
      t.index ["scan_id"], name: "index_scan_photos_on_scan_id"
    end
  end
end
