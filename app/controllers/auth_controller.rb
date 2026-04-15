class AuthController < ApplicationController
  skip_before_action :authenticate_user!
  rate_limit to: 10, within: 1.minute, only: [ :login ]

  def register
    user = User.new(register_params)
    if user.save
      render json: { api_token: user.api_token }, status: :created
    else
      render json: { errors: user.errors }, status: :unprocessable_content
    end
  end

  # Note: login is email-only as the spec does not include a password field.
  # In a production system this would require password verification.
  def login
    user = User.find_by(email: login_params[:email])
    if user
      render json: { api_token: user.api_token }, status: :ok
    else
      render json: { error: "Invalid credentials" }, status: :unauthorized
    end
  end

  private

  def register_params
    params.permit(:name, :email)
  end

  def login_params
    params.permit(:email)
  end
end
