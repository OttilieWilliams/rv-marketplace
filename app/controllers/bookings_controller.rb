class BookingsController < ApplicationController
  before_action :set_listing, only: [ :create ]
  before_action :require_not_owner!, only: [ :create ]
  before_action :set_booking, only: [ :confirm, :reject ]
  before_action :require_listing_owner!, only: [ :confirm, :reject ]

  def index
    @bookings = Booking.for_user(@current_user).includes(:rv_listing, :hirer)
    render json: BookingSerializer.new(@bookings).serializable_hash
  end

  def create
    @booking = @listing.bookings.new(booking_params.merge(hirer: @current_user))
    if @booking.save
      render json: BookingSerializer.new(@booking).serializable_hash, status: :created
    else
      render json: { errors: @booking.errors }, status: :unprocessable_content
    end
  end

  def confirm
    if @booking.update(status: "confirmed")
      render json: BookingSerializer.new(@booking).serializable_hash
    else
      render json: { errors: @booking.errors }, status: :unprocessable_content
    end
  end

  def reject
    if @booking.update(status: "rejected")
      render json: BookingSerializer.new(@booking).serializable_hash
    else
      render json: { errors: @booking.errors }, status: :unprocessable_content
    end
  end

  private

  def set_listing
    @listing = RVListing.find(params[:listing_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Listing not found" }, status: :not_found
  end

  def set_booking
    @booking = Booking.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Booking not found" }, status: :not_found
  end

  def require_listing_owner!
    render json: { error: "Forbidden" }, status: :forbidden unless @booking.rv_listing.owner == @current_user
  end

  def require_not_owner!
    render json: { error: "Forbidden" }, status: :forbidden if @listing.owner == @current_user
  end

  def booking_params
    params.permit(:start_date, :end_date)
  end
end
