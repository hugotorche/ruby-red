ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "vips"

Geocoder.configure(lookup: :test, ip_lookup: :test)

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    def jpeg_bytes(width: 48, height: 32, color: [ 200, 40, 50 ])
      image = Vips::Image.black(width, height).new_from_image(color)
      image.write_to_buffer(".jpg")
    end

    def png_bytes(width: 48, height: 32)
      image = Vips::Image.black(width, height).new_from_image([ 40, 80, 160 ])
      image.write_to_buffer(".png")
    end

    def uploaded_photo(bytes, filename:, type:)
      file = Tempfile.new([ "place-photo", File.extname(filename) ])
      file.binmode
      file.write(bytes)
      file.flush
      file.rewind
      (@uploaded_photo_files ||= []) << file
      Rack::Test::UploadedFile.new(file.path, type, original_filename: filename)
    end

    def jpeg_upload(**options)
      uploaded_photo(jpeg_bytes(**options), filename: "place.jpg", type: "image/jpeg")
    end

    def attach_photo!(place, **options)
      processed = PlacePhotoProcessor.process(jpeg_upload(**options))
      place.store_processed_photo!(processed)
      place.reload
    end
  end
end

class ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
end
