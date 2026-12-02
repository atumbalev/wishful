class WishlistsController < ApplicationController
  def index
    @wishlists = Wishlist.all
  end

  def show
    @wishlist = Wishlist.find(params[:id])
  end

  def new
    @wishlist = Wishlist.new
  end

  def create
    @wishlist = Wishlist.new(wishlist_params)

    if @wishlist.save
      redirect_to @wishlist, notice: "Wishlist created!"
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    @wishlist = Wishlist.find(params[:id])
    @wishlist.destroy
    redirect_to wishlists_path, notice: "Wishlist deleted!", status: :see_other
  end

  private
  def wishlist_params
    params.expect(wishlist: [ :name, :description ])
  end
end
