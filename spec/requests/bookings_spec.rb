require 'rails_helper'

RSpec.describe "Bookings", type: :request do
  let(:owner) { create(:user) }
  let(:hirer) { create(:user) }
  let!(:listing) { create(:rv_listing, owner: owner) }

  def auth_headers(user)
    { "Authorization" => "Bearer #{user.api_token}" }
  end

  def json
    JSON.parse(response.body)
  end

  describe "POST /listings/:listing_id/bookings" do
    let(:valid_params) { { start_date: Date.today + 7, end_date: Date.today + 14 } }

    it "creates a booking as a hirer" do
      post "/listings/#{listing.id}/bookings", params: valid_params, headers: auth_headers(hirer)
      expect(response).to have_http_status(:created)
      expect(json["data"]["attributes"]["status"]).to eq("pending")
    end

    it "returns 403 when the owner tries to book their own listing" do
      post "/listings/#{listing.id}/bookings", params: valid_params, headers: auth_headers(owner)
      expect(response).to have_http_status(:forbidden)
    end

    it "returns 401 without auth" do
      post "/listings/#{listing.id}/bookings", params: valid_params
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 422 with invalid params" do
      post "/listings/#{listing.id}/bookings", params: { start_date: Date.today + 14, end_date: Date.today + 7 }, headers: auth_headers(hirer)
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns 404 for a missing listing" do
      post "/listings/0/bookings", params: valid_params, headers: auth_headers(hirer)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /bookings" do
    let!(:booking) { create(:booking, rv_listing: listing, hirer: hirer) }

    it "returns bookings for the current user" do
      get "/bookings", headers: auth_headers(hirer)
      expect(response).to have_http_status(:ok)
      expect(json["data"].length).to eq(1)
    end

    it "returns 401 without auth" do
      get "/bookings"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /bookings/:id/confirm" do
    let!(:booking) { create(:booking, rv_listing: listing, hirer: hirer) }

    it "confirms the booking as the listing owner" do
      patch "/bookings/#{booking.id}/confirm", headers: auth_headers(owner)
      expect(response).to have_http_status(:ok)
      expect(json["data"]["attributes"]["status"]).to eq("confirmed")
    end

    it "returns 403 for a non-owner" do
      patch "/bookings/#{booking.id}/confirm", headers: auth_headers(hirer)
      expect(response).to have_http_status(:forbidden)
    end

    it "returns 401 without auth" do
      patch "/bookings/#{booking.id}/confirm"
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 404 for a missing booking" do
      patch "/bookings/0/confirm", headers: auth_headers(owner)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /bookings/:id/reject" do
    let!(:booking) { create(:booking, rv_listing: listing, hirer: hirer) }

    it "rejects the booking as the listing owner" do
      patch "/bookings/#{booking.id}/reject", headers: auth_headers(owner)
      expect(response).to have_http_status(:ok)
      expect(json["data"]["attributes"]["status"]).to eq("rejected")
    end

    it "returns 403 for a non-owner" do
      patch "/bookings/#{booking.id}/reject", headers: auth_headers(hirer)
      expect(response).to have_http_status(:forbidden)
    end

    it "returns 401 without auth" do
      patch "/bookings/#{booking.id}/reject"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
