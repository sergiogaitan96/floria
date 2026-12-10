require "rails_helper"

# == Schema Information
#
# Table name: growers
#
#  id         :uuid             not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
RSpec.describe Grower, type: :model do
  subject { build(:grower) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires name" do
    is_expected.to validate_presence_of(:name)
  end

  it "deletes Membership records linked by grower" do
    record = create(:grower)
    referencing_record = create(:membership, grower: record)
    retained_user = referencing_record.user

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(Membership.exists?(referencing_record.id)).to be(false)
    expect(User.exists?(retained_user.id)).to be(true)
  end

  it "prevents deletion while Farm.grower references the record" do
    record = create(:grower)
    referencing_record = create(:farm, grower: record)

    expect(record.destroy).to be(false)

    expect(described_class.exists?(record.id)).to be(true)
    expect(referencing_record.reload.grower_id).to eq(record.id)
  end

  it "prevents deletion while Variety.grower references the record" do
    record = create(:grower)
    referencing_record = create(:variety, grower: record)

    expect(record.destroy).to be(false)

    expect(described_class.exists?(record.id)).to be(true)
    expect(referencing_record.reload.grower_id).to eq(record.id)
  end
end
