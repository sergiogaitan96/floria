class CreateGrowers < ActiveRecord::Migration[8.1]
  def change
    create_table "growers", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "name", null: false
      t.timestamps null: false
    end
  end
end
