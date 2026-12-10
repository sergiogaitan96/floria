require "rails_helper"

# == Schema Information
#
# Table name: greenhouses
#
#  id         :uuid             not null, primary key
#  identifier :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  farm_id    :uuid             not null
#
# Indexes
#
#  index_greenhouses_on_farm_id_and_identifier  (farm_id,identifier) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (farm_id => farms.id)
#
RSpec.describe Greenhouse, type: :model do
  subject { build(:greenhouse) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires identifier" do
    is_expected.to validate_presence_of(:identifier)
  end

  it "requires farm" do
    record = build(:greenhouse, farm: nil)
    record.validate

    expect(record.errors[:farm]).not_to be_empty
  end

  it "requires farm and identifier to be unique" do
    existing = create(:greenhouse)

    expect(existing).to validate_uniqueness_of(:identifier).scoped_to(:farm_id)
  end

  it "prevents deletion while Bed.greenhouse references the record" do
    record = create(:greenhouse)
    referencing_record = create(:bed, greenhouse: record)

    expect(record.destroy).to be(false)

    expect(described_class.exists?(record.id)).to be(true)
    expect(referencing_record.reload.greenhouse_id).to eq(record.id)
  end
end
