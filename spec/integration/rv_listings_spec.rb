require 'swagger_helper'

RSpec.describe 'Listings', type: :request do
  let(:owner) { create(:user) }
  let(:other_user) { create(:user) }
  let!(:listing) { create(:rv_listing, owner: owner) }

  path '/listings' do
    get 'List all listings' do
      tags 'Listings'
      description 'Returns all RV listings. No authentication required.'
      produces 'application/json'
      security []

      response '200', 'listings returned' do
        run_test!
      end
    end

    post 'Create a listing' do
      tags 'Listings'
      description 'Creates a new RV listing owned by the authenticated user.'
      consumes 'application/json'
      produces 'application/json'
      security [ { bearerAuth: [] } ]

      parameter name: :params, in: :body, schema: {
        type: :object,
        properties: {
          title:         { type: :string, example: 'Classic Airstream' },
          description:   { type: :string, example: 'A beautiful restored trailer.' },
          location:      { type: :string, example: 'Byron Bay, NSW' },
          price_per_day: { type: :number, example: 195.0 }
        },
        required: %w[title description location price_per_day]
      }

      response '201', 'listing created' do
        let(:Authorization) { "Bearer #{owner.api_token}" }
        let(:params) { { title: 'Nice RV', description: 'Great views', location: 'Sydney', price_per_day: 150 } }
        run_test!
      end

      response '401', 'unauthorized — no valid Bearer token provided' do
        let(:Authorization) { nil }
        let(:params) { { title: 'Nice RV', description: 'Great views', location: 'Sydney', price_per_day: 150 } }
        run_test!
      end

      response '422', 'invalid params' do
        let(:Authorization) { "Bearer #{owner.api_token}" }
        let(:params) { { title: '' } }
        run_test!
      end
    end
  end

  path '/listings/{id}' do
    parameter name: :id, in: :path, type: :integer

    get 'Get a listing' do
      tags 'Listings'
      description 'Returns a single RV listing. No authentication required.'
      produces 'application/json'
      security []

      response '200', 'listing returned' do
        let(:id) { listing.id }
        run_test!
      end

      response '404', 'listing not found' do
        let(:id) { 0 }
        run_test!
      end
    end

    patch 'Update a listing' do
      tags 'Listings'
      description 'Updates a listing. Only the owner of the listing may do this.'
      consumes 'application/json'
      produces 'application/json'
      security [ { bearerAuth: [] } ]

      parameter name: :params, in: :body, schema: {
        type: :object,
        properties: {
          title:         { type: :string },
          description:   { type: :string },
          location:      { type: :string },
          price_per_day: { type: :number }
        }
      }

      response '200', 'listing updated' do
        let(:Authorization) { "Bearer #{owner.api_token}" }
        let(:id) { listing.id }
        let(:params) { { title: 'Updated Title' } }
        run_test!
      end

      response '403', 'forbidden — authenticated user is not the listing owner' do
        let(:Authorization) { "Bearer #{other_user.api_token}" }
        let(:id) { listing.id }
        let(:params) { { title: 'Updated Title' } }
        run_test!
      end

      response '401', 'unauthorized — no valid Bearer token provided' do
        let(:Authorization) { nil }
        let(:id) { listing.id }
        let(:params) { { title: 'Updated Title' } }
        run_test!
      end
    end

    delete 'Delete a listing' do
      tags 'Listings'
      description 'Permanently deletes a listing. Only the owner of the listing may do this.'
      security [ { bearerAuth: [] } ]

      response '204', 'listing deleted' do
        let(:Authorization) { "Bearer #{owner.api_token}" }
        let(:id) { listing.id }
        run_test!
      end

      response '403', 'forbidden — authenticated user is not the listing owner' do
        let(:Authorization) { "Bearer #{other_user.api_token}" }
        let(:id) { listing.id }
        run_test!
      end

      response '401', 'unauthorized — no valid Bearer token provided' do
        let(:Authorization) { nil }
        let(:id) { listing.id }
        run_test!
      end
    end
  end
end
