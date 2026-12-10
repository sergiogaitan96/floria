require "rails_helper"

RSpec.describe YieldSummary do
  let(:crop) { create(:crop) }
  let(:other_crop) { create(:crop) }
  let(:monday) { Date.new(2026, 11, 23) }

  def summary(*crops) = described_class.new(Crop.where(id: crops.map(&:id)))

  it "totals the forecast band and the stems cut each week" do
    create(:forecast, crop:, target_week: monday, stems_p10: 400, stems_p50: 520, stems_p90: 610)
    create(:harvest, crop:, harvest_date: monday + 1, stems: 380, grade: "premium")
    create(:harvest, crop:, harvest_date: monday + 1, stems: 90, grade: "standard")

    week = summary(crop).weeks.sole

    expect(week).to have_attributes(starts_on: monday, p10: 400, p50: 520, p90: 610, cut: 470)
  end

  it "counts only the latest forecast for a crop and week" do
    create(:forecast, crop:, target_week: monday, stems_p50: 500, issued_on: monday - 14)
    create(:forecast, crop:, target_week: monday + 2, stems_p50: 450, issued_on: monday - 7)

    expect(summary(crop).week(monday).p50).to eq(450)
  end

  it "adds crops together and keeps each crop's share" do
    create(:forecast, crop:, target_week: monday, stems_p50: 900)
    create(:forecast, crop: other_crop, target_week: monday, stems_p50: 500)

    week = summary(crop, other_crop).week(monday)

    expect(week.p50).to eq(1400)
    expect(week.expected_by_crop).to eq(crop.id => 900, other_crop.id => 500)
  end

  it "uses P50 when a forecast has no low or high value" do
    create(:forecast, crop:, target_week: monday, stems_p50: 300)

    expect(summary(crop).week(monday)).to have_attributes(p10: 300, p90: 300)
  end

  it "shows a week with a harvest and no forecast" do
    create(:harvest, crop:, harvest_date: monday, stems: 40)

    expect(summary(crop).weeks.sole).to have_attributes(p50: nil, cut: 40, forecast?: false)
  end

  it "leaves out crops outside the relation" do
    create(:forecast, crop: other_crop, target_week: monday, stems_p50: 500)
    create(:harvest, crop: other_crop, harvest_date: monday, stems: 40)

    expect(summary(crop).weeks).to be_empty
  end

  it "totals expected and cut stems up to a date and the premium share" do
    create(:forecast, crop:, target_week: monday, stems_p50: 520)
    create(:forecast, crop:, target_week: monday + 7, stems_p50: 600)
    create(:harvest, crop:, harvest_date: monday, stems: 380, grade: "premium")
    create(:harvest, crop:, harvest_date: monday + 1, stems: 90, grade: "standard")
    create(:harvest, crop:, harvest_date: monday + 7, stems: 30, grade: "premium")

    result = summary(crop)

    expect(result.expected_through(monday + 3)).to eq(520)
    expect(result.cut_through(monday + 3)).to eq(470)
    expect(result.expected_between(monday..(monday + 13))).to eq(1120)
    expect(result.premium_share).to be_within(0.001).of(410.0 / 500)
  end

  it "has no premium share before anything is cut" do
    expect(summary(crop).premium_share).to be_nil
  end
end
