class CreateWishlists < ActiveRecord::Migration[8.1]
  def change
    create_table :wishlists, id: :uuid do |t|
      t.string :name
      t.text :description

      t.timestamps
    end
  end
end
