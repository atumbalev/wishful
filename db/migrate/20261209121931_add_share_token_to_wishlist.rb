class AddShareTokenToWishlist < ActiveRecord::Migration[8.1]
  def change
    add_column :wishlists, :share_token, :string
    add_index :wishlists, :share_token, unique: true
  end
end
