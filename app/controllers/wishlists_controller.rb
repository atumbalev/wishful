class WishlistsController < ApplicationController
  before_action :set_wishlist, only: %i[ show edit update destroy ]

  def index
    @wishlists = Current.user.wishlists.includes(:items) # cards show item counts; load items in one query
  end

  def show
  end

  def new
    @wishlist = Current.user.wishlists.new
  end

  def edit
  end

  def create
    @wishlist = Current.user.wishlists.new(wishlist_params)

    if @wishlist.save
      redirect_to @wishlist, notice: "Wishlist created!"
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @wishlist.update(wishlist_params)
      redirect_to @wishlist, notice: "Wishlist updated!", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @wishlist.destroy
    redirect_to wishlists_path, notice: "Wishlist deleted!", status: :see_other
  end

  private
    def wishlist_params
      params.expect(wishlist: [ :name, :description ])
    end

    def set_wishlist
      @wishlist = Current.user.wishlists.find(params[:id])
    end
end
