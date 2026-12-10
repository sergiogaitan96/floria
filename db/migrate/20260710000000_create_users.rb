class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table "users", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "name", null: false
      t.string "language", default: "en", null: false
      t.boolean "admin", default: false, null: false
      t.timestamps null: false
    end
  end
end
