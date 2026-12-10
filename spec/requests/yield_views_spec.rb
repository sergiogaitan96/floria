require "rails_helper"

RSpec.describe "Yield views", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  around { |example| travel_to(Time.zone.local(2026, 12, 1, 12)) { example.run } }

  let(:monday) { Date.new(2026, 11, 23) }
  let(:maya) { create(:user) }
  let(:grower) { create(:grower).tap { |grower| create(:membership, grower:, user: maya, role: "owner") } }
  let(:farm) { create(:farm, grower:) }
  let(:tunnel) { create(:greenhouse, farm:, identifier: "Tunnel 1") }
  let(:bed) { create(:bed, greenhouse: tunnel, identifier: "T1-B1", area_m2: 30) }
  let(:other_bed) { create(:bed, greenhouse: tunnel, identifier: "GA-B1") }
  let(:variety) { create(:variety, grower:, name: "Potomac White") }
  let(:crop) { create(:crop, bed:, variety:, ending_date: Date.new(2027, 1, 15)) }
  let(:other_crop) { create(:crop, bed: other_bed, variety:) }

  # Another grower's crop, which no Willow Creek page may count.
  let!(:outside_crop) do
    outsider = create(:grower)
    outside_bed = create(:bed, greenhouse: create(:greenhouse, farm: create(:farm, grower: outsider)))
    create(:crop, bed: outside_bed, variety: create(:variety, grower: outsider)).tap do |outside|
      create(:forecast, crop: outside, target_week: monday + 7, stems_p50: 5000)
      create(:harvest, crop: outside, harvest_date: monday, stems: 7000)
      create(:scan, crop: outside)
    end
  end

  before do
    create(:forecast, crop:, target_week: monday, stems_p10: 400, stems_p50: 520, stems_p90: 610)
    create(:forecast, crop:, target_week: monday + 7, stems_p10: 450, stems_p50: 600, stems_p90: 720)
    create(:forecast, crop:, target_week: monday + 14, stems_p50: 900)
    create(:forecast, crop: other_crop, target_week: monday + 14, stems_p50: 500)
    create(:harvest, crop:, harvest_date: monday + 1, stems: 380, grade: "premium")
    create(:harvest, crop:, harvest_date: monday + 1, stems: 90, grade: "standard")
    create(:scan, crop:, status: "processed", stems_ready_to_cut: 610, captured_at: Time.zone.local(2026, 11, 27, 15))
    create(:scan, crop:)
    post "/login", params: {email: maya.email, password: "a sufficiently long password"}
  end

  def text = response.parsed_body.text.squish

  it "shows this week's expected stems, last week's cut, and waiting scans for the person's own crops" do
    get crops_path

    expect(text).to include("Expected this week 600 stems")
    expect(text).to include("Cut last week 470 stems")
    expect(text).to include("Scans waiting 1")
  end

  it "shows each forecast week against the stems cut on a crop's page" do
    get crop_path(crop)

    week = response.parsed_body.at_css("#week-2026-11-23").text.squish
    expect(week).to include("expected 520 (400–610)")
    expect(week).to include("470 stems cut")
    expect(response.parsed_body.at_css("#week-2026-11-30").text.squish).to include("not cut yet")
    expect(text).to include("Latest analyzed scan (Nov 27): 610 stems ready")
  end

  it "rolls a variety up across its beds, week by week" do
    get variety_path(variety)

    row = response.parsed_body.at_css("#rollup-2026-12-07").text.squish
    expect(row).to include("1,400")
    expect(row).to include("T1-B1 900")
    expect(row).to include("GA-B1 500")
    expect(text).to include("Expected, this and next week 2,000 stems")
    expect(text).to include("Cut so far 470 stems")
  end

  it "summarizes the bed's current season" do
    get bed_path(bed)

    expect(text).to include("Forecast to date 1,120 stems")
    expect(text).to include("Cut to date 470 stems")
    expect(text).to include("Stems cut per m² 15.7")
    expect(text).to include("Premium share 81%")
  end

  it "lists each greenhouse's beds on the farm page" do
    get farm_path(farm)

    expect(response.parsed_body.css(".greenhouse-beds a").map(&:text)).to contain_exactly("T1-B1", "GA-B1")
  end
end
