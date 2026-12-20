require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "the front door explains the city book" do
    get root_url
    assert_response :success
    assert_select "h1", "Places you would send a friend."
  end

  test "a signed-in person lands on their cities" do
    sign_in users(:one)
    get root_url
    assert_redirected_to book_path("hugo")
  end
end
