require "rails_helper"

RSpec.describe "Crop harvests forms", type: :system do
  it "creates a record" do
    account = create(:user)

    related_grower = create(:grower)

    create(:membership, grower: related_grower, user: account)

    related_farm = create(:farm, grower: related_grower)

    related_greenhouse = create(:greenhouse, farm: related_farm)

    related_bed = create(:bed, greenhouse: related_greenhouse)

    parent_record = create(:crop, bed: related_bed)

    existing_ids = Harvest.pluck(:id)

    submitted_values = {harvest_date: Date.new(2000, 1, 1, Date::GREGORIAN), grade: "standard", stems: 1, notes: "notes"}

    visit "/login"
    fill_in "email", with: account.email
    fill_in "password", with: "a sufficiently long password"
    find("form[action='/login']").find("[type=submit]").click
    expect(page).not_to have_current_path("/login", ignore_query: true)
    wait_for_turbo

    visit new_crop_harvest_path(parent_record)

    within "main form" do
      fill_in "harvest[harvest_date]", with: submitted_values.fetch(:harvest_date)
      find(:select, "harvest[grade]").find("option[value='#{submitted_values.fetch(:grade)}']").select_option
      fill_in "harvest[stems]", with: submitted_values.fetch(:stems)
      fill_in "harvest[notes]", with: submitted_values.fetch(:notes)
      find("[type=submit]").click
    end
    wait_for_turbo

    expect(page).to have_content(I18n.t("crops.harvests.create.success"))

    record = Harvest.where.not(id: existing_ids).sole

    expect(record).to have_attributes(**submitted_values)

    expect(record.recorded_by_id).to eq(account.id)

    expect(record.crop_id).to eq(parent_record.id)
  end
end
