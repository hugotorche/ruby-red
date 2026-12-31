require "marcel"
require "vips"

class PlacePhotoProcessor
  MAX_UPLOAD_BYTES = 8.megabytes
  MAX_STORED_BYTES = 800.kilobytes
  MAX_EDGE = 1200
  JPEG_QUALITY = 82
  ALLOWED_TYPES = %w[image/jpeg image/png image/webp].freeze

  class InvalidPhoto < StandardError; end

  def self.process(uploaded)
    new(uploaded).process
  end

  def initialize(uploaded)
    @uploaded = uploaded
  end

  def process
    data = read_upload
    raise InvalidPhoto, "That photo is empty." if data.blank?
    raise InvalidPhoto, "That photo is larger than 8 MB." if data.bytesize > MAX_UPLOAD_BYTES
    raise InvalidPhoto, "Choose a JPEG, PNG, or WebP photo." unless allowed_type?(data)

    jpeg = compress(data)
    raise InvalidPhoto, "That photo could not be made small enough." if jpeg.bytesize > MAX_STORED_BYTES

    { data: jpeg, content_type: "image/jpeg", byte_size: jpeg.bytesize }
  rescue Vips::Error
    raise InvalidPhoto, "That photo could not be read."
  end

  private

  def read_upload
    if @uploaded.respond_to?(:read)
      data = @uploaded.read
      @uploaded.rewind if @uploaded.respond_to?(:rewind)
      data.to_s
    else
      @uploaded.to_s
    end
  end

  def allowed_type?(data)
    declared = @uploaded.respond_to?(:content_type) ? @uploaded.content_type.to_s : nil
    filename = @uploaded.respond_to?(:original_filename) ? @uploaded.original_filename.to_s : nil
    detected = Marcel::MimeType.for(StringIO.new(data), name: filename, declared_type: declared)
    ALLOWED_TYPES.include?(detected) && magic_matches?(data, detected)
  end

  def magic_matches?(data, type)
    case type
    when "image/jpeg"
      data.start_with?("\xFF\xD8\xFF".b)
    when "image/png"
      data.start_with?("\x89PNG\r\n\x1A\n".b)
    when "image/webp"
      data.bytesize >= 12 && data.start_with?("RIFF".b) && data.byteslice(8, 4) == "WEBP".b
    else
      false
    end
  end

  def compress(data)
    image = Vips::Image.new_from_buffer(data, "", access: :sequential)
    image = image.autorot
    longest = [ image.width, image.height ].max
    image = image.resize(MAX_EDGE.to_f / longest) if longest > MAX_EDGE
    image = image.flatten(background: [ 255, 253, 248 ]) if image.has_alpha?

    quality = JPEG_QUALITY
    jpeg = image.write_to_buffer(".jpg", Q: quality, strip: true, interlace: false)
    while jpeg.bytesize > MAX_STORED_BYTES && quality > 55
      quality -= 10
      jpeg = image.write_to_buffer(".jpg", Q: quality, strip: true, interlace: false)
    end
    jpeg
  end
end
