require "rails_helper"

RSpec.describe "Bed", type: :request do
  include ActionView::RecordIdentifier

  it "show shows the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get bed_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.identifier)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "show prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    get bed_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(bed_path(record))
  end

  it "show prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get bed_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "edit accepts a permitted edit request" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_bed_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    get edit_bed_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_bed_path(record))
  end

  it "edit prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_bed_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "update persists the submitted changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    identifier_value = "identifier_updated"
    area_m2_value = BigDecimal("2.0")
    expect(record.identifier).not_to eq(identifier_value)
    patch bed_path(record), params: {bed: {identifier: identifier_value, area_m2: area_m2_value}}
    record.reload
    expect(response).to have_http_status(:redirect)
    expect(response.location).to be_present
    expect(record.identifier).to eq(identifier_value)
    expect(record.area_m2).to eq(area_m2_value)
  end

  it "update rejects a missing identifier without persisting changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    area_m2_value = BigDecimal("2.0")
    original_attributes = record.attributes
    patch bed_path(record), params: {bed: {area_m2: area_m2_value, identifier: nil}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "update prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    identifier_value = "identifier_updated"
    area_m2_value = BigDecimal("2.0")
    original_attributes = record.attributes
    patch bed_path(record), params: {bed: {identifier: identifier_value, area_m2: area_m2_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to redirect_to("/login")
  end

  it "update prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    identifier_value = "identifier_updated"
    area_m2_value = BigDecimal("2.0")
    original_attributes = record.attributes
    patch bed_path(record), params: {bed: {identifier: identifier_value, area_m2: area_m2_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:not_found)
  end

  it "destroy removes the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete bed_path(record)
    }.to change { Bed.exists?(record.id) }.from(true).to(false)
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "destroy prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    expect {
      delete bed_path(record)
    }.not_to change { Bed.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end

  it "destroy prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    record = create(:bed, greenhouse: related_greenhouse)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete bed_path(record)
    }.not_to change { Bed.exists?(record.id) }
    expect(response).to have_http_status(:not_found)
  end
end
