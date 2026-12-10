require "rails_helper"

# == Schema Information
#
# Table name: forecasts
#
#  id            :uuid             not null, primary key
#  issued_on     :date             not null
#  model_version :string
#  stems_p10     :integer
#  stems_p50     :integer          not null
#  stems_p90     :integer
#  target_week   :date             not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  crop_id       :uuid             not null
#
# Indexes
#
#  index_forecasts_on_crop_id             (crop_id)
#  index_forecasts_on_target_week_and_id  (target_week,id)
#
# Foreign Keys
#
#  fk_rails_...  (crop_id => crops.id)
#
RSpec.describe Forecast, type: :model do
  subject { build(:forecast) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires target_week" do
    is_expected.to validate_presence_of(:target_week)
  end

  it "allows stems_p10 to be absent" do
    is_expected.to allow_value(nil).for(:stems_p10)
  end

  it "requires stems_p50" do
    is_expected.not_to allow_value(nil).for(:stems_p50)
  end

  it "allows stems_p90 to be absent" do
    is_expected.to allow_value(nil).for(:stems_p90)
  end

  it "requires issued_on" do
    is_expected.to validate_presence_of(:issued_on)
  end

  it "allows model_version to be absent" do
    is_expected.to allow_value(nil).for(:model_version)
  end

  it "validates stems_p10 as an integer" do
    is_expected.to validate_numericality_of(:stems_p10).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates stems_p50 as an integer" do
    is_expected.to validate_numericality_of(:stems_p50).only_integer.is_greater_than_or_equal_to(0)
  end

  it "validates stems_p90 as an integer" do
    is_expected.to validate_numericality_of(:stems_p90).only_integer.is_greater_than_or_equal_to(0)
  end

  it "requires crop" do
    record = build(:forecast, crop: nil)
    record.validate

    expect(record.errors[:crop]).not_to be_empty
  end
end
