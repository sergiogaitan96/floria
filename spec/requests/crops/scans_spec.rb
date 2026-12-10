require "rails_helper"

RSpec.describe "Crop scans", type: :request do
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
    get new_crop_scan_path(parent_record)
    expect(response).to have_http_status(:ok)
  end

  it "new prevents a guest from accessing protected records" do
    parent_record = create(:crop)
    get new_crop_scan_path(parent_record)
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
    get new_crop_scan_path(parent_record)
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
    submitted_values = {captured_at: Time.utc(2000, 1, 1), source: "phone", notes: "notes"}
    other_parent = create(:crop)
    other_user = create(:user)
    existing_ids = Scan.pluck(:id)
    expect {
      post crop_scans_path(parent_record), params: {scan: submitted_values.merge(crop_id: other_parent.id, captured_by_id: other_user.id)}
    }.to change(Scan, :count).by(1)
    record = Scan.where.not(id: existing_ids).sole
    expect(response).to redirect_to(scan_path(record))
    expect(record).to have_attributes(**submitted_values)
    expect(record.crop_id).to eq(parent_record.id)
    expect(record.captured_by_id).to eq(user.id)
  end

  it "create rejects a missing captured_at without persisting changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    parent_record = create(:crop, bed: related_bed)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {captured_at: nil, source: "phone", notes: "notes"}
    expect {
      post crop_scans_path(parent_record), params: {scan: submitted_values}
    }.not_to change(Scan, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:crop)
    submitted_values = {captured_at: Time.utc(2000, 1, 1), source: "phone", notes: "notes"}
    expect {
      post crop_scans_path(parent_record), params: {scan: submitted_values}
    }.not_to change(Scan, :count)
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
    submitted_values = {captured_at: Time.utc(2000, 1, 1), source: "phone", notes: "notes"}
    expect {
      post crop_scans_path(parent_record), params: {scan: submitted_values}
    }.not_to change(Scan, :count)
    expect(response).to have_http_status(:not_found)
  end
end
