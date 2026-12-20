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

  test "an unknown city is rejected" do
    Geocoder::Lookup::Test.add_stub(
      "Somewhere, Not A Real City, Japan",
      [ { "coordinates" => [ 0.0, 0.0 ] } ]
    )
    point = MapPoint.new(user: users(:one), name: "Somewhere", country: "JP", city: "Not A Real City", kind: "eat")
    assert_not point.valid?
  end
end
