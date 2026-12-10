require "rails_helper"

RSpec.describe "Navigation for people on one grower's team", type: :request do
  let(:grower) { create(:grower) }
  let(:owner) { create(:user).tap { |person| create(:membership, grower:, user: person, role: "owner") } }
  let(:staff) { create(:user).tap { |person| create(:membership, grower:, user: person, role: "staff") } }
  let(:admin) { create(:user, admin: true) }

  def sign_in(user) = post("/login", params: {email: user.email, password: "a sufficiently long password"})

  def nav_links = response.parsed_body.css("nav a").map { |link| link.text.squish }

  it "shows the Growers tab to FlorIA admins only" do
    sign_in(owner)
    get crops_path
    expect(nav_links).to include("Farms", "Varieties")
    expect(nav_links).not_to include("Growers")

    post "/logout"
    sign_in(admin)
    get crops_path
    expect(nav_links).to include("Growers")
  end

  it "offers owners Add Farm and Add Variety on the lists, filed under their grower" do
    sign_in(owner)

    get farms_path
    expect(response.parsed_body.at_css("a[href='#{new_grower_farm_path(grower)}']")).to be_present
    post grower_farms_path(grower), params: {farm: {name: "South Field"}}
    farm = Farm.find_by!(name: "South Field")
    expect(farm.grower).to eq(grower)
    expect(response).to redirect_to(farm_path(farm))

    get varieties_path
    expect(response.parsed_body.at_css("a[href='#{new_grower_variety_path(grower)}']")).to be_present
    post grower_varieties_path(grower), params: {variety: {name: "Chantilly", flower_type: "Snapdragon"}}
    expect(response).to redirect_to(variety_path(Variety.find_by!(name: "Chantilly")))
  end

  it "does not offer field staff or admins without a team the Add buttons" do
    sign_in(staff)
    get farms_path
    expect(response.parsed_body.at_css("a[href='#{new_grower_farm_path(grower)}']")).to be_nil
    get varieties_path
    expect(response.parsed_body.at_css("a[href='#{new_grower_variety_path(grower)}']")).to be_nil

    post "/logout"
    sign_in(admin)
    get farms_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("a[href$='/farms/new']")).to be_empty
  end
end
