require "test_helper"

class WishlistsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @wishlist = wishlists(:birthday)
    sign_in_as users(:one)
  end

  # signed out

  test "signed-out visitors are sent to sign in" do
    sign_out

    get wishlists_url

    assert_redirected_to new_session_url
  end

  test "after signing in, visitors land on the page they asked for" do
    sign_out
    get wishlist_url(@wishlist)

    post session_url, params: { email_address: users(:one).email_address, password: "password" }

    assert_redirected_to wishlist_url(@wishlist)
  end

  # index

  test "index lists wishlists" do
    get wishlists_url

    assert_response :success
    assert_select "h3", "Birthday"
    assert_select "h3", "Christmas"
  end

  test "index only shows the signed-in user's wishlists" do
    get wishlists_url

    assert_select ".card", 2
    assert_no_match wishlists(:other_christmas).description, response.body
  end

  # show

  test "show displays the wishlist" do
    get wishlist_url(@wishlist)

    assert_response :success
    assert_select "h1", @wishlist.name
  end

  test "show lists the items with their size and shop" do
    get wishlist_url(wishlists(:christmas))

    assert_select ".card h3", "LEGO Botanical set"
    assert_select ".card-meta", "Size Large · lego.com"
  end

  test "show returns 404 for another user's wishlist" do
    get wishlist_url(wishlists(:other_christmas))

    assert_response :not_found
  end

  test "show returns 404 for an unknown id" do
    get wishlist_url(id: "00000000-0000-0000-0000-000000000000")

    assert_response :not_found
  end

  # new / create

  test "new renders the form" do
    get new_wishlist_url

    assert_response :success
    assert_select "form"
  end

  test "create saves the wishlist and redirects to it" do
    assert_difference("Wishlist.count", 1) do
      post wishlists_url, params: { wishlist: { name: "Anniversary", description: "Ideas" } }
    end

    wishlist = Wishlist.find_by!(name: "Anniversary")
    assert_equal users(:one), wishlist.user
    assert_redirected_to wishlist_url(wishlist)
  end

  test "create ignores a user_id in the params" do
    post wishlists_url, params: { wishlist: { name: "Sneaky", user_id: users(:two).id } }

    assert_equal users(:one), Wishlist.find_by!(name: "Sneaky").user
  end

  test "create allows a name another user already has" do
    sign_in_as users(:two)

    assert_difference("Wishlist.count", 1) do
      post wishlists_url, params: { wishlist: { name: "Birthday" } }
    end
  end

  test "create with a blank name re-renders the form" do
    assert_no_difference("Wishlist.count") do
      post wishlists_url, params: { wishlist: { name: "" } }
    end

    assert_response :unprocessable_content
    assert_select "small", "Name can't be blank"
  end

  test "create with a duplicate name re-renders the form" do
    assert_no_difference("Wishlist.count") do
      post wishlists_url, params: { wishlist: { name: wishlists(:christmas).name } }
    end

    assert_response :unprocessable_content
    assert_select "small", "Name has already been taken"
  end

  # edit / update

  test "edit renders the form" do
    get edit_wishlist_url(@wishlist)

    assert_response :success
    assert_select "form"
  end

  test "update changes the wishlist and redirects to it" do
    patch wishlist_url(@wishlist), params: { wishlist: { name: "Birthday 2027" } }

    assert_redirected_to wishlist_url(@wishlist)
    assert_response :see_other
    assert_equal "Birthday 2027", @wishlist.reload.name
  end

  test "update with a duplicate name re-renders the form" do
    patch wishlist_url(@wishlist), params: { wishlist: { name: wishlists(:christmas).name } }

    assert_response :unprocessable_content
    assert_equal "Birthday", @wishlist.reload.name
  end

  test "edit returns 404 for another user's wishlist" do
    get edit_wishlist_url(wishlists(:other_christmas))

    assert_response :not_found
  end

  test "the other user only sees their own wishlists too" do
    sign_in_as users(:two)

    get wishlists_url

    assert_select ".card", 1
    assert_select "h3", { text: "Birthday", count: 0 }
  end

  test "update can't change another user's wishlist" do
    other = wishlists(:other_christmas)

    patch wishlist_url(other), params: { wishlist: { name: "Hacked" } }

    assert_response :not_found
    assert_equal "Christmas", other.reload.name
  end

  # destroy

  test "destroy deletes the wishlist and redirects to the index" do
    assert_difference("Wishlist.count", -1) do
      delete wishlist_url(@wishlist)
    end

    assert_redirected_to wishlists_url
    assert_response :see_other
  end

  test "destroy can't delete another user's wishlist" do
    assert_no_difference("Wishlist.count") do
      delete wishlist_url(wishlists(:other_christmas))
    end

    assert_response :not_found
  end
end
