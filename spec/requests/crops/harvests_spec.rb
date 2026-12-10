require "rails_helper"

RSpec.describe "Crop harvests", type: :request do
  it "new accepts a permitted new-record request" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    parent_record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get new_crop_harvest_path(parent_record)
    expect(response).to have_http_status(:ok)
  end

  it "new prevents a guest from accessing protected records" do
    parent_record = create(:crop)
    get new_crop_harvest_path(parent_record)
    expect(response).to redirect_to("/login")
  end

  it "new prevents another account from accessing protected records" do
    user = create(:user)
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    parent_record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get new_crop_harvest_path(parent_record)
    expect(response).to have_http_status(:not_found)
  end

  it "create persists the submitted values" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    parent_record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {harvest_date: Date.new(2000, 1, 1, Date::GREGORIAN), grade: "standard", stems: 1, notes: "notes"}
    other_parent = create(:crop)
    other_user = create(:user)
    existing_ids = Harvest.pluck(:id)
    expect {
      post crop_harvests_path(parent_record), params: {harvest: submitted_values.merge(crop_id: other_parent.id, recorded_by_id: other_user.id)}
    }.to change(Harvest, :count).by(1)
    record = Harvest.where.not(id: existing_ids).sole
    expect(response).to redirect_to(crop_path(parent_record))
    expect(record).to have_attributes(**submitted_values)
    expect(record.crop_id).to eq(parent_record.id)
    expect(record.recorded_by_id).to eq(user.id)
  end

  it "create rejects a missing harvest_date without persisting changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    parent_record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {harvest_date: nil, grade: "standard", stems: 1, notes: "notes"}
    expect {
      post crop_harvests_path(parent_record), params: {harvest: submitted_values}
    }.not_to change(Harvest, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:crop)
    submitted_values = {harvest_date: Date.new(2000, 1, 1, Date::GREGORIAN), grade: "standard", stems: 1, notes: "notes"}
    expect {
      post crop_harvests_path(parent_record), params: {harvest: submitted_values}
    }.not_to change(Harvest, :count)
    expect(response).to redirect_to("/login")
  end

  it "create prevents another account from accessing protected records" do
    user = create(:user)
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    parent_record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {harvest_date: Date.new(2000, 1, 1, Date::GREGORIAN), grade: "standard", stems: 1, notes: "notes"}
    expect {
      post crop_harvests_path(parent_record), params: {harvest: submitted_values}
    }.not_to change(Harvest, :count)
    expect(response).to have_http_status(:not_found)
  end
end
