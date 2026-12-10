require "rails_helper"

RSpec.describe "Harvest", type: :request do
  include ActionView::RecordIdentifier

  it "show shows the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get harvest_path(record)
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
    record = create(:harvest, crop: related_crop)
    get harvest_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(harvest_path(record))
  end

  it "show prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get harvest_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "edit accepts a permitted edit request" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop, recorded_by: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_harvest_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop, recorded_by: user)
    get edit_harvest_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_harvest_path(record))
  end

  it "edit prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop, recorded_by: owner)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_harvest_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "update persists the submitted changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop, recorded_by: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    harvest_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    grade_value = "premium"
    stems_value = 2
    notes_value = "notes_updated"
    expect(record.harvest_date).not_to eq(harvest_date_value)
    patch harvest_path(record), params: {harvest: {harvest_date: harvest_date_value, grade: grade_value, stems: stems_value, notes: notes_value}}
    record.reload
    expect(response).to redirect_to(crop_path(record.crop_id))
    expect(record.harvest_date).to eq(harvest_date_value)
    expect(record.grade).to eq(grade_value)
    expect(record.stems).to eq(stems_value)
    expect(record.notes).to eq(notes_value)
  end

  it "update rejects a missing harvest_date without persisting changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop, recorded_by: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    grade_value = "premium"
    stems_value = 2
    notes_value = "notes_updated"
    original_attributes = record.attributes
    patch harvest_path(record), params: {harvest: {grade: grade_value, stems: stems_value, notes: notes_value, harvest_date: nil}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "update prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop, recorded_by: user)
    harvest_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    grade_value = "premium"
    stems_value = 2
    notes_value = "notes_updated"
    original_attributes = record.attributes
    patch harvest_path(record), params: {harvest: {harvest_date: harvest_date_value, grade: grade_value, stems: stems_value, notes: notes_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to redirect_to("/login")
  end

  it "update prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop, recorded_by: owner)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    harvest_date_value = Date.new(2000, 1, 2, Date::GREGORIAN)
    grade_value = "premium"
    stems_value = 2
    notes_value = "notes_updated"
    original_attributes = record.attributes
    patch harvest_path(record), params: {harvest: {harvest_date: harvest_date_value, grade: grade_value, stems: stems_value, notes: notes_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:not_found)
  end

  it "destroy removes the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop, recorded_by: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expected_destination = crop_path(record.crop_id)
    expect {
      delete harvest_path(record)
    }.to change { Harvest.exists?(record.id) }.from(true).to(false)
    expect(response).to redirect_to(expected_destination)
  end

  it "destroy prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop, recorded_by: user)
    expect {
      delete harvest_path(record)
    }.not_to change { Harvest.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end

  it "destroy prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    record = create(:harvest, crop: related_crop, recorded_by: owner)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete harvest_path(record)
    }.not_to change { Harvest.exists?(record.id) }
    expect(response).to have_http_status(:not_found)
  end
end
