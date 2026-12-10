require "rails_helper"

RSpec.describe "Crop forecasts", type: :request do
  it "new prevents a guest from accessing protected records" do
    parent_record = create(:crop)
    get new_crop_forecast_path(parent_record)
    expect(response).to redirect_to("/login")
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:crop)
    submitted_values = {target_week: Date.new(2000, 1, 1, Date::GREGORIAN), stems_p10: 1, stems_p50: 1, stems_p90: 1, issued_on: Date.new(2000, 1, 1, Date::GREGORIAN), model_version: "model_version"}
    expect {
      post crop_forecasts_path(parent_record), params: {forecast: submitted_values}
    }.not_to change(Forecast, :count)
    expect(response).to redirect_to("/login")
  end
end
