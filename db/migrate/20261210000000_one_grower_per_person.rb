# Each person belongs to exactly one grower's team.
class OneGrowerPerPerson < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    add_index :memberships, :user_id, unique: true, name: "index_memberships_on_user_id_unique", algorithm: :concurrently
    remove_index :memberships, :user_id, name: "index_memberships_on_user_id", algorithm: :concurrently
  end
end
