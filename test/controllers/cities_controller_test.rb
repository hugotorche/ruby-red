require "test_helper"

class CitiesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @sushi = map_points(:one)
    @ramen = create_tokyo_place("Afuri", kind: "eat", note: "Yuzu ramen")
    @park = create_tokyo_place("Shinjuku Gyoen", kind: "see", note: "Go in the morning")
  end

  test "a town page lists places in the saved order" do
    @sushi.update_columns(position: 2)
    @ramen.update_columns(position: 3)
    @park.update_columns(position: 1)

    get city_book_path("hugo", "tokyo")
    assert_response :success
    assert_equal [ "Shinjuku Gyoen", "Sushi Dai", "Afuri" ], css_select("h2").map(&:text)
  end

  test "the owner sees reorder controls" do
    sign_in users(:one)
    get city_book_path("hugo", "tokyo")
    assert_select "button.order-handle", count: 3
    assert_select "button[aria-label='Move Sushi Dai up'][disabled]"
    assert_select "button[aria-label='Move Shinjuku Gyoen down'][disabled]"
    assert_select "button[aria-label='Move Afuri up']"
    assert_select "button[aria-label='Move Afuri down']"
    assert_select "button", { count: 0, text: "Move" }
    assert_select "button", { count: 0, text: "Up" }
    assert_select "button", { count: 0, text: "Down" }
  end

  test "a visitor sees the owner order and no reorder controls" do
    @sushi.update_columns(position: 3)
    @ramen.update_columns(position: 1)
    @park.update_columns(position: 2)

    get city_book_path("hugo", "tokyo")
    assert_equal [ "Afuri", "Shinjuku Gyoen", "Sushi Dai" ], css_select("h2").map(&:text)
    assert_select "button.order-handle", count: 0
    assert_select "button[aria-label^='Move ']", count: 0
    assert_select "button", "Save"
  end

  test "the owner reorders a town" do
    sign_in users(:one)
    patch city_order_path("hugo", "tokyo"), params: { place_ids: [ @park.id, @sushi.id, @ramen.id ] }
    assert_response :see_other
    assert_redirected_to city_book_path("hugo", "tokyo")
    follow_redirect!
    assert_equal [ "Shinjuku Gyoen", "Sushi Dai", "Afuri" ], css_select("h2").map(&:text)
    assert_equal [ 1, 2, 3 ], [ @park, @sushi, @ramen ].map { |place| place.reload.position }
  end

  test "the owner moves a place down" do
    sign_in users(:one)
    post move_map_point_path(@sushi, direction: "down")
    assert_response :see_other
    assert_redirected_to city_book_path("hugo", "tokyo", anchor: "place-#{@sushi.id}")
    assert_operator @sushi.reload.position, :>, @ramen.reload.position
  end

  test "a visitor cannot reorder a town" do
    sign_in users(:two)
    original = town_ids_in_order
    patch city_order_path("hugo", "tokyo"), params: { place_ids: original.reverse }
    assert_redirected_to book_path("lisa")
    assert_equal original, town_ids_in_order
  end

  test "a guest cannot reorder a town" do
    original = town_ids_in_order
    patch city_order_path("hugo", "tokyo"), params: { place_ids: original.reverse }
    assert_redirected_to new_user_session_path
    assert_equal original, town_ids_in_order
  end

  test "someone else cannot move a place" do
    sign_in users(:two)
    original = @sushi.position
    post move_map_point_path(@sushi, direction: "down")
    assert_redirected_to book_path("lisa")
    assert_equal original, @sushi.reload.position
  end

  test "a broken order is rejected" do
    sign_in users(:one)
    original = town_ids_in_order
    patch city_order_path("hugo", "tokyo"), params: { place_ids: [ @sushi.id, @ramen.id ] }
    assert_redirected_to city_book_path("hugo", "tokyo")
    follow_redirect!
    assert_select "p.flash", "That order could not be saved."
    assert_equal original, town_ids_in_order
  end

  test "another town's place cannot be slipped into the order" do
    sign_in users(:one)
    original = town_ids_in_order
    patch city_order_path("hugo", "tokyo"), params: { place_ids: [ @sushi.id, @ramen.id, map_points(:two).id ] }
    assert_redirected_to city_book_path("hugo", "tokyo")
    assert_equal original, town_ids_in_order
    assert_equal 1, map_points(:two).reload.position
  end

  private

  def create_tokyo_place(name, kind:, note:)
    Geocoder::Lookup::Test.add_stub(
      "#{name}, Tokyo, Japan",
      [ { "coordinates" => [ 35.68, 139.76 ] } ]
    )
    users(:one).map_points.create!(
      name: name,
      country: "JP",
      city: "Tokyo",
      kind: kind,
      short_description: note
    )
  end

  def town_ids_in_order
    MapPoint.for_town(users(:one), "tokyo").map(&:id)
  end
end
