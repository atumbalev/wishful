require "test_helper"

class WishlistTest < ActiveSupport::TestCase
  setup do
    @wishlist = wishlists(:birthday)
  end

  test "is valid with a name" do
    assert @wishlist.valid?
  end

  test "is valid without a description" do
    @wishlist.description = nil
    assert @wishlist.valid?
  end

  test "is invalid with a name longer than 100 characters" do
    @wishlist.name = "a" * 101
    assert_not @wishlist.valid?
  end

  test "is valid with a name of exactly 100 characters" do
    @wishlist.name = "a" * 100
    assert @wishlist.valid?
  end

  test "strips whitespace from the name" do
    wishlist = Wishlist.new(name: "  Anniversary  ")
    assert_equal "Anniversary", wishlist.name
  end

  test "is invalid with a blank name" do
    [ nil, "", " " ].each do |blank_name|
      @wishlist.name = blank_name
      assert_not @wishlist.valid?, "expected name #{blank_name.inspect} to be invalid"
    end
  end

  test "belongs to a user" do
    @wishlist.user = nil

    assert_not @wishlist.valid?
  end

  # name uniqueness is per user

  test "is invalid with a name the same user already has" do
    duplicate = @wishlist.user.wishlists.new(name: @wishlist.name)

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end

  test "a name with extra whitespace still counts as a duplicate" do
    duplicate = @wishlist.user.wishlists.new(name: " #{@wishlist.name} ")
    assert_not duplicate.valid?
  end

  test "is invalid with the same name in a different case" do
    duplicate = @wishlist.user.wishlists.new(name: @wishlist.name.upcase)

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end

  test "different users can have wishlists with the same name" do
    # users(:two) already has a "Christmas" list in the fixtures
    assert_equal wishlists(:christmas).name, wishlists(:other_christmas).name
    assert wishlists(:other_christmas).valid?

    assert users(:two).wishlists.new(name: @wishlist.name).valid?
  end

  test "database rejects the same name for the same user in a different case" do
    duplicate = @wishlist.user.wishlists.new(name: @wishlist.name.upcase)

    assert_raises(ActiveRecord::RecordNotUnique) do
      duplicate.save!(validate: false)
    end
  end

  test "database allows the same name for a different user" do
    assert_nothing_raised do
      users(:two).wishlists.new(name: @wishlist.name).save!(validate: false)
    end
  end

  # sharing

  test "a new wishlist isn't shared" do
    assert_not @wishlist.shared?
    assert_nil @wishlist.share_token
  end

  test "share! saves a #{Wishlist::SHARE_TOKEN_LENGTH}-character token" do
    @wishlist.share!

    assert @wishlist.reload.shared?
    assert_equal Wishlist::SHARE_TOKEN_LENGTH, @wishlist.share_token.length
  end

  test "share! on a shared wishlist replaces the token" do
    @wishlist.share!
    old_token = @wishlist.share_token

    @wishlist.share!

    assert_not_equal old_token, @wishlist.reload.share_token
  end

  test "unshare! clears the token" do
    @wishlist.share!

    @wishlist.unshare!

    assert_not @wishlist.reload.shared?
    assert_nil @wishlist.share_token
  end

  test "database rejects two wishlists with the same token" do
    @wishlist.share!
    other = wishlists(:christmas)

    assert_raises(ActiveRecord::RecordNotUnique) do
      other.update_column(:share_token, @wishlist.share_token)
    end
  end

  test "sharing works even when the wishlist is invalid for another reason" do
    @wishlist.update_column(:name, "a" * 120) # e.g. saved before the length limit existed

    @wishlist.share!
    assert @wishlist.reload.shared?

    @wishlist.unshare!
    assert_not @wishlist.reload.shared?
  end

  # items

  test "items come back oldest first" do
    newer = @wishlist.items.create!(name: "Newer", created_at: 1.minute.from_now)
    older = @wishlist.items.create!(name: "Older", created_at: 1.day.ago)

    assert_equal [ older, newer ], @wishlist.items.reload.to_a.values_at(0, -1)
  end
end
