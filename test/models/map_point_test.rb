require "test_helper"

class MapPointTest < ActiveSupport::TestCase
  test "a clear name is placed in the city" do
    Geocoder::Lookup::Test.add_stub(
      "Sushi Dai, Tokyo, Japan",
      [ { "coordinates" => [ 35.66, 139.77 ] } ]
    )

    point = MapPoint.new(user: users(:one), name: "Sushi Dai", country: "JP", city: "Tokyo", kind: "eat")
    assert point.valid?, point.errors.full_messages.to_sentence
    assert_in_delta 35.66, point.latitude.to_f, 0.001
    assert_in_delta 139.77, point.longitude.to_f, 0.001
  end

  test "a visitor copy keeps the pin and the original author" do
    copy = map_points(:one).save_copy_for(users(:two))
    assert copy.persisted?, copy.errors.full_messages.to_sentence
    assert_equal users(:two).id, copy.user_id
    assert_equal map_points(:one).id, copy.source_place_id
    assert_equal users(:one).id, copy.source_user_id
    assert_in_delta 35.665, copy.latitude.to_f, 0.001
    assert_equal copy, map_points(:one).save_copy_for(users(:two))
  end

  test "a new place goes to the end of its town" do
    Geocoder::Lookup::Test.add_stub(
      "Afuri, Tokyo, Japan",
      [ { "coordinates" => [ 35.66, 139.77 ] } ]
    )

    point = MapPoint.create!(user: users(:one), name: "Afuri", country: "JP", city: "Tokyo", kind: "eat")
    assert_equal 2, point.position
    assert_equal 1, map_points(:one).reload.position
  end

  test "a saved copy goes to the end of the visitor town" do
    Geocoder::Lookup::Test.add_stub(
      "Cafe, Tokyo, Japan",
      [ { "coordinates" => [ 35.66, 139.77 ] } ]
    )
    users(:two).map_points.create!(name: "Cafe", country: "JP", city: "Tokyo", kind: "eat", latitude: 35.66, longitude: 139.77)

    copy = map_points(:one).save_copy_for(users(:two))
    assert copy.persisted?, copy.errors.full_messages.to_sentence
    assert_equal 2, copy.position
  end

  test "an unknown city is rejected" do
    Geocoder::Lookup::Test.add_stub(
      "Somewhere, Not A Real City, Japan",
      [ { "coordinates" => [ 0.0, 0.0 ] } ]
    )
    point = MapPoint.new(user: users(:one), name: "Somewhere", country: "JP", city: "Not A Real City", kind: "eat")
    assert_not point.valid?
  end
end
