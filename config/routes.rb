Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  post "auth/register", to: "auth#register"
  post "auth/login",    to: "auth#login"

  resources :listings, controller: "rv_listings", only: [ :index, :show, :create, :update, :destroy ] do
    resources :bookings, only: [ :create ]
  end

  resources :bookings, only: [ :index ] do
    member do
      patch :confirm
      patch :reject
    end
  end
end
