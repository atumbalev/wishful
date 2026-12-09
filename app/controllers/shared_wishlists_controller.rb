class SharedWishlistsController < ApplicationController
  allow_unauthenticated_access

  def show
    @wishlist = Wishlist.includes(:items).find_by!(share_token: params[:token])
  rescue ActiveRecord::RecordNotFound
    # A friendly page instead of a redirect: visitors usually aren't logged in,
    # so redirecting to root would bounce them to the login page with no message
    render :not_found, status: :not_found
  end

  private
    # Friends and family open this on whatever phone they have: an old browser
    # may show it less polished, but should never be turned away
    def any_browser_allowed?
      true
    end
end
