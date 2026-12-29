require "test_helper"

class SavesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @place = map_points(:one)
  end

  test "a visitor sees Save on a shared town page" do
    get city_book_path("hugo", "tokyo")
    assert_response :success
    assert_select "button", "Save"
    assert_select "a", { count: 0, text: "Saved" }
    assert_select "a", { count: 0, text: "Edit" }
  end

  test "the owner does not see Save" do
    sign_in users(:one)
    get city_book_path("hugo", "tokyo")
    assert_select "button", { count: 0, text: "Save" }
    assert_select "a", "Edit"
  end

  test "a signed-in visitor saves a place into the same town" do
    sign_in users(:two)

    assert_difference("MapPoint.count") do
      post save_map_point_url(@place)
    end

    copy = users(:two).map_points.find_by!(name: "Sushi Dai")
    assert_equal "Tokyo", copy.city
    assert_equal "JP", copy.country
    assert_equal "eat", copy.kind
    assert_equal "Worth the queue", copy.short_description
    assert_equal @place.id, copy.source_place_id
    assert_equal users(:one).id, copy.source_user_id
    assert_equal 1, copy.position
    assert_redirected_to city_book_path("lisa", "tokyo")
    follow_redirect!
    assert_select "h2", "Sushi Dai"
    assert_select "p.from", text: /From hugo/
    assert_select "a[href=?]", city_book_path("hugo", "tokyo")
    assert_select "a", "Edit"
  end

  test "saving the same place twice does not duplicate it" do
    sign_in users(:two)
    post save_map_point_url(@place)

    assert_no_difference("MapPoint.count") do
      post save_map_point_url(@place)
    end

    assert_redirected_to city_book_path("lisa", "tokyo")
    follow_redirect!
    assert_select "p.flash", "Already in your book."
  end

  test "a saved place shows Saved on the shared page" do
    sign_in users(:two)
    post save_map_point_url(@place)

    get city_book_path("hugo", "tokyo")
    assert_select "a", "Saved"
    assert_select "button", { count: 0, text: "Save" }
  end

  test "the original owner cannot edit the visitor copy" do
    sign_in users(:two)
    post save_map_point_url(@place)
    copy = users(:two).map_points.find_by!(name: "Sushi Dai")

    sign_in users(:one)
    get edit_map_point_url(copy)
    assert_redirected_to book_path("hugo")
    patch map_point_url(copy), params: { map_point: { short_description: "Changed" } }
    assert_redirected_to book_path("hugo")
    assert_equal "Worth the queue", copy.reload.short_description
  end

  test "a visitor cannot edit the original place" do
    sign_in users(:two)
    get edit_map_point_url(@place)
    assert_redirected_to book_path("lisa")
  end

  test "a guest is asked to sign in and the save finishes after" do
    post save_map_point_url(@place)
    assert_redirected_to new_user_session_path
    follow_redirect!
    assert_select "p.lead", "Then this place is saved."

    assert_difference("MapPoint.count") do
      post user_session_path, params: { user: { email: "lisa@example.com", password: "password123" } }
    end

    assert_redirected_to city_book_path("lisa", "tokyo")
    follow_redirect!
    assert_select "h2", "Sushi Dai"
    assert_select "p.from", text: /From hugo/
  end

  test "a guest can create an account and keep the place" do
    post save_map_point_url(@place)
    get new_user_registration_path
    assert_select "p.lead", "Then this place is saved."

    assert_difference([ "User.count", "MapPoint.count" ]) do
      post user_registration_path, params: {
        user: {
          handle: "marie",
          email: "marie@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    marie = User.find_by!(handle: "marie")
    copy = marie.map_points.find_by!(name: "Sushi Dai")
    assert_equal users(:one).id, copy.source_user_id
    assert_redirected_to city_book_path("marie", "tokyo")
  end

  test "saving a copy credits the original author" do
    sign_in users(:two)
    post save_map_point_url(@place)
    copy = users(:two).map_points.find_by!(name: "Sushi Dai")

    marie = User.create!(email: "marie@example.com", password: "password123", handle: "marie")
    sign_in marie

    assert_difference("MapPoint.count") do
      post save_map_point_url(copy)
    end

    saved = marie.map_points.find_by!(name: "Sushi Dai")
    assert_equal @place.id, saved.source_place_id
    assert_equal users(:one).id, saved.source_user_id
    follow_redirect!
    assert_select "p.from", text: /From hugo/
  end

  test "the owner saving their own place does not copy it" do
    sign_in users(:one)
    assert_no_difference("MapPoint.count") do
      post save_map_point_url(@place)
    end
    assert_redirected_to city_book_path("hugo", "tokyo")
  end
end
