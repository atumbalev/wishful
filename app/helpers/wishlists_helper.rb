module WishlistsHelper
  # "3 items · €129.97 total" (the total only when some items have a price).
  # Works on already-loaded items, so it doesn't add a query per wishlist on the index.
  def wishlist_summary(wishlist)
    items = wishlist.items
    total = items.filter_map(&:price).sum
    parts = [ pluralize(items.size, "item") ]
    parts << "#{format_price(total)} total" if total.positive?
    parts.join(" · ")
  end
end
