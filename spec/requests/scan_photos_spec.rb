require "rails_helper"

RSpec.describe "ScanPhoto", type: :request do
  include ActionView::RecordIdentifier

  it "show shows the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    related_scan = create(:scan, crop: related_crop)
    record = create(:scan_photo, scan: related_scan)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get scan_photo_path(record)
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
    related_scan = create(:scan, crop: related_crop)
    record = create(:scan_photo, scan: related_scan)
    get scan_photo_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(scan_photo_path(record))
  end

  it "show prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    related_scan = create(:scan, crop: related_crop)
    record = create(:scan_photo, scan: related_scan)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get scan_photo_path(record)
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
    related_scan = create(:scan, crop: related_crop, captured_by: user)
    record = create(:scan_photo, scan: related_scan)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expected_destination = scan_path(record.scan_id)
    expect {
      delete scan_photo_path(record)
    }.to change { ScanPhoto.exists?(record.id) }.from(true).to(false)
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
    related_scan = create(:scan, crop: related_crop, captured_by: user)
    record = create(:scan_photo, scan: related_scan)
    expect {
      delete scan_photo_path(record)
    }.not_to change { ScanPhoto.exists?(record.id) }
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
    related_scan = create(:scan, crop: related_crop, captured_by: owner)
    record = create(:scan_photo, scan: related_scan)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete scan_photo_path(record)
    }.not_to change { ScanPhoto.exists?(record.id) }
    expect(response).to have_http_status(:not_found)
  end
end
