class Wishlist < ApplicationRecord
  SHARE_TOKEN_LENGTH = 24

  belongs_to :user
  has_many :items, -> { order(:created_at) }, dependent: :destroy

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true,
                   length: { maximum: 100 },
                   uniqueness: { case_sensitive: false, scope: :user_id }

  def share!
    update_columns(share_token: SecureRandom.base58(SHARE_TOKEN_LENGTH))
  end

  def unshare!
    update_columns(share_token: nil)
  end

  def shared?
    share_token?
  end
end
