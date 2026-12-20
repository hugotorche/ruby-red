require "test_helper"

class PasswordsControllerTest < ActionDispatch::IntegrationTest
  test "the reset form opens" do
    get new_user_password_path
    assert_response :success
    assert_select "h1", "Reset your password"
  end

  test "a known email gets reset instructions in test" do
    post user_password_path, params: { user: { email: users(:one).email } }
    assert_redirected_to new_user_session_path
    assert_equal "You will receive an email with instructions on how to reset your password in a few minutes.", flash[:notice]
  end
end
