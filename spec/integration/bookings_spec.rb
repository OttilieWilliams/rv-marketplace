require 'swagger_helper'

RSpec.describe 'Bookings', type: :request do
  let(:owner) { create(:user) }
  let(:hirer) { create(:user) }
  let!(:listing) { create(:rv_listing, owner: owner) }

  path '/listings/{listing_id}/bookings' do
    parameter name: :listing_id, in: :path, type: :integer

    post 'Create a booking' do
      tags 'Bookings'
      description 'Creates a booking request on a listing. The authenticated user becomes the hirer. The listing owner cannot book their own listing.'
      consumes 'application/json'
      produces 'application/json'
      security [ { bearerAuth: [] } ]

      parameter name: :params, in: :body, schema: {
        type: :object,
        properties: {
          start_date: { type: :string, format: :date, example: '2026-06-01' },
          end_date:   { type: :string, format: :date, example: '2026-06-07' }
        },
        required: %w[start_date end_date]
      }

      response '201', 'booking created with status pending' do
        let(:Authorization) { "Bearer #{hirer.api_token}" }
        let(:listing_id) { listing.id }
        let(:params) { { start_date: Date.today + 7, end_date: Date.today + 14 } }
        run_test!
      end

      response '403', 'forbidden — listing owner cannot book their own listing' do
        let(:Authorization) { "Bearer #{owner.api_token}" }
        let(:listing_id) { listing.id }
        let(:params) { { start_date: Date.today + 7, end_date: Date.today + 14 } }
        run_test!
      end

      response '401', 'unauthorized — no valid Bearer token provided' do
        let(:Authorization) { nil }
        let(:listing_id) { listing.id }
        let(:params) { { start_date: Date.today + 7, end_date: Date.today + 14 } }
        run_test!
      end

      response '422', 'invalid params — end_date must be after start_date' do
        let(:Authorization) { "Bearer #{hirer.api_token}" }
        let(:listing_id) { listing.id }
        let(:params) { { start_date: Date.today + 14, end_date: Date.today + 7 } }
        run_test!
      end

      response '404', 'listing not found' do
        let(:Authorization) { "Bearer #{hirer.api_token}" }
        let(:listing_id) { 0 }
        let(:params) { { start_date: Date.today + 7, end_date: Date.today + 14 } }
        run_test!
      end
    end
  end

  path '/bookings' do
    get 'List bookings for current user' do
      tags 'Bookings'
      description 'Returns all bookings where the authenticated user is either the hirer or the listing owner.'
      produces 'application/json'
      security [ { bearerAuth: [] } ]

      response '200', 'bookings returned' do
        let(:Authorization) { "Bearer #{hirer.api_token}" }
        let!(:booking) { create(:booking, rv_listing: listing, hirer: hirer) }
        run_test!
      end

      response '401', 'unauthorized — no valid Bearer token provided' do
        let(:Authorization) { nil }
        run_test!
      end
    end
  end

  path '/bookings/{id}/confirm' do
    parameter name: :id, in: :path, type: :integer

    patch 'Confirm a booking' do
      tags 'Bookings'
      description 'Confirms a booking request. Only the owner of the listing may do this.'
      produces 'application/json'
      security [ { bearerAuth: [] } ]

      response '200', 'booking confirmed' do
        let(:Authorization) { "Bearer #{owner.api_token}" }
        let!(:booking) { create(:booking, rv_listing: listing, hirer: hirer) }
        let(:id) { booking.id }
        run_test!
      end

      response '403', 'forbidden — authenticated user is not the listing owner' do
        let(:Authorization) { "Bearer #{hirer.api_token}" }
        let!(:booking) { create(:booking, rv_listing: listing, hirer: hirer) }
        let(:id) { booking.id }
        run_test!
      end

      response '401', 'unauthorized — no valid Bearer token provided' do
        let(:Authorization) { nil }
        let!(:booking) { create(:booking, rv_listing: listing, hirer: hirer) }
        let(:id) { booking.id }
        run_test!
      end

      response '404', 'booking not found' do
        let(:Authorization) { "Bearer #{owner.api_token}" }
        let(:id) { 0 }
        run_test!
      end
    end
  end

  path '/bookings/{id}/reject' do
    parameter name: :id, in: :path, type: :integer

    patch 'Reject a booking' do
      tags 'Bookings'
      description 'Rejects a booking request. Only the owner of the listing may do this.'
      produces 'application/json'
      security [ { bearerAuth: [] } ]

      response '200', 'booking rejected' do
        let(:Authorization) { "Bearer #{owner.api_token}" }
        let!(:booking) { create(:booking, rv_listing: listing, hirer: hirer) }
        let(:id) { booking.id }
        run_test!
      end

      response '403', 'forbidden — authenticated user is not the listing owner' do
        let(:Authorization) { "Bearer #{hirer.api_token}" }
        let!(:booking) { create(:booking, rv_listing: listing, hirer: hirer) }
        let(:id) { booking.id }
        run_test!
      end

      response '401', 'unauthorized — no valid Bearer token provided' do
        let(:Authorization) { nil }
        let!(:booking) { create(:booking, rv_listing: listing, hirer: hirer) }
        let(:id) { booking.id }
        run_test!
      end
    end
  end
end
