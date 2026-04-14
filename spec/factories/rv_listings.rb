FactoryBot.define do
  factory :rv_listing do
    title         { Faker::Vehicle.make_and_model }
    description   { Faker::Lorem.paragraph }
    location      { Faker::Address.city }
    price_per_day { Faker::Commerce.price(range: 50..500) }
    association :owner, factory: :user
  end
end
