require "rails_helper"

RSpec.describe "Grower varieties", type: :request do
  it "new prevents a guest from accessing protected records" do
    parent_record = create(:grower)
    get new_grower_variety_path(parent_record)
    expect(response).to redirect_to("/login")
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:grower)
    submitted_values = {name: "name", flower_type: "flower_type", color: "color", notes: "notes"}
    expect {
      post grower_varieties_path(parent_record), params: {variety: submitted_values}
    }.not_to change(Variety, :count)
    expect(response).to redirect_to("/login")
  end
end
