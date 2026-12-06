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
end
