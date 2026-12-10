require "rails_helper"

RSpec.describe "Forecast", type: :request do
  include ActionView::RecordIdentifier

  it "show shows the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get forecast_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "show prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    get forecast_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(forecast_path(record))
  end

  it "show prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get forecast_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "edit accepts a permitted edit request" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_forecast_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    get edit_forecast_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_forecast_path(record))
  end

  it "edit prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_forecast_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "update persists the submitted changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    target_week_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    stems_p10_value = 2
    stems_p50_value = 2
    stems_p90_value = 2
    issued_on_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    model_version_value = "model_version_updated"
    expect(record.target_week).not_to eq(target_week_value)
    patch forecast_path(record), params: {forecast: {target_week: target_week_value, stems_p10: stems_p10_value, stems_p50: stems_p50_value, stems_p90: stems_p90_value, issued_on: issued_on_value, model_version: model_version_value}}
    record.reload
    expect(response).to redirect_to(crop_path(record.crop_id))
    expect(record.target_week).to eq(target_week_value)
    expect(record.stems_p10).to eq(stems_p10_value)
    expect(record.stems_p50).to eq(stems_p50_value)
    expect(record.stems_p90).to eq(stems_p90_value)
    expect(record.issued_on).to eq(issued_on_value)
    expect(record.model_version).to eq(model_version_value)
  end

  it "update rejects a missing target_week without persisting changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    stems_p10_value = 2
    stems_p50_value = 2
    stems_p90_value = 2
    issued_on_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    model_version_value = "model_version_updated"
    original_attributes = record.attributes
    patch forecast_path(record), params: {forecast: {stems_p10: stems_p10_value, stems_p50: stems_p50_value, stems_p90: stems_p90_value, issued_on: issued_on_value, model_version: model_version_value, target_week: nil}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "update prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    target_week_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    stems_p10_value = 2
    stems_p50_value = 2
    stems_p90_value = 2
    issued_on_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    model_version_value = "model_version_updated"
    original_attributes = record.attributes
    patch forecast_path(record), params: {forecast: {target_week: target_week_value, stems_p10: stems_p10_value, stems_p50: stems_p50_value, stems_p90: stems_p90_value, issued_on: issued_on_value, model_version: model_version_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to redirect_to("/login")
  end

  it "update prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    target_week_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    stems_p10_value = 2
    stems_p50_value = 2
    stems_p90_value = 2
    issued_on_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    model_version_value = "model_version_updated"
    original_attributes = record.attributes
    patch forecast_path(record), params: {forecast: {target_week: target_week_value, stems_p10: stems_p10_value, stems_p50: stems_p50_value, stems_p90: stems_p90_value, issued_on: issued_on_value, model_version: model_version_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:not_found)
  end

  it "destroy removes the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expected_destination = crop_path(record.crop_id)
    expect {
      delete forecast_path(record)
    }.to change { Forecast.exists?(record.id) }.from(true).to(false)
    expect(response).to redirect_to(expected_destination)
  end

  it "destroy prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    expect {
      delete forecast_path(record)
    }.not_to change { Forecast.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end

  it "destroy prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:forecast, crop: related_crop)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete forecast_path(record)
    }.not_to change { Forecast.exists?(record.id) }
    expect(response).to have_http_status(:not_found)
  end
end
