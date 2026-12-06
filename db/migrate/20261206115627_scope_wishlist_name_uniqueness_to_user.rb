class ScopeWishlistNameUniquenessToUser < ActiveRecord::Migration[8.1]
  def change
    remove_index :wishlists, "lower(name)", unique: true, name: "index_wishlists_on_lower_name"
    add_index :wishlists, "user_id, lower(name)", unique: true, name: "index_wishlists_on_user_id_and_lower_name"
  end
end
