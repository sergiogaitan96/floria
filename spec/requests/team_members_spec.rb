require "rails_helper"

RSpec.describe "Team members on the Account page", type: :request do
  include ActionView::RecordIdentifier

  let(:grower) { create(:grower, name: "Willow Creek Flowers") }
  let(:maya) { create(:user, name: "Maya Ortiz").tap { |owner| create(:membership, grower:, user: owner, role: "owner") } }
  let(:leo) { create(:user, name: "Leo Park").tap { |staff| create(:membership, grower:, user: staff, role: "staff") } }

  def sign_in(user) = post("/login", params: {email: user.email, password: "a sufficiently long password"})

  def text = response.parsed_body.text.squish

  it "shows the person's grower and team" do
    leo
    sign_in(maya)

    get account_path

    expect(text).to include("Team · Willow Creek Flowers")
    expect(text).to include("Maya Ortiz", "Leo Park")
  end

  it "lets an owner add new field staff with a temporary password they can sign in with" do
    sign_in(maya)

    get new_account_team_member_path
    expect(response).to have_http_status(:ok)

    expect {
      post account_team_members_path, params: {staff_invitation: {name: "Ana Ruiz", email: " Ana@Example.com ",
                                                                  temporary_password: "temporary pass 1", language: "es"}}
    }.to change(User, :count).by(1)

    expect(response).to redirect_to(account_path)
    ana = User.find_by!(email: "ana@example.com")
    expect(ana).to have_attributes(name: "Ana Ruiz", language: "es", grower:)
    expect(ana.membership).to be_staff

    post "/logout"
    post "/login", params: {email: "ana@example.com", password: "temporary pass 1"}
    expect(response).to redirect_to("/")
  end

  it "adds someone who already has an account and no team, keeping their password" do
    existing = create(:user, email: "sol@example.com")
    sign_in(maya)

    expect {
      post account_team_members_path, params: {staff_invitation: {email: "sol@example.com"}}
    }.not_to change(User, :count)

    expect(existing.reload.grower).to eq(grower)
  end

  it "refuses someone who is already on a grower's team" do
    create(:membership, user: create(:user, email: "taken@example.com"))
    sign_in(maya)

    post account_team_members_path, params: {staff_invitation: {name: "Taken", email: "taken@example.com", temporary_password: "temporary pass 1"}}

    expect(response).to have_http_status(:unprocessable_content)
    expect(text).to include("belongs to someone who is already on a grower's team")
  end

  it "requires a name and a long enough temporary password for a new person" do
    sign_in(maya)

    post account_team_members_path, params: {staff_invitation: {email: "new@example.com", temporary_password: "short"}}

    expect(response).to have_http_status(:unprocessable_content)
    expect(User.exists?(email: "new@example.com")).to be(false)
  end

  it "does not let field staff add people" do
    sign_in(leo)

    get account_path
    expect(text).not_to include("Add field staff")
    get new_account_team_member_path
    expect(response).to have_http_status(:forbidden)
    post account_team_members_path, params: {staff_invitation: {name: "X", email: "x@example.com", temporary_password: "temporary pass 1"}}
    expect(response).to have_http_status(:forbidden)
    expect(User.exists?(email: "x@example.com")).to be(false)
  end

  it "lets an owner remove field staff, keeping what they recorded" do
    harvest = create(:harvest, recorded_by: leo)
    sign_in(maya)

    delete account_team_member_path(leo.membership)

    expect(response).to redirect_to(account_path)
    expect(leo.reload.membership).to be_nil
    expect(harvest.reload.recorded_by).to eq(leo)
  end

  it "does not let an owner remove another owner or themselves, or staff of another grower" do
    other_owner = create(:user).tap { |owner| create(:membership, grower:, user: owner, role: "owner") }
    outsider = create(:membership, role: "staff")
    sign_in(maya)

    get account_path
    expect(response.parsed_body.at_css("##{dom_id(other_owner.membership, :team)} form")).to be_nil

    [other_owner.membership, maya.membership, outsider].each do |membership|
      delete account_team_member_path(membership)
      expect(response).to have_http_status(:not_found)
      expect(Membership.exists?(membership.id)).to be(true)
    end
  end

  it "does not let field staff remove anyone" do
    other_staff = create(:user).tap { |staff| create(:membership, grower:, user: staff, role: "staff") }
    sign_in(leo)

    delete account_team_member_path(other_staff.membership)

    expect(response).to have_http_status(:not_found)
  end

  it "sends a guest to sign in" do
    get new_account_team_member_path

    expect(response).to redirect_to("/login")
  end
end
