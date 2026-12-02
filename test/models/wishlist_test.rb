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

  test "is invalid with a duplicate name" do
    duplicate = Wishlist.new(name: @wishlist.name)

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end

  test "a name with extra whitespace still counts as a duplicate" do
    duplicate = Wishlist.new(name: " #{@wishlist.name} ")
    assert_not duplicate.valid?
  end

  test "is invalid with the same name in a different case" do
    duplicate = Wishlist.new(name: @wishlist.name.upcase)

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end

  test "database rejects the same name in a different case" do
    duplicate = Wishlist.new(name: @wishlist.name.upcase)

    assert_raises(ActiveRecord::RecordNotUnique) do
      duplicate.save!(validate: false)
    end
  end

  test "cannot create a wishlist with duplicate name" do
    duplicate = Wishlist.new(name: @wishlist.name)

    assert_raises(ActiveRecord::RecordNotUnique) do
      duplicate.save!(validate: false)
    end
  end
end
