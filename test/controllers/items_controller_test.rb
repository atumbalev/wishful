require "test_helper"

class ItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @wishlist = wishlists(:christmas)
    @item = items(:lego)
    sign_in_as users(:one)
  end

  # signed out and other users

  test "signed-out visitors are sent to sign in" do
    sign_out

    get wishlist_item_url(@wishlist, @item)

    assert_redirected_to new_session_url
  end

  test "show returns 404 for another user's item" do
    other = wishlists(:other_christmas)

    get wishlist_item_url(other, items(:secret))

    assert_response :not_found
  end

  test "the new item form returns 404 for another user's wishlist" do
    get new_wishlist_item_url(wishlists(:other_christmas))

    assert_response :not_found
  end

  test "edit returns 404 for another user's item" do
    get edit_wishlist_item_url(wishlists(:other_christmas), items(:secret))

    assert_response :not_found
  end

  test "another user's item can't be reached through your own wishlist either" do
    get wishlist_item_url(@wishlist, items(:secret))

    assert_response :not_found
  end

  test "create can't add an item to another user's wishlist" do
    assert_no_difference("Item.count") do
      post wishlist_items_url(wishlists(:other_christmas)), params: { item: { name: "Sneaky" } }
    end

    assert_response :not_found
  end

  test "update can't change another user's item" do
    patch wishlist_item_url(wishlists(:other_christmas), items(:secret)), params: { item: { name: "Hacked" } }

    assert_response :not_found
    assert_equal "Secret gift", items(:secret).reload.name
  end

  test "destroy can't delete another user's item" do
    assert_no_difference("Item.count") do
      delete wishlist_item_url(wishlists(:other_christmas), items(:secret))
    end

    assert_response :not_found
  end

  # show

  test "show displays the item" do
    get wishlist_item_url(@wishlist, @item)

    assert_response :success
    assert_select "h1", @item.name
    assert_select ".price-tag", "€49.99"
    assert_select ".item-size", /Large/
    assert_select ".item-note", /The tuxedo cat one/
    assert_select "a.shop-link[href=?]", "https://www.lego.com"
  end

  test "show leaves out the parts an item doesn't have" do
    get wishlist_item_url(wishlists(:birthday), items(:book))

    assert_response :success
    assert_select ".price-tag", false
    assert_select ".item-size", false
    assert_select ".item-note", false
    assert_select ".shop-link", false
  end

  test "show doesn't link to a javascript: url" do
    @item.update!(url: "javascript:alert(1)")

    get wishlist_item_url(@wishlist, @item)

    assert_select ".shop-link", false
  end

  test "show returns 404 for an item from another wishlist" do
    get wishlist_item_url(wishlists(:birthday), @item)

    assert_response :not_found
  end

  # new / create

  test "new renders the form" do
    get new_wishlist_item_url(@wishlist)

    assert_response :success
    assert_select "form"
  end

  test "create saves the item and redirects to it" do
    assert_difference("@wishlist.items.count", 1) do
      post wishlist_items_url(@wishlist), params: {
        item: { name: "Sweater", price: "39.90", size: "M", url: "https://example.com", note: "Green" }
      }
    end

    item = @wishlist.items.order(:created_at).last
    assert_redirected_to wishlist_item_url(@wishlist, item)
    assert_equal [ "Sweater", 39.9, "M", "https://example.com", "Green" ],
                 [ item.name, item.price, item.size, item.url, item.note ]
  end

  test "create ignores a wishlist_id in the params" do
    post wishlist_items_url(@wishlist), params: {
      item: { name: "Sneaky", wishlist_id: wishlists(:birthday).id }
    }

    assert_equal @wishlist, Item.find_by!(name: "Sneaky").wishlist
  end

  test "create with a blank name re-renders the form" do
    assert_no_difference("Item.count") do
      post wishlist_items_url(@wishlist), params: { item: { name: "" } }
    end

    assert_response :unprocessable_content
    assert_select "small", "Name can't be blank"
  end

  test "create with a negative price re-renders the form" do
    assert_no_difference("Item.count") do
      post wishlist_items_url(@wishlist), params: { item: { name: "Sweater", price: "-5" } }
    end

    assert_response :unprocessable_content
    assert_select "small", "Price must be greater than or equal to 0"
  end

  # edit / update

  test "edit renders the form with the item's values" do
    get edit_wishlist_item_url(@wishlist, @item)

    assert_response :success
    assert_select "input[name='item[size]'][value=?]", "Large"
  end

  test "update changes the item and redirects to it" do
    patch wishlist_item_url(@wishlist, @item), params: { item: { size: "Small" } }

    assert_redirected_to wishlist_item_url(@wishlist, @item)
    assert_response :see_other
    assert_equal "Small", @item.reload.size
  end

  test "update with a blank name re-renders the form" do
    patch wishlist_item_url(@wishlist, @item), params: { item: { name: "" } }

    assert_response :unprocessable_content
    assert_equal "LEGO Botanical set", @item.reload.name
  end

  # destroy

  test "destroy deletes the item and redirects to the wishlist" do
    assert_difference("Item.count", -1) do
      delete wishlist_item_url(@wishlist, @item)
    end

    assert_redirected_to wishlist_url(@wishlist)
    assert_response :see_other
  end

  test "destroy can't delete an item from another wishlist" do
    assert_no_difference("Item.count") do
      delete wishlist_item_url(wishlists(:birthday), @item)
    end

    assert_response :not_found
  end
end
