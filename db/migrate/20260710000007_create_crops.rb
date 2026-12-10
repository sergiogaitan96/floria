class CreateCrops < ActiveRecord::Migration[8.1]
  def change
    create_table "crops", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.date "planting_date", null: false
      t.date "ending_date"
      t.decimal "planted_area_m2"
      t.text "notes"
      t.uuid "bed_id", null: false
      t.uuid "variety_id", null: false
      t.timestamps null: false
      t.index ["bed_id"], name: "index_crops_on_bed_id"
      t.index ["variety_id"], name: "index_crops_on_variety_id"
      t.index ["planting_date", "id"], name: "index_crops_on_planting_date_and_id"
    end
  end
end
