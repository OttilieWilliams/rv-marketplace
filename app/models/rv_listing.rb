class RVListing < ApplicationRecord
  belongs_to :owner, class_name: "User"

  validates :title, presence: true
  validates :description, presence: true
  validates :location, presence: true
  validates :price_per_day, presence: true

  has_many :bookings, dependent: :destroy
  has_many :messages, dependent: :destroy
end
