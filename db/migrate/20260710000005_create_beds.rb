class CreateBeds < ActiveRecord::Migration[8.1]
  def change
    create_table "beds", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "identifier", null: false
      t.decimal "area_m2"
      t.uuid "greenhouse_id", null: false
      t.timestamps null: false
      t.index ["greenhouse_id", "identifier"], name: "index_beds_on_greenhouse_id_and_identifier", unique: true
    end
  end
end
