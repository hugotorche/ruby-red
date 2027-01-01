require "test_helper"

class GuideTest < ActiveSupport::TestCase
  test "a lodging gets a slug from its name" do
    guide = users(:one).guides.create!(name: "Lake House", country: "CH", city: "Morges", welcome_note: "Welcome in")
    assert_equal "lake-house", guide.slug
    assert_equal "CH", guide.country
    assert_operator guide.share_token.length, :>=, 20
  end

  test "two lodgings with the same name get different slugs" do
    users(:one).guides.create!(name: "Lake House", country: "CH", city: "Morges")
    other = users(:one).guides.create!(name: "Lake House", country: "CH", city: "Morges")
    assert_equal "lake-house-2", other.slug
  end

  test "blank practical fields stay empty" do
    guide = users(:one).guides.create!(name: "Lake House", country: "CH", city: "Morges", wifi: "  ", arrival: "Keys in the box")
    assert_nil guide.wifi
    assert_equal "Keys in the box", guide.arrival
    assert guide.practical_info?
  end

  test "a lodging lists the owner's town places for the same town" do
    guide = users(:one).guides.create!(name: "Lake House", country: "CH", city: "Morges")
    Geocoder::Lookup::Test.add_stub(
      "Boulangerie Oberson, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )
    bakery = users(:one).map_points.create!(name: "Boulangerie Oberson", country: "CH", city: "Morges", kind: "eat")
    assert_equal [ bakery.id ], guide.town_places.map(&:id)
    assert_equal [ bakery.id ], guide.importable_town_places.map(&:id)

    bakery.import_copy_for(guide)
    assert_empty guide.importable_town_places
    assert_equal [ bakery.id ], guide.town_places.map(&:id)
  end
end
