require "rails_helper"

# == Schema Information
#
# Table name: beds
#
#  id            :uuid             not null, primary key
#  area_m2       :decimal(, )
#  identifier    :string           not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  greenhouse_id :uuid             not null
#
# Indexes
#
#  index_beds_on_greenhouse_id_and_identifier  (greenhouse_id,identifier) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (greenhouse_id => greenhouses.id)
#
RSpec.describe Bed, type: :model do
  subject { build(:bed) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires identifier" do
    is_expected.to validate_presence_of(:identifier)
  end

  it "allows area_m2 to be absent" do
    is_expected.to allow_value(nil).for(:area_m2)
  end

  it "validates area_m2 as a number" do
    is_expected.to validate_numericality_of(:area_m2)
  end

  it "requires greenhouse" do
    record = build(:bed, greenhouse: nil)
    record.validate

    expect(record.errors[:greenhouse]).not_to be_empty
  end

  it "requires greenhouse and identifier to be unique" do
    existing = create(:bed)

    expect(existing).to validate_uniqueness_of(:identifier).scoped_to(:greenhouse_id)
  end

  it "prevents deletion while Crop.bed references the record" do
    record = create(:bed)
    referencing_record = create(:crop, bed: record)

    expect(record.destroy).to be(false)

    expect(described_class.exists?(record.id)).to be(true)
    expect(referencing_record.reload.bed_id).to eq(record.id)
  end
end
