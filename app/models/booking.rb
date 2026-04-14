class Booking < ApplicationRecord
  belongs_to :hirer, class_name: "User"
  belongs_to :rv_listing

  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :status, inclusion: { in: %w[pending confirmed rejected] }
  validate :end_date_after_start_date

  scope :for_user, ->(user) {
    joins(:rv_listing).where(hirer: user).or(joins(:rv_listing).where(rv_listings: { owner_id: user.id }))
  }

  private

  def end_date_after_start_date
    return unless start_date && end_date
    errors.add(:end_date, "must be after start date") unless end_date > start_date
  end
end
