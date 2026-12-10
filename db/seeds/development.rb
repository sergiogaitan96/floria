require "bigdecimal"
require "date"
require "time"
require "base64"
require "stringio"
placeholder_image = Base64.strict_decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR42mN48uQ5AAVfArA0HPBjAAAAAElFTkSuQmCC")

sam = User.find_or_initialize_by(email: "sam@example.com")
sam.assign_attributes(name: "Sam Rivera", admin: true, account_status: 2)
sam.password = "floria demo pass" if sam.new_record? || !sam.password?
sam.save!

maya = User.find_or_initialize_by(email: "maya@example.com")
maya.assign_attributes(name: "Maya Ortiz", account_status: 2)
maya.password = "floria demo pass" if maya.new_record? || !maya.password?
maya.save!

leo = User.find_or_initialize_by(email: "leo@example.com")
leo.assign_attributes(name: "Leo Park", language: "es", account_status: 2)
leo.password = "floria demo pass" if leo.new_record? || !leo.password?
leo.save!

priya = User.find_or_initialize_by(email: "priya@example.com")
priya.assign_attributes(name: "Priya Shah", account_status: 2)
priya.password = "floria demo pass" if priya.new_record? || !priya.password?
priya.save!

willow_creek = Grower.find_or_create_by!(name: "Willow Creek Flowers")

sunridge = Grower.find_or_create_by!(name: "Sunridge Blooms")

Membership.find_or_create_by!(grower: willow_creek, user: maya) do |membership|
  membership.role = "owner"
end

Membership.find_or_create_by!(grower: willow_creek, user: leo) do |membership|
  membership.role = "staff"
end

Membership.find_or_create_by!(grower: sunridge, user: priya) do |membership|
  membership.role = "owner"
end

north_field = Farm.find_or_create_by!(name: "North Field", location: "Sebastopol, CA", lat: BigDecimal("38.4021"), lon: BigDecimal("-122.8239"), grower: willow_creek)

sunridge_home = Farm.find_or_create_by!(name: "Home Farm", location: "Hood River, OR", grower: sunridge)

potomac_white = Variety.find_or_create_by!(grower: willow_creek, name: "Potomac White") do |variety|
  variety.flower_type = "Snapdragon"
  variety.color = "White"
end

rosanne_brown = Variety.find_or_create_by!(grower: willow_creek, name: "Rosanne Brown") do |variety|
  variety.flower_type = "Lisianthus"
  variety.color = "Caf\u00E9 brown"
end

amandine_pink = Variety.find_or_create_by!(grower: sunridge, name: "Amandine Pink") do |variety|
  variety.flower_type = "Ranunculus"
  variety.color = "Pink"
end

tunnel_1 = Greenhouse.find_or_create_by!(farm: north_field, identifier: "Tunnel 1")

house_a = Greenhouse.find_or_create_by!(farm: north_field, identifier: "Greenhouse A")

sun_house = Greenhouse.find_or_create_by!(farm: sunridge_home, identifier: "Main house")

t1_b1 = Bed.find_or_create_by!(greenhouse: tunnel_1, identifier: "T1-B1") do |bed|
  bed.area_m2 = BigDecimal(30)
end

t1_b2 = Bed.find_or_create_by!(greenhouse: tunnel_1, identifier: "T1-B2") do |bed|
  bed.area_m2 = BigDecimal(30)
end

ga_b1 = Bed.find_or_create_by!(greenhouse: house_a, identifier: "GA-B1") do |bed|
  bed.area_m2 = BigDecimal(24)
end

mh_b1 = Bed.find_or_create_by!(greenhouse: sun_house, identifier: "MH-B1") do |bed|
  bed.area_m2 = BigDecimal(20)
end

snap_t1b1 = Crop.find_or_create_by!(planting_date: Date.iso8601("2026-09-15"), ending_date: Date.iso8601("2027-01-15"), planted_area_m2: BigDecimal(30), bed: t1_b1, variety: potomac_white)

snap_gab1 = Crop.find_or_create_by!(planting_date: Date.iso8601("2026-09-29"), ending_date: Date.iso8601("2027-01-31"), planted_area_m2: BigDecimal(24), bed: ga_b1, variety: potomac_white)

lis_t1b2 = Crop.find_or_create_by!(planting_date: Date.iso8601("2026-08-20"), ending_date: Date.iso8601("2026-12-20"), planted_area_m2: BigDecimal(30), bed: t1_b2, variety: rosanne_brown)

Crop.find_or_create_by!(planting_date: Date.iso8601("2026-10-10"), planted_area_m2: BigDecimal(20), bed: mh_b1, variety: amandine_pink)

Forecast.find_or_create_by!(target_week: Date.iso8601("2026-11-23"), stems_p10: 400, stems_p50: 520, stems_p90: 610, issued_on: Date.iso8601("2026-11-16"), crop: snap_t1b1)

Forecast.find_or_create_by!(target_week: Date.iso8601("2026-11-30"), stems_p10: 450, stems_p50: 600, stems_p90: 720, issued_on: Date.iso8601("2026-11-23"), crop: snap_t1b1)

Forecast.find_or_create_by!(target_week: Date.iso8601("2026-12-07"), stems_p10: 700, stems_p50: 900, stems_p90: 1050, issued_on: Date.iso8601("2026-11-23"), crop: snap_t1b1)

Forecast.find_or_create_by!(target_week: Date.iso8601("2026-12-07"), stems_p10: 380, stems_p50: 500, stems_p90: 610, issued_on: Date.iso8601("2026-11-23"), crop: snap_gab1)

Forecast.find_or_create_by!(target_week: Date.iso8601("2026-11-23"), stems_p10: 220, stems_p50: 280, stems_p90: 330, issued_on: Date.iso8601("2026-11-16"), crop: lis_t1b2)

Harvest.find_or_create_by!(harvest_date: Date.iso8601("2026-11-24"), grade: "premium", stems: 380, crop: snap_t1b1, recorded_by: leo)

Harvest.find_or_create_by!(harvest_date: Date.iso8601("2026-11-24"), grade: "standard", stems: 90, crop: snap_t1b1, recorded_by: leo)

Harvest.find_or_create_by!(harvest_date: Date.iso8601("2026-11-26"), grade: "premium", stems: 210, crop: lis_t1b2, recorded_by: maya)

Harvest.find_or_create_by!(harvest_date: Date.iso8601("2026-11-26"), grade: "seconds", stems: 35, crop: lis_t1b2, recorded_by: maya)

snap_t1b1_nov27 = Scan.find_or_create_by!(captured_at: Time.iso8601("2026-11-27T15:00:00Z"), source: "phone", status: "processed", stems_ready_to_cut: 610, model_version: "stage-counter-0.1", stage_counts: JSON.parse("{\"open\":35,\"tight_bud\":420,\"color_showing\":260}"), crop: snap_t1b1, captured_by: leo)

snap_t1b1_nov30 = Scan.find_or_create_by!(captured_at: Time.iso8601("2026-11-30T14:30:00Z"), source: "phone", status: "uploaded", crop: snap_t1b1, captured_by: leo)

ScanPhoto.find_or_create_by!(caption: "Row A, north end", scan: snap_t1b1_nov27) do |scan_photo|
  scan_photo.image.attach(io: StringIO.new(placeholder_image), filename: "placeholder.png", content_type: "image/png", service_name: "local")
end

ScanPhoto.find_or_create_by!(caption: "Row B, south end", scan: snap_t1b1_nov27) do |scan_photo|
  scan_photo.image.attach(io: StringIO.new(placeholder_image), filename: "placeholder.png", content_type: "image/png", service_name: "local")
end

ScanPhoto.find_or_create_by!(caption: "Row A", scan: snap_t1b1_nov30) do |scan_photo|
  scan_photo.image.attach(io: StringIO.new(placeholder_image), filename: "placeholder.png", content_type: "image/png", service_name: "local")
end
