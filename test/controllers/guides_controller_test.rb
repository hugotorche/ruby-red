require "test_helper"

class GuidesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @guide = users(:one).guides.create!(
      name: "Lake House",
      country: "CH",
      city: "Morges",
      welcome_note: "The keys are in the box by the door.",
      arrival: "Check-in from 16:00",
      wifi: "",
      parking: "One space behind the house",
      house_rules: ""
    )
    @bakery = create_guide_place("Boulangerie Oberson", kind: "eat", note: "Still warm at eight")
    @coop = create_guide_place("Coop", kind: "groceries", note: "Milk and bread")
  end

  test "a guest can open a lodging guide by the secret link" do
    get lodging_path
    assert_response :success
    assert_select "h1", "Lake House"
    assert_select "p.lead", text: /keys are in the box/
    assert_select "h2", "Boulangerie Oberson"
    assert_select "h2", "Coop"
    assert_select "p.kind", "Eat"
    assert_select "p.kind", "Groceries"
    assert_select ".fact-sheet"
    assert_select ".fact-label", text: "Arrival"
    assert_select ".fact-label", text: "Parking"
    assert_select ".fact-label", { count: 0, text: "Wifi" }
    assert_select ".fact-label", { count: 0, text: "House rules" }
    assert_select ".fact", count: 0
    assert_select "a.btn.ruby", "Maps"
    assert_select "button.quiet-save", "Save"
    assert_select "button.btn.ruby", { count: 0, text: "Save" }
    assert_select "button", "Copy link"
    assert_select "a", "Print QR"
    assert_select "p.visits", count: 0
    assert_no_match "guest visit", response.body
    assert_select "a", { count: 0, text: "Edit this guide" }
    assert_select "meta[name=robots][content=?]", "noindex, nofollow"
    assert_equal "noindex, nofollow", response.headers["X-Robots-Tag"]
  end

  test "a lodging link without the token is missing" do
    get "/@hugo/stay/lake-house"
    assert_response :not_found
    get guide_book_path("hugo", "lake-house", "not-the-real-token-value")
    assert_response :not_found
  end

  test "the town page stays separate from the lodging" do
    get city_book_path("hugo", "tokyo")
    assert_response :success
    assert_select "h1", "Tokyo"
    assert_select "h2", "Sushi Dai"
    assert_select "h2", { count: 0, text: "Boulangerie Oberson" }
    assert_select "button.btn.ruby", "Save"

    get city_book_path("hugo", "morges")
    assert_response :not_found
  end

  test "the owner sees guest visits and edit tools" do
    get lodging_path
    sign_in users(:one)
    get lodging_path
    assert_select "p.visits", "1 guest visit"
    assert_select "a", "Add a place"
    assert_select "a", "Edit this guide"
    assert_select "a", "Print QR"
    assert_select "a", "Edit"
    assert_select "button", "Still there"
    assert_select "a.text-link", "Maps"
    assert_select "a.btn", { count: 0, text: "Maps" }
    assert_select "button", { count: 0, text: "Save" }
  end

  test "the owner opening the guide does not count a visit" do
    sign_in users(:one)
    get lodging_path
    get lodging_path
    assert_equal 0, @guide.reload.visit_count
    assert_select "p.visits", "0 guest visits"
  end

  test "a guest visit is counted once per session and stores no address" do
    get lodging_path
    get lodging_path
    assert_equal 1, @guide.reload.visit_count
    assert_not Guide.column_names.include?("ip_address")
    assert_not Guide.column_names.include?("visitor_ip")
  end

  test "the printable qr page is public and stays out of search" do
    get lodging_print_path
    assert_response :success
    assert_select "h1", "Lake House"
    assert_select "img.qr"
    assert_select "p.example", text: %r{/@hugo/stay/lake-house/#{Regexp.escape(@guide.share_token)}}
    assert_select "meta[name=robots][content=?]", "noindex, nofollow"
    assert_equal 0, @guide.reload.visit_count
    assert_select "header.top"
    assert_select ".no-print"
  end

  test "the owner creates a lodging with a secret link" do
    sign_in users(:one)
    assert_difference("Guide.count") do
      post guides_path, params: {
        guide: { name: "Garden Flat", country: "CH", city: "Morges", welcome_note: "Come in" }
      }
    end
    guide = users(:one).guides.find_by!(slug: "garden-flat")
    assert guide.share_token.present?
    assert_operator guide.share_token.length, :>=, 20
    assert_redirected_to guide_book_path("hugo", "garden-flat", guide.share_token)
    follow_redirect!
    assert_select "h1", "Garden Flat"
    assert_select "p.hint", text: /Anyone with the link can see/
  end

  test "the owner updates practical info" do
    sign_in users(:one)
    patch guide_path(@guide), params: {
      guide: { name: "Lake House", welcome_note: "Welcome", wifi: "Lake / bluebird", arrival: "Check-in from 16:00", parking: "One space behind the house", house_rules: "No shoes" }
    }
    assert_redirected_to lodging_path
    @guide.reload
    assert_equal "Lake / bluebird", @guide.wifi
    assert_equal "No shoes", @guide.house_rules
  end

  test "someone else cannot edit a lodging" do
    sign_in users(:two)
    get edit_guide_path(@guide)
    assert_redirected_to book_path("lisa")
    patch guide_path(@guide), params: { guide: { welcome_note: "Hacked" } }
    assert_redirected_to book_path("lisa")
    assert_equal "The keys are in the box by the door.", @guide.reload.welcome_note
  end

  test "a guest cannot edit a lodging" do
    get edit_guide_path(@guide)
    assert_redirected_to new_user_session_path
  end

  test "the owner adds a lodging place" do
    sign_in users(:one)
    Geocoder::Lookup::Test.add_stub(
      "Morges station, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )

    assert_difference("MapPoint.count") do
      post map_points_path, params: {
        map_point: { name: "Morges station", kind: "transport", short_description: "Trains to Lausanne", guide_id: @guide.id, country: "CH", city: "Morges" }
      }
    end

    place = MapPoint.find_by!(name: "Morges station")
    assert_equal @guide.id, place.guide_id
    assert_equal "transport", place.kind
    assert_redirected_to lodging_path
  end

  test "a lodging place cannot use a town-only category" do
    sign_in users(:one)
    Geocoder::Lookup::Test.add_stub(
      "Hotel, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )

    assert_no_difference("MapPoint.count") do
      post map_points_path, params: {
        map_point: { name: "Hotel", kind: "sleep", guide_id: @guide.id, country: "CH", city: "Morges" }
      }
    end
    assert_response :unprocessable_entity
  end

  test "someone else cannot add a place to a lodging" do
    sign_in users(:two)
    Geocoder::Lookup::Test.add_stub(
      "Cafe, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )

    assert_no_difference("MapPoint.count") do
      post map_points_path, params: {
        map_point: { name: "Cafe", kind: "eat", guide_id: @guide.id, country: "CH", city: "Morges" }
      }
    end
    assert_response :unprocessable_entity
    assert_nil MapPoint.find_by(name: "Cafe")
  end

  test "the owner reorders lodging places" do
    sign_in users(:one)
    patch guide_order_path("hugo", "lake-house", @guide.share_token), params: { place_ids: [ @coop.id, @bakery.id ] }
    assert_redirected_to lodging_path
    follow_redirect!
    assert_equal [ "Coop", "Boulangerie Oberson" ], css_select("h2").map(&:text)
  end

  test "a visitor cannot reorder a lodging" do
    sign_in users(:two)
    patch guide_order_path("hugo", "lake-house", @guide.share_token), params: { place_ids: [ @coop.id, @bakery.id ] }
    assert_redirected_to book_path("lisa")
    assert_equal [ @bakery.id, @coop.id ], @guide.places_in_order.map(&:id)
  end

  test "a visitor saves a lodging place into the same town" do
    sign_in users(:two)
    assert_difference("MapPoint.count") do
      post save_map_point_path(@bakery)
    end
    copy = users(:two).map_points.find_by!(name: "Boulangerie Oberson")
    assert_nil copy.guide_id
    assert_equal "Morges", copy.city
    assert_equal "eat", copy.kind
    assert_redirected_to city_book_path("lisa", "morges")
    follow_redirect!
    assert_select "p.from", text: /From hugo/
    assert_select "a[href=?]", lodging_path
  end

  test "existing town categories stay valid" do
    place = map_points(:one)
    place.update_columns(kind: "see")
    assert_equal "see", place.reload.kind
    get city_book_path("hugo", "tokyo")
    assert_select "p.kind", "See"
  end

  test "the owner book lists a lodging beside the towns" do
    sign_in users(:one)
    get book_path("hugo")
    assert_select "a.tile", text: /Lake House/
    assert_select "a.tile[href=?]", lodging_path
    assert_select "a.tile", text: /Tokyo/
  end

  test "a visitor book does not list a lodging" do
    get book_path("hugo")
    assert_select "a.tile", text: /Tokyo/
    assert_select "a.tile", { count: 0, text: /Lake House/ }
  end

  private

  def lodging_path
    guide_book_path("hugo", @guide.slug, @guide.share_token)
  end

  def lodging_print_path
    guide_print_path("hugo", @guide.slug, @guide.share_token)
  end

  def create_guide_place(name, kind:, note:)
    Geocoder::Lookup::Test.add_stub(
      "#{name}, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )
    users(:one).map_points.create!(
      name: name,
      country: "CH",
      city: "Morges",
      kind: kind,
      short_description: note,
      guide: @guide
    )
  end
end
