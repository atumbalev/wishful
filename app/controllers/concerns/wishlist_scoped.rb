module WishlistScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_wishlist
  end

  private
    def set_wishlist
      @wishlist = Current.user.wishlists.find(params[:wishlist_id])
    end
end
