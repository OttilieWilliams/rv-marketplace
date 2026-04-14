class User < ApplicationRecord
  has_secure_token :api_token

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true

  has_many :rv_listings, foreign_key: :owner_id, dependent: :destroy
  has_many :bookings, foreign_key: :hirer_id, dependent: :destroy
  has_many :messages, dependent: :destroy
end
