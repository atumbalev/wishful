require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:one) }

  test "new renders the sign-in form" do
    get new_session_path

    assert_response :success
    assert_select "form[action=?]", session_path
  end

  test "create with valid credentials signs in and redirects home" do
    assert_difference -> { @user.sessions.count }, 1 do
      post session_path, params: { email_address: @user.email_address, password: "password" }
    end

    assert_redirected_to root_path
    assert cookies[:session_id]
  end

  test "create accepts the email in any case" do
    post session_path, params: { email_address: @user.email_address.upcase, password: "password" }

    assert_redirected_to root_path
  end

  test "create with a wrong password doesn't sign in" do
    assert_no_difference -> { Session.count } do
      post session_path, params: { email_address: @user.email_address, password: "wrong" }
    end

    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
  end

  test "create gives the same message for an unknown email as for a wrong password" do
    post session_path, params: { email_address: @user.email_address, password: "wrong" }
    wrong_password = flash[:alert]

    post session_path, params: { email_address: "nobody@example.com", password: "password" }

    assert_equal wrong_password, flash[:alert]
  end

  test "destroy signs out and deletes the session" do
    sign_in_as(@user)

    assert_difference -> { Session.count }, -1 do
      delete session_path
    end

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]

    get wishlists_path
    assert_redirected_to new_session_path
  end

  test "a deleted session's cookie no longer signs you in" do
    sign_in_as(@user)
    Session.destroy_all

    get wishlists_path

    assert_redirected_to new_session_path
  end

  test "destroy requires being signed in" do
    delete session_path

    assert_redirected_to new_session_path
  end

  # sessions belong to one user and one device

  test "signing out only deletes your own session, not another user's" do
    other_session = users(:two).sessions.create!
    sign_in_as(@user)

    delete session_path

    assert Session.exists?(other_session.id)
  end

  test "signing out on one device keeps your other devices signed in" do
    other_device = @user.sessions.create!
    sign_in_as(@user)

    delete session_path

    assert Session.exists?(other_device.id)
  end

  test "a forged, unsigned cookie with another user's session id is ignored" do
    victim_session = users(:two).sessions.create!
    cookies[:session_id] = victim_session.id # plain value, not signed with the app's secret

    get wishlists_path

    assert_redirected_to new_session_path
  end

  test "a tampered signed cookie is ignored" do
    sign_in_as(@user)
    cookies[:session_id] = cookies[:session_id].sub(/.\z/) { |c| c == "a" ? "b" : "a" }

    get wishlists_path

    assert_redirected_to new_session_path
  end

  test "a forged cookie can't be used to sign someone else out" do
    victim_session = users(:two).sessions.create!
    cookies[:session_id] = victim_session.id

    delete session_path

    assert_redirected_to new_session_path
    assert Session.exists?(victim_session.id)
  end
end
