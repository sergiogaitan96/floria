require "rails_helper"

RSpec.describe "Account profile", type: :request do
  it "requires authentication to read the account" do
    get account_path

    expect(response).to have_http_status(:redirect)
  end

  it "shows the signed-in account" do
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)

    get account_path

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.text).to include(user.email)
  end

  it "updates the signed-in account" do
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    name_value = "name_updated"
    language_value = "es"
    expect(user.name).not_to eq(name_value)
    patch account_path, params: {user: {name: name_value, language: language_value}}
    user.reload
    expect(user.name).to eq(name_value)
    expect(user.language).to eq(language_value)
    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "requires authentication to update the account" do
    user = create(:user)
    original_attributes = user.attributes
    name_value = "name_updated"
    language_value = "es"
    patch account_path, params: {user: {name: name_value, language: language_value}}
    expect(response).to have_http_status(:redirect)
    expect(user.reload.attributes).to eq(original_attributes)
  end

  it "rejects a missing name without changing the account" do
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}
    expect(response).to have_http_status(:redirect)
    language_value = "es"
    original_attributes = user.reload.attributes
    patch account_path, params: {user: {language: language_value, name: nil}}
    expect(response).to have_http_status(:unprocessable_content)
    expect(user.reload.attributes).to eq(original_attributes)
  end
end
