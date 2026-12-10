require "rails_helper"

RSpec.describe "Grower team", type: :request do
  it "new accepts a permitted new-record request" do
    user = create(:user)
    user.update!(admin: true)
    parent_record = create(:grower)
    create(:membership, grower: parent_record, user: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get new_grower_membership_path(parent_record)
    expect(response).to have_http_status(:ok)
  end

  it "new prevents a guest from accessing protected records" do
    parent_record = create(:grower)
    get new_grower_membership_path(parent_record)
    expect(response).to redirect_to("/login")
  end

  it "create rejects a missing user without persisting changes" do
    user = create(:user)
    user.update!(admin: true)
    parent_record = create(:grower)
    create(:membership, grower: parent_record, user: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    submitted_values = {user_email: nil, role: "staff"}
    expect {
      post grower_memberships_path(parent_record), params: {membership: submitted_values}
    }.not_to change(Membership, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "create prevents a guest from accessing protected records" do
    parent_record = create(:grower)
    user_record = create(:user)
    submitted_values = {user_email: user_record.email, role: "staff"}
    expect {
      post grower_memberships_path(parent_record), params: {membership: submitted_values}
    }.not_to change(Membership, :count)
    expect(response).to redirect_to("/login")
  end
end
