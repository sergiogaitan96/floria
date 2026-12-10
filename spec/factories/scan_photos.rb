# == Schema Information
#
# Table name: scan_photos
#
#  id         :uuid             not null, primary key
#  caption    :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  scan_id    :uuid             not null
#
# Indexes
#
#  index_scan_photos_on_scan_id  (scan_id)
#
# Foreign Keys
#
#  fk_rails_...  (scan_id => scans.id)
#
FactoryBot.define do
  factory :scan_photo, class: "ScanPhoto" do
    image { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/firstdraft-image.png"), "image/png") }
    association :scan, factory: :scan
  end
end
