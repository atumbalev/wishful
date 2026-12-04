require "test_helper"

class ItemTest < ActiveSupport::TestCase
  setup do
    @item = items(:lego)
  end

  test "fixture is valid" do
    assert @item.valid?
  end

  # name

  test "requires a name" do
    @item.name = ""

    assert_not @item.valid?
    assert_includes @item.errors[:name], "can't be blank"
  end

  test "name of only spaces is blank" do
    @item.name = "   "

    assert_not @item.valid?
  end

  test "strips whitespace around the name" do
    @item.name = "  LEGO  "

    assert_equal "LEGO", @item.name
  end

  test "name can be at most 200 characters" do
    @item.name = "a" * 200
    assert @item.valid?

    @item.name = "a" * 201
    assert_not @item.valid?
  end

  # price

  test "price is optional" do
    @item.price = nil

    assert @item.valid?
  end

  test "price can be zero" do
    @item.price = 0

    assert @item.valid?
  end

  test "price can't be negative" do
    @item.price = -1

    assert_not @item.valid?
    assert_includes @item.errors[:price], "must be greater than or equal to 0"
  end

  test "price can't be text" do
    @item.price = "cheap"

    assert_not @item.valid?
  end

  # wishlist

  test "belongs to a wishlist" do
    @item.wishlist = nil

    assert_not @item.valid?
  end

  test "is deleted along with its wishlist" do
    assert_difference("Item.count", -1) do
      wishlists(:christmas).destroy
    end
  end
end
