require "rails_helper"

# == Schema Information
#
# Table name: crops
#
#  id              :uuid             not null, primary key
#  ending_date     :date
#  notes           :text
#  planted_area_m2 :decimal(, )
#  planting_date   :date             not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  bed_id          :uuid             not null
#  variety_id      :uuid             not null
#
# Indexes
#
#  index_crops_on_bed_id                (bed_id)
#  index_crops_on_planting_date_and_id  (planting_date,id)
#  index_crops_on_variety_id            (variety_id)
#
# Foreign Keys
#
#  fk_rails_...  (bed_id => beds.id)
#  fk_rails_...  (variety_id => varieties.id)
#
RSpec.describe Crop, type: :model do
  subject { build(:crop) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires planting_date" do
    is_expected.to validate_presence_of(:planting_date)
  end

  it "allows ending_date to be absent" do
    is_expected.to allow_value(nil).for(:ending_date)
  end

  it "allows planted_area_m2 to be absent" do
    is_expected.to allow_value(nil).for(:planted_area_m2)
  end

  it "allows notes to be absent" do
    is_expected.to allow_value(nil).for(:notes)
  end

  it "validates planted_area_m2 as a number" do
    is_expected.to validate_numericality_of(:planted_area_m2)
  end

  it "requires bed" do
    record = build(:crop, bed: nil)
    record.validate

    expect(record.errors[:bed]).not_to be_empty
  end

  it "requires variety" do
    record = build(:crop, variety: nil)
    record.validate

    expect(record.errors[:variety]).not_to be_empty
  end

  it "deletes Forecast records linked by crop" do
    record = create(:crop)
    referencing_record = create(:forecast, crop: record)

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(Forecast.exists?(referencing_record.id)).to be(false)
  end

  it "prevents deletion while Harvest.crop references the record" do
    record = create(:crop)
    referencing_record = create(:harvest, crop: record)

    expect(record.destroy).to be(false)

    expect(described_class.exists?(record.id)).to be(true)
    expect(referencing_record.reload.crop_id).to eq(record.id)
  end

  it "deletes Scan records linked by crop" do
    record = create(:crop)
    referencing_record = create(:scan, crop: record)

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(Scan.exists?(referencing_record.id)).to be(false)
  end
end
