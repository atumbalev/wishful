require "test_helper"

class SharesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @wishlist = wishlists(:christmas)
    sign_in_as users(:one)
  end

  # the owner

  test "create shares the wishlist and reopens the share dialog" do
    post wishlist_share_url(@wishlist)

    assert @wishlist.reload.shared?
    assert_redirected_to wishlist_url(@wishlist, share: "open")
  end

  test "create on a shared wishlist makes a new link and kills the old one" do
    @wishlist.share!
    old_token = @wishlist.share_token

    post wishlist_share_url(@wishlist)

    assert_not_equal old_token, @wishlist.reload.share_token
    get shared_wishlist_url(old_token)
    assert_response :not_found
  end

  test "destroy stops sharing" do
    @wishlist.share!

    delete wishlist_share_url(@wishlist)

    assert_not @wishlist.reload.shared?
    assert_redirected_to wishlist_url(@wishlist)
    assert_response :see_other
  end

  test "the owner can't pick their own token through the wishlist form" do
    patch wishlist_url(@wishlist), params: { wishlist: { name: @wishlist.name, share_token: "my-own-guessable-token" } }

    assert_nil @wishlist.reload.share_token
  end

  # signed out and other users

  test "signed-out visitors can't share a wishlist" do
    sign_out

    post wishlist_share_url(@wishlist)

    assert_redirected_to new_session_url
    assert_not @wishlist.reload.shared?
  end

  test "signed-out visitors can't stop sharing or reset a link, even with the link" do
    @wishlist.share!
    token = @wishlist.share_token
    sign_out

    delete wishlist_share_url(@wishlist)
    post wishlist_share_url(@wishlist)

    assert_equal token, @wishlist.reload.share_token
  end

  test "another user can't share, reset or unshare your wishlist" do
    @wishlist.share!
    token = @wishlist.share_token
    sign_in_as users(:two)

    post wishlist_share_url(@wishlist)
    assert_response :not_found

    delete wishlist_share_url(@wishlist)
    assert_response :not_found

    assert_equal token, @wishlist.reload.share_token
  end
end
