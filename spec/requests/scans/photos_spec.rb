require "rails_helper"

RSpec.describe "Scan photos", type: :request do
  it "new accepts a permitted new-record request" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    parent_record = create(:scan, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get new_scan_photo_path(parent_record)
    expect(response).to have_http_status(:ok)
  end

  it "new prevents a guest from accessing protected records" do
    parent_record = create(:scan)
    get new_scan_photo_path(parent_record)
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
    related_crop = create(:crop, bed: related_bed)
    parent_record = create(:scan, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get new_scan_photo_path(parent_record)
    expect(response).to have_http_status(:not_found)
  end

  it "create persists the submitted values" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    parent_record = create(:scan, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {image: Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/firstdraft-image.png"), "image/png"), caption: "caption"}
    other_parent = create(:scan)
    existing_ids = ScanPhoto.pluck(:id)
    expect {
      post scan_photos_path(parent_record), params: {scan_photo: submitted_values.merge(scan_id: other_parent.id)}
    }.to change(ScanPhoto, :count).by(1)
    record = ScanPhoto.where.not(id: existing_ids).sole
    expect(response).to redirect_to(scan_path(parent_record))
    expect(record).to have_attributes(**submitted_values.except(:image))
    expect(record.image).to be_attached
    expect(record.scan_id).to eq(parent_record.id)
  end

  it "create rejects a missing image without persisting changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    related_greenhouse = create(:greenhouse, farm: related_farm)
    related_bed = create(:bed, greenhouse: related_greenhouse)
    related_crop = create(:crop, bed: related_bed)
    parent_record = create(:scan, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {image: nil, caption: "caption"}
    expect {
      post scan_photos_path(parent_record), params: {scan_photo: submitted_values}
    }.not_to change(ScanPhoto, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:scan)
    submitted_values = {image: Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/firstdraft-image.png"), "image/png"), caption: "caption"}
    expect {
      post scan_photos_path(parent_record), params: {scan_photo: submitted_values}
    }.not_to change(ScanPhoto, :count)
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
    related_crop = create(:crop, bed: related_bed)
    parent_record = create(:scan, crop: related_crop)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {image: Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/firstdraft-image.png"), "image/png"), caption: "caption"}
    expect {
      post scan_photos_path(parent_record), params: {scan_photo: submitted_values}
    }.not_to change(ScanPhoto, :count)
    expect(response).to have_http_status(:not_found)
  end
end
