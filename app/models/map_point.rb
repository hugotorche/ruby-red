class MapPoint < ApplicationRecord
  KINDS = %w[eat sleep see].freeze
  STALE_AFTER = 90.days

  belongs_to :user
  belongs_to :source_user, class_name: "User", optional: true

  validates :name, presence: true, length: { maximum: 60 }
  validates :country, presence: true
  validates :city, inclusion: { in: ->(record) { record.cities }, message: "is not a town we know. Check the spelling." }
  validates :city, presence: { if: ->(record) { record.cities.present? } }
  validates :kind, inclusion: { in: KINDS }
  validates :short_description, length: { maximum: 80 }, if: :short_description_changed?
  validate :pin_was_found

  before_validation :normalize_country
  before_validation :assign_coordinates, if: :should_geocode?
  before_validation :stamp_confirmation, on: :create
  before_validation :assign_position, on: :create
  before_validation :reposition_if_town_changed, on: :update

  def self.for_town(user, city_slug)
    user.map_points.includes(:source_user).where.not(city: nil)
        .select { |point| point.city_slug == city_slug }
        .sort_by { |point| [ point.position.to_i, point.id ] }
  end

  def self.rewrite_town_order(user, city_slug, place_ids)
    places = for_town(user, city_slug)
    ids = Array(place_ids).map(&:to_i)
    expected = places.map(&:id)
    return false if ids.empty? || ids.uniq.size != ids.size || ids.sort != expected.sort

    transaction do
      ids.each_with_index do |id, index|
        where(id: id, user_id: user.id).update_all(position: index + 1, updated_at: Time.current)
      end
    end
    true
  end

  def move_in_town(direction)
    siblings = self.class.for_town(user, city_slug)
    index = siblings.index { |point| point.id == id }
    return false if index.nil?

    swap_with = direction.to_s == "up" ? index - 1 : index + 1
    return false unless swap_with.between?(0, siblings.size - 1)

    other = siblings[swap_with]
    self.class.transaction do
      current_position = position
      update_columns(position: other.position, updated_at: Time.current)
      other.update_columns(position: current_position, updated_at: Time.current)
    end
    true
  end

  def normalize_country
    code = resolved_country_code
    self.country = code if code.present?
  end

  def countries
    CS.countries.with_indifferent_access
  end

  def cities
    code = resolved_country_code
    return [] if code.blank?

    states = CS.states(code)
    return [] if states.blank?

    states.keys.flat_map { |state| CS.cities(state, code) }.compact.sort
  end

  def country_label
    return if country.blank?

    countries[resolved_country_code] || country
  end

  def city_slug
    city.to_s.parameterize
  end

  def kind_label
    kind.to_s.capitalize
  end

  def stale?
    confirmed_at.blank? || confirmed_at < STALE_AFTER.ago
  end

  def origin_place_id
    source_place_id.presence || id
  end

  def origin_user_id
    source_user_id.presence || user_id
  end

  def saved_copy_for(other_user)
    return if other_user.blank?
    return self if user_id == other_user.id

    other_user.map_points.find_by(source_place_id: origin_place_id) ||
      other_user.map_points.where(country: country, city: city).detect { |point| point.name.to_s.casecmp?(name.to_s) }
  end

  def saved_by?(other_user)
    saved_copy_for(other_user).present?
  end

  def save_copy_for(other_user)
    return self if other_user.blank? || user_id == other_user.id

    existing = saved_copy_for(other_user)
    return existing if existing

    copy = other_user.map_points.build(
      name: name,
      kind: kind,
      country: country,
      city: city,
      short_description: short_description,
      latitude: latitude,
      longitude: longitude,
      source_place_id: origin_place_id,
      source_user_id: origin_user_id
    )
    copy.save
    copy
  rescue ActiveRecord::RecordNotUnique
    saved_copy_for(other_user)
  end

  def source_town_alive?
    return false if source_user.blank?

    source_user.map_points.any? { |point| point.city_slug == city_slug }
  end

  private

  def stamp_confirmation
    self.confirmed_at ||= Time.current
  end

  def assign_position
    return if user.blank? || city.blank?
    return if position.present? && position.positive?

    self.position = next_town_position
  end

  def reposition_if_town_changed
    return unless city_changed? || country_changed?

    self.position = next_town_position
  end

  def next_town_position
    siblings = user.map_points.where.not(id: id).select { |point| point.city_slug == city_slug }
    (siblings.map { |point| point.position.to_i }.max || 0) + 1
  end

  def resolved_country_code
    return if country.blank?
    return country if countries[country].present?

    countries.key(country)
  end

  def should_geocode?
    return false if source_place_id.present? && latitude.present? && longitude.present?

    name_changed? || city_changed? || country_changed? || latitude.blank? || longitude.blank?
  end

  def assign_coordinates
    result = Geocoder.search([ name, city, country_label ].compact_blank.join(", ")).first
    return unless result&.coordinates

    self.latitude = result.coordinates[0]
    self.longitude = result.coordinates[1]
  end

  def pin_was_found
    return if latitude.present? && longitude.present?

    errors.add(:name, "could not be found in that city. Try a clearer name.")
  end
end
