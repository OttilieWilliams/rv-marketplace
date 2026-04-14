class RVListingSerializer
  include JSONAPI::Serializer
  attributes :title, :description, :location, :price_per_day
  belongs_to :owner, serializer: UserSerializer
end
