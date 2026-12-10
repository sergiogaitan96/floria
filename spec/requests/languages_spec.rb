require "rails_helper"

RSpec.describe "Language", type: :request do
  def text = response.parsed_body.text.squish

  it "shows English by default" do
    get "/login"

    expect(response.parsed_body.at_css("html")["lang"]).to eq("en")
    expect(response.parsed_body.css(".language-toggle [aria-pressed=true]").text).to eq("EN")
  end

  it "lets a visitor switch to Spanish for the rest of the visit" do
    get "/login"
    patch language_path, params: {language: "es"}, headers: {"HTTP_REFERER" => "http://www.example.com/login"}

    expect(response).to redirect_to("http://www.example.com/login")
    get "/login"
    expect(response.parsed_body.at_css("html")["lang"]).to eq("es")
    expect(text).to include("Iniciar sesión")
    expect(response.parsed_body.css(".language-toggle [aria-pressed=true]").text).to eq("ES")
  end

  it "uses a signed-in person's saved language" do
    user = create(:user, language: "es")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}

    get crops_path

    expect(text).to include("Cultivos")
    expect(text).to include("Esperado esta semana")
  end

  it "saves the choice on the signed-in person's account" do
    user = create(:user, language: "es")
    post "/login", params: {email: user.email, password: "a sufficiently long password"}

    patch language_path, params: {language: "en"}

    expect(user.reload.language).to eq("en")
    get crops_path
    expect(text).to include("Expected this week")
  end

  it "refuses a language the app does not offer" do
    user = create(:user)
    post "/login", params: {email: user.email, password: "a sufficiently long password"}

    patch language_path, params: {language: "fr"}

    expect(response).to have_http_status(:unprocessable_content)
    expect(user.reload.language).to eq("en")
  end
end
