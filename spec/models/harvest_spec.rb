require "rails_helper"

# == Schema Information
#
# Table name: harvests
#
#  id             :uuid             not null, primary key
#  grade          :string           default("standard"), not null
#  harvest_date   :date             not null
#  notes          :text
#  stems          :integer          not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  crop_id        :uuid             not null
#  recorded_by_id :uuid
#
# Indexes
#
#  index_harvests_on_crop_id              (crop_id)
#  index_harvests_on_harvest_date_and_id  (harvest_date,id)
#  index_harvests_on_recorded_by_id       (recorded_by_id)
#
# Foreign Keys
#
#  fk_rails_...  (crop_id => crops.id)
#  fk_rails_...  (recorded_by_id => users.id)
#
RSpec.describe Harvest, type: :model do
  subject { build(:harvest) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires harvest_date" do
    is_expected.to validate_presence_of(:harvest_date)
  end

  it "requires grade" do
    is_expected.to validate_presence_of(:grade)
  end

  it "requires stems" do
    is_expected.not_to allow_value(nil).for(:stems)
  end

  it "allows notes to be absent" do
    is_expected.to allow_value(nil).for(:notes)
  end

  it "validates stems as an integer" do
    is_expected.to validate_numericality_of(:stems).only_integer.is_greater_than_or_equal_to(0)
  end

  it "requires crop" do
    record = build(:harvest, crop: nil)
    record.validate

    expect(record.errors[:crop]).not_to be_empty
  end
end
