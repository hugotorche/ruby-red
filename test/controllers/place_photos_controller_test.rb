require "test_helper"

class PlacePhotosControllerTest < ActionDispatch::IntegrationTest
  setup do
    @place = map_points(:one)
    attach_photo!(@place)
  end

  test "a visitor sees a town photo" do
    get place_photo_path(@place)
    assert_response :success
    assert_equal "image/jpeg", response.media_type
    assert response.body.start_with?("\xFF\xD8\xFF".b)
  end

  test "a town page shows the photo" do
    get city_book_path("hugo", "tokyo")
    assert_response :success
    assert_select "img.place-photo[alt=?]", "Sushi Dai"
  end

  test "the owner can add a photo" do
    sign_in users(:one)
    patch map_point_url(@place), params: { map_point: { photo: jpeg_upload(color: [ 20, 90, 40 ]) } }
    assert_redirected_to city_book_path("hugo", "tokyo")
    assert @place.reload.photo?
    follow_redirect!
    assert_select "img.place-photo"
  end

  test "the owner can change a photo" do
    sign_in users(:one)
    previous = @place.place_photo.data
    patch map_point_url(@place), params: { map_point: { photo: jpeg_upload(color: [ 10, 20, 180 ]) } }
    assert_redirected_to city_book_path("hugo", "tokyo")
    assert_not_equal previous, @place.reload.place_photo.data
  end

  test "the owner can remove a photo" do
    sign_in users(:one)
    patch map_point_url(@place), params: { map_point: { remove_photo: "1" } }
    assert_redirected_to city_book_path("hugo", "tokyo")
    assert_not @place.reload.photo?
    assert_nil @place.place_photo
    get place_photo_path(@place)
    assert_response :not_found
  end

  test "someone else cannot add a photo" do
    sign_in users(:two)
    previous = @place.place_photo.data
    patch map_point_url(@place), params: { map_point: { photo: jpeg_upload(color: [ 1, 2, 3 ]) } }
    assert_redirected_to book_path("lisa")
    assert_equal previous, @place.reload.place_photo.data
  end

  test "someone else cannot remove a photo" do
    sign_in users(:two)
    patch map_point_url(@place), params: { map_point: { remove_photo: "1" } }
    assert_redirected_to book_path("lisa")
    assert @place.reload.photo?
  end

  test "a guest cannot add a photo" do
    patch map_point_url(@place), params: { map_point: { photo: jpeg_upload } }
    assert_redirected_to new_user_session_path
    assert @place.reload.photo?
  end

  test "a bad file stays on the form" do
    sign_in users(:one)
    patch map_point_url(@place), params: {
      map_point: { photo: uploaded_photo("nope", filename: "notes.txt", type: "text/plain") }
    }
    assert_response :unprocessable_entity
    assert_select ".errors", text: /JPEG, PNG, or WebP/
  end

  test "the add form offers an optional photo" do
    sign_in users(:one)
    get new_map_point_url, params: { map_point: { city: "Tokyo", country: "JP", kind: "eat" } }
    assert_response :success
    assert_select "input#map_point_photo[type=file]"
    assert_select "p.hint", text: /Optional/
  end

  test "saving a shared place copies the photo" do
    sign_in users(:two)
    post save_map_point_url(@place)
    copy = users(:two).map_points.find_by!(name: "Sushi Dai")
    assert copy.photo?
    assert_equal @place.place_photo.data, copy.place_photo.data

    get city_book_path("lisa", "tokyo")
    assert_select "img.place-photo[alt=?]", "Sushi Dai"
  end

  test "a lodging photo stays behind the secret link" do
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
      guide: guide
    )
    attach_photo!(bakery)

    get place_photo_path(bakery)
    assert_response :not_found

    get place_photo_path(bakery, token: "not-the-real-token-value")
    assert_response :not_found

    get place_photo_path(bakery, token: guide.share_token)
    assert_response :success
    assert_equal "noindex, nofollow", response.headers["X-Robots-Tag"]

    get guide_book_path("hugo", guide.slug, guide.share_token)
    assert_select "img.place-photo[alt=?]", "Boulangerie Oberson"
    assert_select "img.place-photo[src=?]", place_photo_path(bakery, v: bakery.reload.photo_updated_at.to_i, token: guide.share_token)
  end

  test "the owner can see a lodging photo without the token" do
    guide = users(:one).guides.create!(name: "Lake House", country: "CH", city: "Morges")
    Geocoder::Lookup::Test.add_stub(
      "Coop, Morges, Switzerland",
      [ { "coordinates" => [ 46.51, 6.50 ] } ]
    )
    coop = users(:one).map_points.create!(name: "Coop", country: "CH", city: "Morges", kind: "groceries", guide: guide)
    attach_photo!(coop)

    sign_in users(:one)
    get place_photo_path(coop)
    assert_response :success
  end
end
