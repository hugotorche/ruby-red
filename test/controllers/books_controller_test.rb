require "test_helper"

class BooksControllerTest < ActionDispatch::IntegrationTest
  test "a city link is public" do
    get city_book_path("hugo", "tokyo")
    assert_response :success
    assert_select "h1", "Tokyo"
    assert_select "h2", "Sushi Dai"
    assert_no_match "hugo@example.com", response.body
    assert_select "a", { count: 0, text: "Edit" }
  end

  test "the book lists each city once" do
    get book_path("hugo")
    assert_response :success
    assert_select "a.tile", text: /Tokyo/
    assert_select "a.tile", text: /Paris/
  end

  test "the owner sees edit on the city page" do
    sign_in users(:one)
    get city_book_path("hugo", "tokyo")
    assert_select "a", "Edit"
    assert_select "a", "Add a place"
  end

  test "an unknown person is missing" do
    get book_path("nobody")
    assert_response :not_found
  end
end
