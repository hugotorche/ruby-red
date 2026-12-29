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
end
