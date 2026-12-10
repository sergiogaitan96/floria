require "rails_helper"

# == Schema Information
#
# Table name: scans
#
#  id                 :uuid             not null, primary key
#  captured_at        :datetime         not null
#  model_version      :string
#  notes              :text
#  source             :string           default("phone"), not null
#  stage_counts       :jsonb
#  status             :string           default("uploaded"), not null
#  stems_ready_to_cut :integer
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  captured_by_id     :uuid
#  crop_id            :uuid             not null
#
# Indexes
#
#  index_scans_on_captured_at_and_id  (captured_at,id)
#  index_scans_on_captured_by_id      (captured_by_id)
#  index_scans_on_crop_id             (crop_id)
#
# Foreign Keys
#
#  fk_rails_...  (captured_by_id => users.id)
#  fk_rails_...  (crop_id => crops.id)
#
RSpec.describe Scan, type: :model do
  subject { build(:scan) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires captured_at" do
    is_expected.to validate_presence_of(:captured_at)
  end

  it "requires source" do
    is_expected.to validate_presence_of(:source)
  end

  it "requires status" do
    is_expected.to validate_presence_of(:status)
  end

  it "allows stems_ready_to_cut to be absent" do
    is_expected.to allow_value(nil).for(:stems_ready_to_cut)
  end

  it "allows stage_counts to be absent" do
    is_expected.to allow_value(nil).for(:stage_counts)
  end

  it "accepts counts per bloom stage" do
    is_expected.to allow_value({"tight_bud" => 420, "color_showing" => 260, "open" => 0}).for(:stage_counts)
  end

  it "accepts counts written as JSON text" do
    record = build(:scan, stage_counts: '{"tight_bud": 12}')

    expect(record).to be_valid
    expect(record.stage_counts).to eq("tight_bud" => 12)
  end

  it "rejects stage counts that are not one whole, non-negative count per stage" do
    [[1, 2], {}, {"tight_bud" => -1}, {"tight_bud" => 2.5}, {"tight_bud" => "12"}, {"Tight Bud" => 3}].each do |value|
      record = build(:scan, stage_counts: value)

      expect(record).not_to be_valid, "expected #{value.inspect} to be rejected"
      expect(record.errors.details[:stage_counts]).to include(error: :counts_per_stage)
    end
  end

  it "rejects stage counts that are not JSON" do
    record = build(:scan, stage_counts: "{tight_bud: 12")

    expect(record).not_to be_valid
    expect(record.errors.details[:stage_counts]).to include(error: :invalid)
  end

  it "lists stage counts from bud to bloom, then any other stage by name" do
    counts = {"open" => 3, "wilted" => 1, "tight_bud" => 9, "color_showing" => 4, "bent" => 2}
    expect(create(:scan, stage_counts: counts).reload.stage_count_pairs)
      .to eq([["tight_bud", 9], ["color_showing", 4], ["open", 3], ["bent", 2], ["wilted", 1]])
    expect(build(:scan, stage_counts: nil).stage_count_pairs).to eq([])
  end

  it "allows model_version to be absent" do
    is_expected.to allow_value(nil).for(:model_version)
  end

  it "allows notes to be absent" do
    is_expected.to allow_value(nil).for(:notes)
  end

  it "validates stems_ready_to_cut as an integer" do
    is_expected.to validate_numericality_of(:stems_ready_to_cut).only_integer.is_greater_than_or_equal_to(0)
  end

  it "requires crop" do
    record = build(:scan, crop: nil)
    record.validate

    expect(record.errors[:crop]).not_to be_empty
  end

  it "deletes ScanPhoto records linked by scan" do
    record = create(:scan)
    referencing_record = create(:scan_photo, scan: record)

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(ScanPhoto.exists?(referencing_record.id)).to be(false)
  end
end
