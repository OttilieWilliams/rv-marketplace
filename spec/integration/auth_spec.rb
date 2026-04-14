require 'swagger_helper'

RSpec.describe 'Auth', type: :request do
  path '/auth/register' do
    post 'Register a new user' do
      tags 'Auth'
      consumes 'application/json'
      produces 'application/json'
      security []

      parameter name: :params, in: :body, schema: {
        type: :object,
        properties: {
          name:  { type: :string, example: 'Alice Nguyen' },
          email: { type: :string, example: 'alice@example.com' }
        },
        required: %w[name email]
      }

      response '201', 'user created' do
        let(:params) { { name: 'Alice Nguyen', email: 'alice@example.com' } }
        run_test!
      end

      response '422', 'invalid params' do
        let(:params) { { name: '', email: '' } }
        run_test!
      end
    end
  end

  path '/auth/login' do
    post 'Log in and retrieve token' do
      tags 'Auth'
      consumes 'application/json'
      produces 'application/json'
      security []

      parameter name: :params, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string, example: 'alice@example.com' }
        },
        required: %w[email]
      }

      response '200', 'login successful' do
        let(:params) { { email: create(:user).email } }
        run_test!
      end

      response '401', 'unknown email' do
        let(:params) { { email: 'nobody@example.com' } }
        run_test!
      end
    end
  end
end
