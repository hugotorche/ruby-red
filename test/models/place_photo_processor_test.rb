require "test_helper"

class PlacePhotoProcessorTest < ActiveSupport::TestCase
  test "a jpeg is resized, compressed, and stripped of metadata" do
    original = File.binread(file_fixture("gps.jpg"))
    upload = uploaded_photo(original, filename: "cafe.jpg", type: "image/jpeg")

    processed = PlacePhotoProcessor.process(upload)

    assert_equal "image/jpeg", processed[:content_type]
    assert_operator processed[:byte_size], :<=, PlacePhotoProcessor::MAX_STORED_BYTES
    image = Vips::Image.new_from_buffer(processed[:data], "")
    assert_operator image.width, :<=, PlacePhotoProcessor::MAX_EDGE
    assert_operator image.height, :<=, PlacePhotoProcessor::MAX_EDGE
    assert_not gps_present?(processed[:data])
    assert gps_present?(original)
  end

  test "a large photo is shrunk to the long edge" do
    upload = jpeg_upload(width: 2400, height: 1600)
    processed = PlacePhotoProcessor.process(upload)
    image = Vips::Image.new_from_buffer(processed[:data], "")
    assert_equal 1200, [ image.width, image.height ].max
  end

  test "a png is accepted and stored as jpeg" do
    upload = uploaded_photo(png_bytes, filename: "lake.png", type: "image/png")
    processed = PlacePhotoProcessor.process(upload)
    assert_equal "image/jpeg", processed[:content_type]
    assert processed[:data].start_with?("\xFF\xD8\xFF".b)
  end

  test "a text file is rejected" do
    upload = uploaded_photo("not a photo", filename: "notes.jpg", type: "image/jpeg")
    error = assert_raises(PlacePhotoProcessor::InvalidPhoto) { PlacePhotoProcessor.process(upload) }
    assert_match(/JPEG, PNG, or WebP/, error.message)
  end

  test "an oversized upload is rejected" do
    bytes = "\xFF\xD8\xFF".b + ("a" * (PlacePhotoProcessor::MAX_UPLOAD_BYTES + 1))
    upload = uploaded_photo(bytes, filename: "huge.jpg", type: "image/jpeg")
    error = assert_raises(PlacePhotoProcessor::InvalidPhoto) { PlacePhotoProcessor.process(upload) }
    assert_match(/8 MB/, error.message)
  end

  private

  def gps_present?(bytes)
    image = Vips::Image.new_from_buffer(bytes, "")
    fields = image.get_fields
    fields.any? { |field| field.downcase.include?("gps") || field.downcase.include?("exif") }
  rescue Vips::Error
    false
  end
end
