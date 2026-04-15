class RVListingsController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :index, :show ]
  before_action :set_listing, only: [ :show, :update, :destroy ]
  before_action :require_listing_owner!, only: [ :update, :destroy ]

  def index
    @listings = RVListing.includes(:owner).all
    expires_in 5.minutes, public: true
    render json: RVListingSerializer.new(@listings).serializable_hash
  end

  def show
    render json: RVListingSerializer.new(@listing).serializable_hash
  end

  def create
    @listing = RVListing.new(listing_params.merge(owner: @current_user))
    if @listing.save
      render json: RVListingSerializer.new(@listing).serializable_hash, status: :created
    else
      render json: { errors: @listing.errors }, status: :unprocessable_content
    end
  end

  def update
    if @listing.update(listing_params)
      render json: RVListingSerializer.new(@listing).serializable_hash
    else
      render json: { errors: @listing.errors }, status: :unprocessable_content
    end
  end

  def destroy
    @listing.destroy
    head :no_content
  end

  private

  def set_listing
    @listing = RVListing.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Listing not found" }, status: :not_found
  end

  def require_listing_owner!
    render json: { error: "Forbidden" }, status: :forbidden unless @listing.owner == @current_user
  end

  def listing_params
    params.permit(:title, :description, :location, :price_per_day)
  end
end
