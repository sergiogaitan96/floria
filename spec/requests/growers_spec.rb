require "rails_helper"

RSpec.describe "Grower", type: :request do
  include ActionView::RecordIdentifier

  it "index lists accessible records" do
    user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get growers_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record, :list))
  end

  it "index prevents a guest from accessing protected records" do
    get growers_path
    expect(response).to redirect_to("/login")
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(growers_path)
  end

  it "index prevents another account from accessing protected records" do
    owner = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: owner)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get growers_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("[id]").pluck("id")).not_to include(dom_id(record, :list))
  end

  it "index lists accessible records for an account that user.admins_only allows" do
    user = create(:user)
    user.update!(admin: true)
    owner = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: owner)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get growers_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record, :list))
  end

  it "show shows the requested record" do
    user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get grower_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "show prevents a guest from accessing protected records" do
    user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: user)
    get grower_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(grower_path(record))
  end

  it "show prevents another account from accessing protected records" do
    owner = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: owner)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get grower_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "show shows the requested record for an account that user.admins_only allows" do
    user = create(:user)
    user.update!(admin: true)
    owner = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: owner)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get grower_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "new accepts a permitted new-record request" do
    user = create(:user)
    user.update!(admin: true)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get new_grower_path
    expect(response).to have_http_status(:ok)
  end

  it "new prevents a guest from accessing protected records" do
    get new_grower_path
    expect(response).to redirect_to("/login")
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(new_grower_path)
  end

  it "create persists the submitted values" do
    user = create(:user)
    user.update!(admin: true)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name"
    existing_ids = Grower.pluck(:id)
    expect {
      post growers_path, params: {grower: {name: name_value}}
    }.to change(Grower, :count).by(1)
    record = Grower.where.not(id: existing_ids).sole
    expect(response).to have_http_status(:redirect)
    expect(response.location).to be_present
    expect(record.name).to eq(name_value)
  end

  it "create rejects a missing name without persisting changes" do
    user = create(:user)
    user.update!(admin: true)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      post growers_path, params: {grower: {name: nil}}
    }.not_to change(Grower, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "create prevents a guest from accessing protected records" do
    name_value = "name"
    expect {
      post growers_path, params: {grower: {name: name_value}}
    }.not_to change(Grower, :count)
    expect(response).to redirect_to("/login")
  end

  it "edit accepts a permitted edit request" do
    user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: user, role: "owner")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_grower_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: user, role: "owner")
    get edit_grower_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_grower_path(record))
  end

  it "edit prevents another account from accessing protected records" do
    owner = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: owner, role: "owner")
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_grower_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "edit accepts a permitted edit request for an account that user.admins_only allows" do
    user = create(:user)
    user.update!(admin: true)
    owner = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: owner, role: "owner")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_grower_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "update persists the submitted changes" do
    user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: user, role: "owner")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name_updated"
    expect(record.name).not_to eq(name_value)
    patch grower_path(record), params: {grower: {name: name_value}}
    record.reload
    expect(response).to have_http_status(:redirect)
    expect(response.location).to be_present
    expect(record.name).to eq(name_value)
  end

  it "update rejects a missing name without persisting changes" do
    user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: user, role: "owner")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    original_attributes = record.attributes
    patch grower_path(record), params: {grower: {name: nil}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "update prevents a guest from accessing protected records" do
    user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: user, role: "owner")
    name_value = "name_updated"
    original_attributes = record.attributes
    patch grower_path(record), params: {grower: {name: name_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to redirect_to("/login")
  end

  it "update prevents another account from accessing protected records" do
    owner = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: owner, role: "owner")
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name_updated"
    original_attributes = record.attributes
    patch grower_path(record), params: {grower: {name: name_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:not_found)
  end

  it "update persists the submitted changes for an account that user.admins_only allows" do
    user = create(:user)
    user.update!(admin: true)
    owner = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: owner, role: "owner")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name_updated"
    expect(record.name).not_to eq(name_value)
    patch grower_path(record), params: {grower: {name: name_value}}
    record.reload
    expect(response).to have_http_status(:redirect)
    expect(response.location).to be_present
    expect(record.name).to eq(name_value)
  end

  it "destroy removes the requested record" do
    user = create(:user)
    user.update!(admin: true)
    record = create(:grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete grower_path(record)
    }.to change { Grower.exists?(record.id) }.from(true).to(false)
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "destroy prevents a guest from accessing protected records" do
    record = create(:grower)
    expect {
      delete grower_path(record)
    }.not_to change { Grower.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end
end
