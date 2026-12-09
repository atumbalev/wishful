class SharesController < ApplicationController
  include WishlistScoped

  def create
    @wishlist.share!
    # Reopens the share dialog, so the new link is right there to copy
    redirect_to wishlist_path(@wishlist, share: "open")
  rescue ActiveRecord::RecordNotUnique # token collision: practically impossible, a retry makes a new one
    redirect_to @wishlist, alert: "Couldn't create a share link. Please try again."
  end

  def destroy
    @wishlist.unshare!
    redirect_to @wishlist, notice: "Sharing stopped. The old link no longer works.", status: :see_other
  end
end
