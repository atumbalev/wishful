require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "new renders the sign-up form" do
    get new_registration_path

    assert_response :success
    assert_select "form[action=?]", registration_path
  end

  test "create makes a user, signs them in and redirects home" do
    assert_difference [ "User.count", "Session.count" ], 1 do
      post registration_path, params: { user: {
        email_address: "New@Example.com", password: "password123", password_confirmation: "password123"
      } }
    end

    assert_redirected_to root_path
    assert cookies[:session_id]
    assert User.exists?(email_address: "new@example.com"), "email should be stored lowercased"

    get wishlists_path
    assert_response :success
  end

  test "create with an email that's already taken re-renders the form" do
    assert_no_difference "User.count" do
      post registration_path, params: { user: {
        email_address: users(:one).email_address.upcase, password: "password123", password_confirmation: "password123"
      } }
    end

    assert_response :unprocessable_content
    assert_select "small", "Email address has already been taken"
  end

  test "create with a short password re-renders the form" do
    assert_no_difference "User.count" do
      post registration_path, params: { user: {
        email_address: "new@example.com", password: "short", password_confirmation: "short"
      } }
    end

    assert_response :unprocessable_content
    assert_select "small", "Password is too short (minimum is 8 characters)"
  end

  test "create with passwords that don't match re-renders the form" do
    assert_no_difference "User.count" do
      post registration_path, params: { user: {
        email_address: "new@example.com", password: "password123", password_confirmation: "password456"
      } }
    end

    assert_response :unprocessable_content
    assert_select "small", "Password confirmation doesn't match Password"
  end

  test "a failed sign-up doesn't sign anyone in" do
    post registration_path, params: { user: { email_address: "bob", password: "short", password_confirmation: "short" } }

    assert_nil cookies[:session_id]
  end
end
