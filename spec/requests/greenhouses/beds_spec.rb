require "rails_helper"

RSpec.describe "Greenhouse beds", type: :request do
  it "new prevents a guest from accessing protected records" do
    parent_record = create(:greenhouse)
    get new_greenhouse_bed_path(parent_record)
    expect(response).to redirect_to("/login")
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:greenhouse)
    submitted_values = {identifier: "identifier", area_m2: BigDecimal("1.0")}
    expect {
      post greenhouse_beds_path(parent_record), params: {bed: submitted_values}
    }.not_to change(Bed, :count)
    expect(response).to redirect_to("/login")
  end
end
