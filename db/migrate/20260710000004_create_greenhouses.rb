class CreateGreenhouses < ActiveRecord::Migration[8.1]
  def change
    create_table "greenhouses", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "identifier", null: false
      t.uuid "farm_id", null: false
      t.timestamps null: false
      t.index ["farm_id", "identifier"], name: "index_greenhouses_on_farm_id_and_identifier", unique: true
    end
  end
end
