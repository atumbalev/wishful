require "test_helper"

class UserTest < ActiveSupport::TestCase
  setup do
    @user = User.new(email_address: "new@example.com", password: "password123", password_confirmation: "password123")
  end

  test "is valid with an email and a password" do
    assert @user.valid?
  end

  # email

  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "requires an email" do
    @user.email_address = ""

    assert_not @user.valid?
    assert_includes @user.errors[:email_address], "can't be blank"
  end

  test "rejects a malformed email" do
    [ "bob", "bob@", "@example.com", "bob example.com" ].each do |email|
      @user.email_address = email
      assert_not @user.valid?, "expected #{email.inspect} to be invalid"
    end
  end

  test "email must be unique" do
    @user.email_address = users(:one).email_address

    assert_not @user.valid?
    assert_includes @user.errors[:email_address], "has already been taken"
  end

  test "email uniqueness ignores case because emails are normalized" do
    @user.email_address = users(:one).email_address.upcase

    assert_not @user.valid?
  end

  # password

  test "requires a password on create" do
    user = User.new(email_address: "new@example.com")

    assert_not user.valid?
    assert_includes user.errors[:password], "can't be blank"
  end

  test "password must be at least 8 characters" do
    @user.password = @user.password_confirmation = "a" * 7
    assert_not @user.valid?

    @user.password = @user.password_confirmation = "a" * 8
    assert @user.valid?
  end

  test "password confirmation must match" do
    @user.password_confirmation = "something-else"

    assert_not @user.valid?
    assert_includes @user.errors[:password_confirmation], "doesn't match Password"
  end

  test "an existing user can be saved without setting the password again" do
    user = users(:one)
    user.email_address = "changed@example.com"

    assert user.save
  end

  test "stores a bcrypt hash, never the password itself" do
    @user.save!

    assert_not_equal "password123", @user.password_digest
    assert @user.password_digest.start_with?("$2a$")
    assert @user.authenticate("password123")
    assert_not @user.authenticate("wrong-password")
  end

  # associations

  test "deleting a user deletes their sessions, wishlists and items" do
    user = users(:one)
    user.sessions.create!

    assert_difference -> { Session.count } => -1, -> { Wishlist.count } => -2, -> { Item.count } => -2 do
      user.destroy
    end
  end
end
