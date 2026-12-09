require "test_helper"

# The public page at /shared/:token. A share link only lets people *look*:
# knowing the token must never let anyone change the wishlist or its items.
class SharedWishlistsControllerTest < ActionDispatch::IntegrationTest
  OLD_BROWSER = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/90.0.4430.93 Safari/537.36"

  setup do
    @wishlist = wishlists(:christmas)
    @item = items(:lego)
    @wishlist.share!
    @token = @wishlist.share_token
  end

  # viewing

  test "anyone with the link can see the wishlist and its items without signing in" do
    get shared_wishlist_url(@token)

    assert_response :success
    assert_select "h1", @wishlist.name
    assert_select "h3", @item.name
  end

  test "only shows this wishlist's items" do
    get shared_wishlist_url(@token)

    assert_no_match items(:book).name, response.body
    assert_no_match items(:secret).name, response.body
  end

  test "has no buttons, forms or links to edit anything" do
    get shared_wishlist_url(@token)

    assert_select "form", 0
    assert_select "a[href^='/wishlists']", 0
  end

  test "doesn't show the owner's email address" do
    get shared_wishlist_url(@token)

    assert_no_match @wishlist.user.email_address, response.body
  end

  test "asks search engines not to index it" do
    get shared_wishlist_url(@token)

    assert_select "meta[name=robots][content*=noindex]"
  end

  test "shop links don't send the secret URL to the shop" do
    get shared_wishlist_url(@token)

    assert_select "a[href='#{@item.url}'][rel~=noreferrer]"
  end

  test "old browsers can open the shared page" do
    get shared_wishlist_url(@token), headers: { "User-Agent" => OLD_BROWSER }

    assert_response :success
  end

  test "old browsers are still turned away from the rest of the app" do
    sign_in_as users(:one)

    get wishlist_url(@wishlist), headers: { "User-Agent" => OLD_BROWSER }

    assert_response :not_acceptable
  end

  test "an unknown token shows the friendly not-found page" do
    get shared_wishlist_url("not-a-real-token")

    assert_response :not_found
    assert_select "h1", "This link doesn't work"
  end

  test "the link stops working after sharing is turned off" do
    @wishlist.unshare!

    get shared_wishlist_url(@token)

    assert_response :not_found
  end

  # changing things through the link: the share URL only answers GET

  test "the share URL doesn't accept POST, PATCH, PUT or DELETE" do
    name = @wishlist.name

    post shared_wishlist_url(@token), params: { wishlist: { name: "Hacked" } }
    assert_response :not_found
    patch shared_wishlist_url(@token), params: { wishlist: { name: "Hacked" } }
    assert_response :not_found
    put shared_wishlist_url(@token), params: { wishlist: { name: "Hacked" } }
    assert_response :not_found
    delete shared_wishlist_url(@token)
    assert_response :not_found

    assert_equal name, @wishlist.reload.name
    assert @wishlist.shared?
  end

  test "there are no item pages or item actions under the share URL" do
    get "/shared/#{@token}/items/#{@item.id}"
    assert_response :not_found

    post "/shared/#{@token}/items", params: { item: { name: "Pony" } }
    assert_response :not_found
  end

  # signed-out visitors who have the link

  test "signed-out visitors with the link can't edit or delete the wishlist" do
    patch wishlist_url(@wishlist), params: { wishlist: { name: "Hacked" } }
    assert_redirected_to new_session_url

    delete wishlist_url(@wishlist)
    assert_redirected_to new_session_url

    assert_equal "Christmas", @wishlist.reload.name
  end

  test "signed-out visitors with the link can't add, edit or delete items" do
    assert_no_difference "Item.count" do
      post wishlist_items_url(@wishlist), params: { item: { name: "Pony" } }
      delete wishlist_item_url(@wishlist, @item)
    end

    patch wishlist_item_url(@wishlist, @item), params: { item: { name: "Hacked", price: 0 } }

    assert_equal "LEGO Botanical set", @item.reload.name
    assert_equal 49.99, @item.price
  end

  test "signed-out visitors with the link can't open the owner's pages" do
    get wishlist_url(@wishlist)
    assert_redirected_to new_session_url

    get wishlist_item_url(@wishlist, @item)
    assert_redirected_to new_session_url
  end

  # signed-in users who have the link (a friend with their own account)

  test "another user with the link can view it" do
    sign_in_as users(:two)

    get shared_wishlist_url(@token)

    assert_response :success
  end

  test "another user with the link can't edit or delete the wishlist" do
    sign_in_as users(:two)

    patch wishlist_url(@wishlist), params: { wishlist: { name: "Hacked" } }
    assert_response :not_found

    delete wishlist_url(@wishlist)
    assert_response :not_found

    assert_equal "Christmas", @wishlist.reload.name
  end

  test "another user with the link can't add, edit or delete items" do
    sign_in_as users(:two)

    assert_no_difference "Item.count" do
      post wishlist_items_url(@wishlist), params: { item: { name: "Pony" } }
      assert_response :not_found

      delete wishlist_item_url(@wishlist, @item)
      assert_response :not_found
    end

    patch wishlist_item_url(@wishlist, @item), params: { item: { name: "Hacked" } }
    assert_response :not_found

    assert_equal "LEGO Botanical set", @item.reload.name
  end

  test "another user can't move your item into their own wishlist" do
    sign_in_as users(:two)
    theirs = wishlists(:other_christmas)

    patch wishlist_item_url(theirs, @item), params: { item: { name: "Mine now" } }

    assert_response :not_found
    assert_equal @wishlist, @item.reload.wishlist
  end
end
