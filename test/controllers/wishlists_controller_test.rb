require "test_helper"

class WishlistsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @wishlist = wishlists(:birthday)
  end

  # index

  test "index lists wishlists" do
    get wishlists_url

    assert_response :success
    assert_select "h3", "Birthday"
    assert_select "h3", "Christmas"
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

    assert_redirected_to wishlist_url(Wishlist.last)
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

  # destroy

  test "destroy deletes the wishlist and redirects to the index" do
    assert_difference("Wishlist.count", -1) do
      delete wishlist_url(@wishlist)
    end

    assert_redirected_to wishlists_url
    assert_response :see_other
  end
end
