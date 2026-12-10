require "rails_helper"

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
RSpec.describe ScanPhoto, type: :model do
  subject { build(:scan_photo) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "allows caption to be absent" do
    is_expected.to allow_value(nil).for(:caption)
  end

  it "validates image as an image" do
    record = build(:scan_photo, image: Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/firstdraft-image.png"), "image/png"))
    record.validate

    expect(record.errors).not_to be_of_kind(:image, :image)

    record.image = Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/firstdraft-file.txt"), "text/plain")
    record.validate

    expect(record.errors).to be_of_kind(:image, :image)
  end

  it "requires scan" do
    record = build(:scan_photo, scan: nil)
    record.validate

    expect(record.errors[:scan]).not_to be_empty
  end
end
