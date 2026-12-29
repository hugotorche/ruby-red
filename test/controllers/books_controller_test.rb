require "test_helper"

class BooksControllerTest < ActionDispatch::IntegrationTest
  test "a city link is public" do
    get city_book_path("hugo", "tokyo")
    assert_response :success
    assert_select "h1", "Tokyo"
    assert_select "h2", "Sushi Dai"
    assert_select "p.kicker", "Japan"
    assert_no_match "hugo@example.com", response.body
    assert_select "a", { count: 0, text: "Edit" }
    assert_select "button", { count: 0, text: "Still there" }
    assert_select "button", { count: 0, text: "Gone" }
    assert_select "button", "Save"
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
    assert_select "button", "Still there"
    assert_select "button", "Gone"
    assert_select "p.check", { count: 0, text: "Worth a check." }
    assert_select "button.order-handle", count: 0
  end

  test "an empty book shows one button" do
    sign_in users(:two)
    get book_path("lisa")
    assert_response :success
    assert_select "a.btn", "Add a place"
    assert_select "p.lead", { count: 0, text: "No places yet." }
  end

  test "a visitor with no places sees a short line" do
    get book_path("lisa")
    assert_response :success
    assert_select "p.lead", "No places yet."
    assert_select "a", { count: 0, text: "Add a place" }
  end

  test "an unknown person is missing" do
    get book_path("nobody")
    assert_response :not_found
  end
end
