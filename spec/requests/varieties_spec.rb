require "rails_helper"

RSpec.describe "Variety", type: :request do
  include ActionView::RecordIdentifier

  it "index lists accessible records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    record = create(:variety, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get varieties_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record, :list))
  end

  it "index prevents a guest from accessing protected records" do
    get varieties_path
    expect(response).to redirect_to("/login")
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(varieties_path)
  end

  it "index prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    record = create(:variety, grower: related_grower)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get varieties_path
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("[id]").pluck("id")).not_to include(dom_id(record, :list))
  end

  it "show shows the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    record = create(:variety, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get variety_path(record)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(record.name)
    expect(response.parsed_body.css("[id]").pluck("id")).to include(dom_id(record))
  end

  it "show prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    record = create(:variety, grower: related_grower)
    get variety_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(variety_path(record))
  end

  it "show prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner)
    record = create(:variety, grower: related_grower)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get variety_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "edit accepts a permitted edit request" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:variety, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_variety_path(record)
    expect(response).to have_http_status(:ok)
  end

  it "edit prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:variety, grower: related_grower)
    get edit_variety_path(record)
    expect(response).to redirect_to("/login")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to redirect_to(edit_variety_path(record))
  end

  it "edit prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    record = create(:variety, grower: related_grower)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    get edit_variety_path(record)
    expect(response).to have_http_status(:not_found)
  end

  it "update persists the submitted changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:variety, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name_updated"
    flower_type_value = "flower_type_updated"
    color_value = "color_updated"
    notes_value = "notes_updated"
    expect(record.name).not_to eq(name_value)
    patch variety_path(record), params: {variety: {name: name_value, flower_type: flower_type_value, color: color_value, notes: notes_value}}
    record.reload
    expect(response).to have_http_status(:redirect)
    expect(response.location).to be_present
    expect(record.name).to eq(name_value)
    expect(record.flower_type).to eq(flower_type_value)
    expect(record.color).to eq(color_value)
    expect(record.notes).to eq(notes_value)
  end

  it "update rejects a missing name without persisting changes" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:variety, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    flower_type_value = "flower_type_updated"
    color_value = "color_updated"
    notes_value = "notes_updated"
    original_attributes = record.attributes
    patch variety_path(record), params: {variety: {flower_type: flower_type_value, color: color_value, notes: notes_value, name: nil}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "update prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:variety, grower: related_grower)
    name_value = "name_updated"
    flower_type_value = "flower_type_updated"
    color_value = "color_updated"
    notes_value = "notes_updated"
    original_attributes = record.attributes
    patch variety_path(record), params: {variety: {name: name_value, flower_type: flower_type_value, color: color_value, notes: notes_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to redirect_to("/login")
  end

  it "update prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    record = create(:variety, grower: related_grower)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name_updated"
    flower_type_value = "flower_type_updated"
    color_value = "color_updated"
    notes_value = "notes_updated"
    original_attributes = record.attributes
    patch variety_path(record), params: {variety: {name: name_value, flower_type: flower_type_value, color: color_value, notes: notes_value}}
    expect(record.reload.attributes).to eq(original_attributes)
    expect(response).to have_http_status(:not_found)
  end

  it "destroy removes the requested record" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:variety, grower: related_grower)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete variety_path(record)
    }.to change { Variety.exists?(record.id) }.from(true).to(false)
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "destroy prevents a guest from accessing protected records" do
    user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    record = create(:variety, grower: related_grower)
    expect {
      delete variety_path(record)
    }.not_to change { Variety.exists?(record.id) }
    expect(response).to redirect_to("/login")
  end

  it "destroy prevents another account from accessing protected records" do
    owner = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: owner, role: "owner")
    record = create(:variety, grower: related_grower)
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    expect {
      delete variety_path(record)
    }.not_to change { Variety.exists?(record.id) }
    expect(response).to have_http_status(:not_found)
  end
end
