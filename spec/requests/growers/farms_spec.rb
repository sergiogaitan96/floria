require "rails_helper"

RSpec.describe "Grower farms", type: :request do
  it "new prevents a guest from accessing protected records" do
    parent_record = create(:grower)
    get new_grower_farm_path(parent_record)
    expect(response).to redirect_to("/login")
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:grower)
    submitted_values = {name: "name", location: "location", lat: BigDecimal("1.0"), lon: BigDecimal("1.0")}
    expect {
      post grower_farms_path(parent_record), params: {farm: submitted_values}
    }.not_to change(Farm, :count)
    expect(response).to redirect_to("/login")
  end
end
