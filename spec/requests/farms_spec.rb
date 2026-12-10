require "rails_helper"

RSpec.describe "Farm", type: :request do
  include ActionView::RecordIdentifier

  it "index lists accessible records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    record = create(:farm, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get farms_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record, :list))
  end

  it "index prevents a guest from accessing protected records" do
    get farms_path
    expect(response).to redirect_to("/login")
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(farms_path)
  end

  it "index prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    record = create(:farm, grower: related_grower)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get farms_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("[id]").pluck("id")).not_to include(dom_id(record, :list))
  end

  it "show shows the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    record = create(:farm, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get farm_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "show prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    record = create(:farm, grower: related_grower)
    get farm_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(farm_path(record))
  end

  it "show prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    record = create(:farm, grower: related_grower)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get farm_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "edit accepts a permitted edit request" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:farm, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_farm_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:farm, grower: related_grower)
    get edit_farm_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_farm_path(record))
  end

  it "edit prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    record = create(:farm, grower: related_grower)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_farm_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "update persists the submitted changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:farm, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name_updated"
    location_value = "location_updated"
    lat_value = BigDecimal("2.0")
    lon_value = BigDecimal("2.0")
    expect(record.name).not_to eq(name_value)
    patch farm_path(record), params: {farm: {name: name_value, location: location_value, lat: lat_value, lon: lon_value}}
    record.reload
    expect(response).to have_http_status(:redirect)
    expect(response.location).to be_present
    expect(record.name).to eq(name_value)
    expect(record.location).to eq(location_value)
    expect(record.lat).to eq(lat_value)
    expect(record.lon).to eq(lon_value)
  end

  it "update rejects a missing name without persisting changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:farm, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    location_value = "location_updated"
    lat_value = BigDecimal("2.0")
    lon_value = BigDecimal("2.0")
    original_attributes = record.attributes
    patch farm_path(record), params: {farm: {location: location_value, lat: lat_value, lon: lon_value, name: nil}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "update prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:farm, grower: related_grower)
    name_value = "name_updated"
    location_value = "location_updated"
    lat_value = BigDecimal("2.0")
    lon_value = BigDecimal("2.0")
    original_attributes = record.attributes
    patch farm_path(record), params: {farm: {name: name_value, location: location_value, lat: lat_value, lon: lon_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to redirect_to("/login")
  end

  it "update prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    record = create(:farm, grower: related_grower)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name_updated"
    location_value = "location_updated"
    lat_value = BigDecimal("2.0")
    lon_value = BigDecimal("2.0")
    original_attributes = record.attributes
    patch farm_path(record), params: {farm: {name: name_value, location: location_value, lat: lat_value, lon: lon_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:not_found)
  end

  it "destroy removes the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:farm, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete farm_path(record)
    }.to change { Farm.exists?(record.id) }.from(true).to(false)
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "destroy prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:farm, grower: related_grower)
    expect {
      delete farm_path(record)
    }.not_to change { Farm.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end

  it "destroy prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    record = create(:farm, grower: related_grower)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete farm_path(record)
    }.not_to change { Farm.exists?(record.id) }
    expect(response).to have_http_status(:not_found)
  end
end
