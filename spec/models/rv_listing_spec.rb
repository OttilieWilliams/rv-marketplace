require 'rails_helper'

RSpec.describe RVListing, type: :model do
  describe "validations" do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:description) }
    it { should validate_presence_of(:location) }
    it { should validate_presence_of(:price_per_day) }
  end

  describe "associations" do
    it { should belong_to(:owner).class_name("User") }
    it { should have_many(:bookings).dependent(:destroy) }
    it { should have_many(:messages).dependent(:destroy) }
  end
end
