class Wishlist < ApplicationRecord
  validates :name, presence: true, uniqueness: true
end
