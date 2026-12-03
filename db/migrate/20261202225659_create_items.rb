class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items, id: :uuid do |t|
      t.references :wishlist, null: false, foreign_key: true, type: :uuid
      t.string :name, null: false
      t.string :url
      t.decimal :price, precision: 10, scale: 2
      t.text :note

      t.timestamps

      t.check_constraint "price >= 0", name: "items_price_non_negative"
    end
  end
end
