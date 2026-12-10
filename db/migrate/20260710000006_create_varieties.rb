class CreateVarieties < ActiveRecord::Migration[8.1]
  def change
    create_table "varieties", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "name", null: false
      t.string "flower_type", null: false
      t.string "color"
      t.text "notes"
      t.uuid "grower_id", null: false
      t.timestamps null: false
      t.index ["name", "id"], name: "index_varieties_on_name_and_id"
      t.index ["grower_id", "name"], name: "index_varieties_on_grower_id_and_name", unique: true
    end
  end
end
