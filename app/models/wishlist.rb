class Wishlist < ApplicationRecord
  belongs_to :user

  has_many :items, dependent: :destroy

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true,
                   length: { maximum: 100 },
                   uniqueness: { case_sensitive: false, scope: :user_id }
end
