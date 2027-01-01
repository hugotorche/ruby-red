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

  test "a town place copies into a lodging guide as its own place" do
    guide = users(:one).guides.create!(name: "Lake House", country: "CH", city: "Morges")
    Geocoder::Lookup::Test.add_stub(
      "Boulangerie Oberson, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )
    bakery = users(:one).map_points.create!(
      name: "Boulangerie Oberson",
      country: "CH",
      city: "Morges",
      kind: "eat",
      short_description: "Still warm at eight"
    )
    attach_photo!(bakery)

    copy = bakery.import_copy_for(guide)
    assert copy.persisted?, copy.errors.full_messages.to_sentence
    assert_equal guide.id, copy.guide_id
    assert_equal bakery.id, copy.imported_from_id
    assert_nil copy.source_place_id
    assert_equal "eat", copy.kind
    assert_equal "Still warm at eight", copy.short_description
    assert_in_delta 46.51, copy.latitude.to_f, 0.001
    assert copy.photo?
    assert_equal bakery.place_photo.data, copy.place_photo.data
    assert_equal bakery, bakery.import_copy_for(guide).imported_from
    assert_equal copy.id, bakery.import_copy_for(guide).id
  end

  test "town categories map onto lodging categories" do
    assert_equal "eat", MapPoint.guide_kind_for("eat")
    assert_equal "sights", MapPoint.guide_kind_for("see")
    assert_equal "sights", MapPoint.guide_kind_for("sleep")
  end

  test "editing a lodging copy does not change the town place" do
    guide = users(:one).guides.create!(name: "Lake House", country: "CH", city: "Morges")
    Geocoder::Lookup::Test.add_stub(
      "Hotel du Lac, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )
    hotel = users(:one).map_points.create!(
      name: "Hotel du Lac",
      country: "CH",
      city: "Morges",
      kind: "sleep",
      short_description: "Ask for a lake room"
    )

    copy = hotel.import_copy_for(guide)
    assert_equal "sights", copy.kind
    copy.update!(kind: "eat", short_description: "Breakfast downstairs")
    hotel.reload
    assert_equal "sleep", hotel.kind
    assert_equal "Ask for a lake room", hotel.short_description

    hotel.update!(short_description: "Closed on Mondays")
    assert_equal "Breakfast downstairs", copy.reload.short_description
  end

  test "a lodging copy goes to the end of the guide" do
    guide = users(:one).guides.create!(name: "Lake House", country: "CH", city: "Morges")
    Geocoder::Lookup::Test.add_stub(
      "Coop, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )
    Geocoder::Lookup::Test.add_stub(
      "Boulangerie Oberson, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )
    users(:one).map_points.create!(name: "Coop", country: "CH", city: "Morges", kind: "groceries", guide: guide)
    bakery = users(:one).map_points.create!(name: "Boulangerie Oberson", country: "CH", city: "Morges", kind: "eat")

    copy = bakery.import_copy_for(guide)
    assert_equal 2, copy.position
  end

  test "someone else's town place cannot be copied into a lodging" do
    guide = users(:one).guides.create!(name: "Lake House", country: "CH", city: "Morges")
    Geocoder::Lookup::Test.add_stub(
      "Cafe, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )
    cafe = users(:two).map_points.create!(name: "Cafe", country: "CH", city: "Morges", kind: "eat")

    assert_nil cafe.import_copy_for(guide)
    assert_equal 0, guide.map_points.count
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
