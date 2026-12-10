class CreateMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table "memberships", id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string "role", default: "staff", null: false
      t.uuid "grower_id", null: false
      t.uuid "user_id", null: false
      t.timestamps null: false
      t.index ["user_id"], name: "index_memberships_on_user_id"
      t.index ["grower_id", "user_id"], name: "index_memberships_on_grower_id_and_user_id", unique: true
    end
  end
end
