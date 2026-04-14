require 'rails_helper'

RSpec.describe "RVListings", type: :request do
  let(:owner) { create(:user) }
  let(:other_user) { create(:user) }
  let!(:listing) { create(:rv_listing, owner: owner) }

  def auth_headers(user)
    { "Authorization" => "Bearer #{user.api_token}" }
  end

  def json
    JSON.parse(response.body)
  end

  describe "GET /listings" do
    it "returns all listings without auth" do
      get "/listings"
      expect(response).to have_http_status(:ok)
      expect(json["data"].length).to eq(1)
    end
  end

  describe "GET /listings/:id" do
    it "returns the listing without auth" do
      get "/listings/#{listing.id}"
      expect(response).to have_http_status(:ok)
      expect(json["data"]["id"]).to eq(listing.id.to_s)
    end

    it "returns 404 for a missing listing" do
      get "/listings/0"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /listings" do
    let(:valid_params) { { title: "Nice RV", description: "Great views", location: "Sydney", price_per_day: 150 } }

    it "creates a listing for the authenticated user" do
      post "/listings", params: valid_params, headers: auth_headers(owner)
      expect(response).to have_http_status(:created)
      expect(json["data"]["attributes"]["title"]).to eq("Nice RV")
    end

    it "returns 401 without auth" do
      post "/listings", params: valid_params
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 422 with invalid params" do
      post "/listings", params: { title: "" }, headers: auth_headers(owner)
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /listings/:id" do
    it "updates the listing as the owner" do
      patch "/listings/#{listing.id}", params: { title: "Updated" }, headers: auth_headers(owner)
      expect(response).to have_http_status(:ok)
      expect(json["data"]["attributes"]["title"]).to eq("Updated")
    end

    it "returns 403 for a non-owner" do
      patch "/listings/#{listing.id}", params: { title: "Updated" }, headers: auth_headers(other_user)
      expect(response).to have_http_status(:forbidden)
    end

    it "returns 401 without auth" do
      patch "/listings/#{listing.id}", params: { title: "Updated" }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "DELETE /listings/:id" do
    it "deletes the listing as the owner" do
      delete "/listings/#{listing.id}", headers: auth_headers(owner)
      expect(response).to have_http_status(:no_content)
    end

    it "returns 403 for a non-owner" do
      delete "/listings/#{listing.id}", headers: auth_headers(other_user)
      expect(response).to have_http_status(:forbidden)
    end

    it "returns 401 without auth" do
      delete "/listings/#{listing.id}"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
