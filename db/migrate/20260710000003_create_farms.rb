class CreateFarms < ActiveRecord::Migration[8.1]
  def change
    create_table "farms", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "name", null: false
      t.string "location"
      t.decimal "lat"
      t.decimal "lon"
      t.uuid "grower_id", null: false
      t.timestamps null: false
      t.index ["grower_id"], name: "index_farms_on_grower_id"
    end
  end
end
