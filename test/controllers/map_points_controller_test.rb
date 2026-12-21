require "test_helper"

class MapPointsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @map_point = map_points(:one)
  end

  test "the old list opens the book" do
    sign_in users(:one)
    get map_points_url
    assert_redirected_to book_path("hugo")
  end

  test "a guest cannot open the form" do
    get new_map_point_url
    assert_redirected_to new_user_session_path
  end

  test "the add form opens for a city" do
    sign_in users(:one)
    get new_map_point_url, params: { map_point: { city: "Laruns", country: "FR", kind: "eat" } }
    assert_response :success
    assert_select "h1", "Add a place"
    assert_select "p.town", text: /Laruns/
    assert_select "select#map_point_city", count: 0
    assert_select "option", count: 0
  end

  test "a new town is typed, not picked from every city" do
    sign_in users(:one)
    get new_map_point_url
    assert_response :success
    assert_select "input#map_point_city"
    assert_select "select#map_point_city", count: 0
  end

  test "an unknown town stays on the form" do
    sign_in users(:one)
    Geocoder::Lookup::Test.add_stub(
      "Cafe, NotARealTownZZ, Switzerland",
      []
    )

    assert_no_difference("MapPoint.count") do
      post map_points_url, params: {
        map_point: { name: "Cafe", country: "CH", city: "NotARealTownZZ", kind: "eat" }
      }
    end

    assert_response :unprocessable_entity
    assert_select "input#map_point_city"
  end

  test "the owner adds a place in a city" do
    sign_in users(:one)
    Geocoder::Lookup::Test.add_stub(
      "TeamLab, Tokyo, Japan",
      [ { "coordinates" => [ 35.6, 139.7 ] } ]
    )

    assert_difference("MapPoint.count") do
      post map_points_url, params: {
        map_point: { name: "TeamLab", country: "JP", city: "Tokyo", kind: "see", short_description: "Book ahead" }
      }
    end

    assert_redirected_to city_book_path("hugo", "tokyo")
    follow_redirect!
    assert_select "h2", "TeamLab"
  end

  test "a place page opens its city" do
    get map_point_url(@map_point)
    assert_redirected_to city_book_path("hugo", "tokyo")
  end

  test "someone else cannot edit a place" do
    sign_in users(:two)
    get edit_map_point_url(@map_point)
    assert_redirected_to book_path("lisa")
  end

  test "the owner updates the note" do
    sign_in users(:one)
    patch map_point_url(@map_point), params: { map_point: { short_description: "Go at opening" } }
    assert_redirected_to city_book_path("hugo", "tokyo")
    assert_equal "Go at opening", @map_point.reload.short_description
  end

  test "the owner marks a place still there" do
    sign_in users(:one)
    @map_point.update_columns(confirmed_at: 100.days.ago)
    post confirm_map_point_url(@map_point)
    assert_redirected_to city_book_path("hugo", "tokyo")
    assert_operator @map_point.reload.confirmed_at, :>, 1.minute.ago
  end

  test "a stale place asks for a check" do
    sign_in users(:one)
    @map_point.update_columns(confirmed_at: 100.days.ago)
    get city_book_path("hugo", "tokyo")
    assert_select "p.check", "Worth a check."
  end

  test "someone else cannot mark a place" do
    sign_in users(:two)
    confirmed = @map_point.confirmed_at
    post confirm_map_point_url(@map_point)
    assert_redirected_to book_path("lisa")
    assert_equal confirmed.to_i, @map_point.reload.confirmed_at.to_i
  end

  test "the owner removes a place" do
    sign_in users(:one)
    assert_difference("MapPoint.count", -1) do
      delete map_point_url(@map_point)
    end
    assert_redirected_to book_path("hugo")
  end
end
