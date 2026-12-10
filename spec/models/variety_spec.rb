require "rails_helper"

# == Schema Information
#
# Table name: varieties
#
#  id          :uuid             not null, primary key
#  color       :string
#  flower_type :string           not null
#  name        :string           not null
#  notes       :text
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  grower_id   :uuid             not null
#
# Indexes
#
#  index_varieties_on_grower_id_and_name  (grower_id,name) UNIQUE
#  index_varieties_on_name_and_id         (name,id)
#
# Foreign Keys
#
#  fk_rails_...  (grower_id => growers.id)
#
RSpec.describe Variety, type: :model do
  subject { build(:variety) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires name" do
    is_expected.to validate_presence_of(:name)
  end

  it "requires flower_type" do
    is_expected.to validate_presence_of(:flower_type)
  end

  it "allows color to be absent" do
    is_expected.to allow_value(nil).for(:color)
  end

  it "allows notes to be absent" do
    is_expected.to allow_value(nil).for(:notes)
  end

  it "requires grower" do
    record = build(:variety, grower: nil)
    record.validate

    expect(record.errors[:grower]).not_to be_empty
  end

  it "requires grower and name to be unique" do
    existing = create(:variety)

    expect(existing).to validate_uniqueness_of(:name).scoped_to(:grower_id)
  end

  it "prevents deletion while Crop.variety references the record" do
    record = create(:variety)
    referencing_record = create(:crop, variety: record)

    expect(record.destroy).to be(false)

    expect(described_class.exists?(record.id)).to be(true)
    expect(referencing_record.reload.variety_id).to eq(record.id)
  end
end
