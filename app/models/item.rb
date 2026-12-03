class Item < ApplicationRecord
  belongs_to :wishlist

  normalizes :name, with: ->(name) { name.strip }

  validates :price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :name, presence: true, length: { maximum: 200 }
end
