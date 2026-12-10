require "rails_helper"

RSpec.describe "Crop", type: :request do
  include ActionView::RecordIdentifier

  it "index lists accessible records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    descriptor_record = create(:variety, grower: related_grower)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed, variety: descriptor_record)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get crops_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.variety.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record, :list))
  end

  it "index prevents a guest from accessing protected records" do
    get crops_path
    expect(response).to redirect_to("/login")
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(crops_path)
  end

  it "index prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get crops_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("[id]").pluck("id")).not_to include(dom_id(record, :list))
  end

  it "show shows the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    descriptor_record = create(:variety, grower: related_grower)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed, variety: descriptor_record)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get crop_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.variety.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "show prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    get crop_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(crop_path(record))
  end

  it "show prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get crop_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "edit accepts a permitted edit request" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_crop_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    get edit_crop_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_crop_path(record))
  end

  it "edit prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_crop_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "edit_variety_options lists the varieties whose name contains the search, ignoring case" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    matching = create(:variety, grower: related_grower, name: "name_updated")
    create(:variety, grower: related_grower, name: "name")
    get edit_crop_variety_options_path(record), params: {q: matching.name.upcase}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq([{"label" => matching.name, "value" => matching.id}])
  end

  it "edit_variety_options lists at most 20 varieties" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    21.times do |n|
      create(:variety, grower: related_grower, name: "Variety #{n}")
    end
    get edit_crop_variety_options_path(record), params: {q: ""}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.length).to eq(20)
  end

  it "edit_variety_options matches % and _ in the search literally" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    create(:variety, grower: related_grower, name: "name_updated")
    get edit_crop_variety_options_path(record), params: {q: "%_"}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq([])
  end

  it "edit_variety_options ignores a NUL byte in the search" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    matching = create(:variety, grower: related_grower, name: "name_updated")
    get edit_crop_variety_options_path(record), params: {q: "#{matching.name}\u0000"}
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.pluck("value")).to include(matching.id)
  end

  it "edit_variety_options never lists another account's varieties" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    accessible = create(:variety, grower: related_grower)
    other_user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: other_user)
    inaccessible = create(:variety, grower: related_grower)
    get edit_crop_variety_options_path(record), params: {q: ""}
    expect(response).to have_http_status(:ok)
    values = response.parsed_body.pluck("value")
    expect(values).to include(accessible.id)
    expect(values).not_to include(inaccessible.id)
  end

  it "edit_variety_options refuses a signed-out request" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    get edit_crop_variety_options_path(record), params: {q: ""}
    expect(response).to have_http_status(:not_found)
  end

  it "edit_variety_options refuses another account's record" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_crop_variety_options_path(record), params: {q: ""}
    expect(response).to have_http_status(:not_found)
  end

  it "update persists the submitted changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    variety_record = create(:variety, grower: related_grower)
    planting_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    ending_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    planted_area_m2_value = BigDecimal("2.0")
    notes_value = "notes_updated"
    expect(record.variety_id).not_to eq(variety_record.id)
    patch crop_path(record), params: {crop: {variety_id: variety_record.id, planting_date: planting_date_value, ending_date: ending_date_value, planted_area_m2: planted_area_m2_value, notes: notes_value}}
    record.reload
    expect(response).to have_http_status(:redirect)
    expect(response.location).to be_present
    expect(record.variety_id).to eq(variety_record.id)
    expect(record.planting_date).to eq(planting_date_value)
    expect(record.ending_date).to eq(ending_date_value)
    expect(record.planted_area_m2).to eq(planted_area_m2_value)
    expect(record.notes).to eq(notes_value)
  end

  it "update rejects a missing variety without persisting changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    planting_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    ending_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    planted_area_m2_value = BigDecimal("2.0")
    notes_value = "notes_updated"
    original_attributes = record.attributes
    patch crop_path(record), params: {crop: {planting_date: planting_date_value, ending_date: ending_date_value, planted_area_m2: planted_area_m2_value, notes: notes_value, variety_id: nil}}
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
    record = create(:crop, bed: related_bed)
    variety_record = create(:variety)
    planting_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    ending_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    planted_area_m2_value = BigDecimal("2.0")
    notes_value = "notes_updated"
    original_attributes = record.attributes
    patch crop_path(record), params: {crop: {variety_id: variety_record.id, planting_date: planting_date_value, ending_date: ending_date_value, planted_area_m2: planted_area_m2_value, notes: notes_value}}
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
    record = create(:crop, bed: related_bed)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    variety_record = create(:variety)
    planting_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    ending_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    planted_area_m2_value = BigDecimal("2.0")
    notes_value = "notes_updated"
    original_attributes = record.attributes
    patch crop_path(record), params: {crop: {variety_id: variety_record.id, planting_date: planting_date_value, ending_date: ending_date_value, planted_area_m2: planted_area_m2_value, notes: notes_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:not_found)
  end

  it "update rejects an inaccessible variety" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    other_user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: other_user)
    inaccessible_variety = create(:variety, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    planting_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    ending_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    planted_area_m2_value = BigDecimal("2.0")
    notes_value = "notes_updated"
    original_attributes = record.attributes
    patch crop_path(record), params: {crop: {planting_date: planting_date_value, ending_date: ending_date_value, planted_area_m2: planted_area_m2_value, notes: notes_value, variety_id: inaccessible_variety.id}}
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
    record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete crop_path(record)
    }.to change { Crop.exists?(record.id) }.from(true).to(false)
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
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    expect {
      delete crop_path(record)
    }.not_to change { Crop.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end

  it "destroy prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    record = create(:crop, bed: related_bed)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete crop_path(record)
    }.not_to change { Crop.exists?(record.id) }
    expect(response).to have_http_status(:not_found)
  end
end
