class CreateForecasts < ActiveRecord::Migration[8.1]
  def change
    create_table "forecasts", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.date "target_week", null: false
      t.integer "stems_p10"
      t.integer "stems_p50", null: false
      t.integer "stems_p90"
      t.date "issued_on", null: false
      t.string "model_version"
      t.uuid "crop_id", null: false
      t.timestamps null: false
      t.index ["crop_id"], name: "index_forecasts_on_crop_id"
      t.index ["target_week", "id"], name: "index_forecasts_on_target_week_and_id"
    end
  end
end
