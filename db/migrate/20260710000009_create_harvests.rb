class CreateHarvests < ActiveRecord::Migration[8.1]
  def change
    create_table "harvests", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.date "harvest_date", null: false
      t.string "grade", default: "standard", null: false
      t.integer "stems", null: false
      t.text "notes"
      t.uuid "crop_id", null: false
      t.uuid "recorded_by_id"
      t.timestamps null: false
      t.index ["crop_id"], name: "index_harvests_on_crop_id"
      t.index ["recorded_by_id"], name: "index_harvests_on_recorded_by_id"
      t.index ["harvest_date", "id"], name: "index_harvests_on_harvest_date_and_id"
    end
  end
end
