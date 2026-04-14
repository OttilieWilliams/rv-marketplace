class BookingSerializer
  include JSONAPI::Serializer
  attributes :start_date, :end_date, :status
  belongs_to :hirer, serializer: UserSerializer
  belongs_to :rv_listing, serializer: RVListingSerializer
end
