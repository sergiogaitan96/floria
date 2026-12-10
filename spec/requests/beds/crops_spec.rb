require "rails_helper"

RSpec.describe "Bed crops", type: :request do
  it "new prevents a guest from accessing protected records" do
    parent_record = create(:bed)
    get new_bed_crop_path(parent_record)
    expect(response).to redirect_to("/login")
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:bed)
    submitted_values = {variety_id: create(:variety).id, planting_date: Date.new(2000, 1, 1, Date::GREGORIAN), ending_date: Date.new(2000, 1, 1, Date::GREGORIAN), planted_area_m2: BigDecimal("1.0"), notes: "notes"}
    expect {
      post bed_crops_path(parent_record), params: {crop: submitted_values}
    }.not_to change(Crop, :count)
    expect(response).to redirect_to("/login")
  end

  it "new_variety_options refuses a signed-out request" do
    parent_record = create(:bed)
    get new_bed_crop_variety_options_path(parent_record), params: {q: ""}
    expect(response).to have_http_status(:not_found)
  end
end
