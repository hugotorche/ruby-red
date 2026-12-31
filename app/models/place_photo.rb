class PlacePhoto < ApplicationRecord
  belongs_to :map_point

  validates :data, presence: true
  validates :content_type, inclusion: { in: %w[image/jpeg] }
  validates :byte_size, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: PlacePhotoProcessor::MAX_STORED_BYTES }
end
