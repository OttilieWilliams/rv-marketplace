require 'rails_helper'

RSpec.describe "Auth", type: :request do
  describe "POST /auth/register" do
    let(:valid_params) { { name: "Alice", email: "alice@example.com" } }

    it "creates a user and returns a token" do
      post "/auth/register", params: valid_params
      expect(response).to have_http_status(:created)
      expect(json["api_token"]).to be_present
    end

    it "returns 422 when params are invalid" do
      post "/auth/register", params: { name: "" }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "POST /auth/login" do
    let!(:user) { create(:user, email: "bob@example.com") }

    it "returns the token for a known email" do
      post "/auth/login", params: { email: "bob@example.com" }
      expect(response).to have_http_status(:ok)
      expect(json["api_token"]).to eq(user.api_token)
    end

    it "returns 401 for an unknown email" do
      post "/auth/login", params: { email: "unknown@example.com" }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  def json
    JSON.parse(response.body)
  end
end
