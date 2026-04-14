require 'rails_helper'

RSpec.describe Booking, type: :model do
  describe "validations" do
    it { should validate_presence_of(:start_date) }
    it { should validate_presence_of(:end_date) }
    it { should validate_inclusion_of(:status).in_array(%w[pending confirmed rejected]) }
  end

  describe "associations" do
    it { should belong_to(:hirer).class_name("User") }
    it { should belong_to(:rv_listing) }
  end

  describe "end_date_after_start_date" do
    it "is invalid when end_date is before start_date" do
      booking = build(:booking, start_date: Date.today + 10, end_date: Date.today + 5)
      expect(booking).not_to be_valid
      expect(booking.errors[:end_date]).to include("must be after start date")
    end

    it "is invalid when end_date equals start_date" do
      booking = build(:booking, start_date: Date.today + 5, end_date: Date.today + 5)
      expect(booking).not_to be_valid
    end

    it "is valid when end_date is after start_date" do
      booking = build(:booking, start_date: Date.today + 5, end_date: Date.today + 10)
      expect(booking).to be_valid
    end
  end
end
