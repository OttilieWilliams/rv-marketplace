require 'rails_helper'

RSpec.describe User, type: :model do
  subject { build(:user) }
  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email) }
  end

  describe "associations" do
    it { should have_many(:rv_listings).with_foreign_key(:owner_id) }
    it { should have_many(:bookings).with_foreign_key(:hirer_id) }
    it { should have_many(:messages) }
  end
end
