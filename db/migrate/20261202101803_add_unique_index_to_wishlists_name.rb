class AddUniqueIndexToWishlistsName < ActiveRecord::Migration[8.1]
  def change
    add_index :wishlists, :name, unique: true
  end
end
