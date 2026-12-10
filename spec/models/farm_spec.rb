require "rails_helper"

# == Schema Information
#
# Table name: farms
#
#  id         :uuid             not null, primary key
#  lat        :decimal(, )
#  location   :string
#  lon        :decimal(, )
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  grower_id  :uuid             not null
#
# Indexes
#
#  index_farms_on_grower_id  (grower_id)
#
# Foreign Keys
#
#  fk_rails_...  (grower_id => growers.id)
#
RSpec.describe Farm, type: :model do
  subject { build(:farm) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires name" do
    is_expected.to validate_presence_of(:name)
  end

  it "allows location to be absent" do
    is_expected.to allow_value(nil).for(:location)
  end

  it "allows lat to be absent" do
    is_expected.to allow_value(nil).for(:lat)
  end

  it "allows lon to be absent" do
    is_expected.to allow_value(nil).for(:lon)
  end

  it "validates lat as a number" do
    is_expected.to validate_numericality_of(:lat)
  end

  it "validates lon as a number" do
    is_expected.to validate_numericality_of(:lon)
  end

  it "requires grower" do
    record = build(:farm, grower: nil)
    record.validate

    expect(record.errors[:grower]).not_to be_empty
  end

  it "prevents deletion while Greenhouse.farm references the record" do
    record = create(:farm)
    referencing_record = create(:greenhouse, farm: record)

    expect(record.destroy).to be(false)

    expect(described_class.exists?(record.id)).to be(true)
    expect(referencing_record.reload.farm_id).to eq(record.id)
  end
end
