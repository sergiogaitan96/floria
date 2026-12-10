class AddForeignKeys < ActiveRecord::Migration[8.1]
  def change
    add_foreign_key "memberships", "growers", column: "grower_id"
    add_foreign_key "memberships", "users", column: "user_id"
    add_foreign_key "farms", "growers", column: "grower_id"
    add_foreign_key "greenhouses", "farms", column: "farm_id"
    add_foreign_key "beds", "greenhouses", column: "greenhouse_id"
    add_foreign_key "varieties", "growers", column: "grower_id"
    add_foreign_key "crops", "beds", column: "bed_id"
    add_foreign_key "crops", "varieties", column: "variety_id"
    add_foreign_key "forecasts", "crops", column: "crop_id"
    add_foreign_key "harvests", "crops", column: "crop_id"
    add_foreign_key "harvests", "users", column: "recorded_by_id"
    add_foreign_key "scans", "crops", column: "crop_id"
    add_foreign_key "scans", "users", column: "captured_by_id"
    add_foreign_key "scan_photos", "scans", column: "scan_id"
  end
end
