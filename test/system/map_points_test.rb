require "application_system_test_case"

class MapPointsTest < ApplicationSystemTestCase
  test "a shared city page shows the place" do
    visit "/@hugo/tokyo"
    assert_selector "h1", text: "Tokyo"
    assert_text "Sushi Dai"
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
