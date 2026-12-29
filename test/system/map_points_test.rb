require "application_system_test_case"

class MapPointsTest < ApplicationSystemTestCase
  test "a shared city page shows the place" do
    visit "/@hugo/tokyo"
    assert_selector "h1", text: "Tokyo"
    assert_text "Sushi Dai"
    assert_button "Save"
  end

  test "a visitor saves a shared place after signing in" do
    visit "/@hugo/tokyo"
    click_button "Save"
    assert_text "Then this place is saved."
    fill_in "Email", with: "lisa@example.com"
    fill_in "Password", with: "password123"
    click_button "Sign in"
    assert_selector "h1", text: "Tokyo"
    assert_text "Sushi Dai"
    assert_text "From hugo"
    assert_link "hugo"
  end

  test "the owner moves a place down" do
    Geocoder::Lookup::Test.add_stub(
      "Afuri, Tokyo, Japan",
      [ { "coordinates" => [ 35.68, 139.76 ] } ]
    )
    users(:one).map_points.create!(name: "Afuri", country: "JP", city: "Tokyo", kind: "eat", short_description: "Yuzu ramen")

    visit new_user_session_path
    fill_in "Email", with: "hugo@example.com"
    fill_in "Password", with: "password123"
    click_button "Sign in"
    assert_text "Tokyo"
    visit "/@hugo/tokyo"
    assert_selector "h2", text: "Sushi Dai"
    find("button[aria-label='Move Sushi Dai down']").send_keys(:enter)
    assert_text "Moved."
    names = all(".place h2").map(&:text)
    assert_equal [ "Afuri", "Sushi Dai" ], names
  end

  test "the owner opens the place form" do
    visit new_user_session_path
    fill_in "Email", with: "hugo@example.com"
    fill_in "Password", with: "password123"
    click_button "Sign in"
    assert_text "Add a place"
    assert_text "Tokyo"

    visit new_map_point_path
    assert_text "Place name"
    assert_text "Eat"
    assert_button "Save place"
  end
end
