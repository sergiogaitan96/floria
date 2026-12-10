require "rails_helper"

RSpec.describe "Scan photos forms", type: :system do
  it "creates a record" do
    account = create(:user)

    related_grower = create(:grower)

    create(:membership, grower: related_grower, user: account)

    related_farm = create(:farm, grower: related_grower)

    related_greenhouse = create(:greenhouse, farm: related_farm)

    related_bed = create(:bed, greenhouse: related_greenhouse)

    related_crop = create(:crop, bed: related_bed)

    parent_record = create(:scan, crop: related_crop)

    existing_ids = ScanPhoto.pluck(:id)

    submitted_values = {caption: "caption"}

    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo

    visit new_scan_photo_path(parent_record)

    within "main form" do
      attach_file "scan_photo[image]", Rails.root.join("spec/fixtures/files/firstdraft-image.png")
      fill_in "scan_photo[caption]", with: submitted_values.fetch(:caption)
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("scans.photos.create.success"))

    record = ScanPhoto.where.not(id: existing_ids).sole

    expect(record).to have_attributes(**submitted_values)

    expect(record.image).to be_attached

    expect(record.scan_id).to eq(parent_record.id)
  end
end
