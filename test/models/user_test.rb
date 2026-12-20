require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "a handle is lowercase letters and numbers" do
    user = User.new(email: "new@example.com", password: "password123", handle: "Mina")
    assert user.valid?, user.errors.full_messages.to_sentence
    assert_equal "mina", user.handle
  end

  test "a handle rejects spaces" do
    user = User.new(email: "new@example.com", password: "password123", handle: "hu go")
    assert_not user.valid?
  end
end
