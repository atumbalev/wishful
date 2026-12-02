class ReplaceWishlistsNameIndexWithCaseInsensitive < ActiveRecord::Migration[8.1]
  def change
    remove_index :wishlists, :name, unique: true
    add_index :wishlists, "lower(name)", unique: true, name: "index_wishlists_on_lower_name"
  end
end
