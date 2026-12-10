require "rails_helper"

RSpec.describe "Farm greenhouses", type: :request do
  it "new prevents a guest from accessing protected records" do
    parent_record = create(:farm)
    get new_farm_greenhouse_path(parent_record)
    expect(response).to redirect_to("/login")
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:farm)
    submitted_values = {identifier: "identifier"}
    expect {
      post farm_greenhouses_path(parent_record), params: {greenhouse: submitted_values}
    }.not_to change(Greenhouse, :count)
    expect(response).to redirect_to("/login")
  end
end
