class MapPoint < ApplicationRecord
  TOWN_KINDS = %w[eat sleep see].freeze
  GUIDE_KINDS = %w[eat groceries transport sights emergencies].freeze
  KINDS = (TOWN_KINDS + GUIDE_KINDS).uniq.freeze
  # Sleep has no lodging twin. A stay the host noted is a place in town worth
  # knowing, so it lands in Sights. The host can change the category afterwards.
  TOWN_TO_GUIDE_KIND = { "eat" => "eat", "sleep" => "sights", "see" => "sights" }.freeze
  STALE_AFTER = 90.days

  belongs_to :user
  belongs_to :guide, optional: true
  belongs_to :source_user, class_name: "User", optional: true
  belongs_to :imported_from, class_name: "MapPoint", optional: true
  has_one :place_photo, dependent: :destroy
  has_many :imported_copies, class_name: "MapPoint", foreign_key: :imported_from_id, dependent: :nullify

  attr_reader :photo_upload

  validates :name, presence: true, length: { maximum: 60 }
  validates :country, presence: true
  validates :city, inclusion: { in: ->(record) { record.cities }, message: "is not a town we know. Check the spelling." }
  validates :city, presence: { if: ->(record) { record.cities.present? } }
  validates :kind, inclusion: { in: KINDS }
  validates :short_description, length: { maximum: 80 }, if: :short_description_changed?
  validate :pin_was_found
  validate :kind_fits_the_list
  validate :guide_belongs_to_owner
  validate :imported_from_fits_the_guide
  validate :photo_is_usable, if: -> { photo_upload.present? }

  before_validation :normalize_country
  before_validation :copy_guide_town
  before_validation :assign_coordinates, if: :should_geocode?
  before_validation :stamp_confirmation, on: :create
  before_validation :assign_position, on: :create
  before_validation :reposition_if_town_changed, on: :update
  after_save :persist_photo_change

  def self.for_town(user, city_slug)
    user.map_points.includes(:source_user, :guide).where(guide_id: nil).where.not(city: nil)
        .select { |point| point.city_slug == city_slug }
        .sort_by { |point| [ point.position.to_i, point.id ] }
  end

  def self.guide_kind_for(town_kind)
    TOWN_TO_GUIDE_KIND[town_kind.to_s] || (GUIDE_KINDS.include?(town_kind.to_s) ? town_kind.to_s : "sights")
  end

  def self.for_guide(guide)
    guide.map_points.includes(:source_user, :guide).sort_by { |point| [ point.position.to_i, point.id ] }
  end

  def self.rewrite_order(places, place_ids, user)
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

  def self.rewrite_town_order(user, city_slug, place_ids)
    rewrite_order(for_town(user, city_slug), place_ids, user)
  end

  def self.rewrite_guide_order(guide, place_ids)
    rewrite_order(for_guide(guide), place_ids, guide.user)
  end

  def move_in_list(direction)
    siblings = guide_id.present? ? self.class.for_guide(guide) : self.class.for_town(user, city_slug)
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

  def move_in_town(direction)
    move_in_list(direction)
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

  def kind_choices
    if guide_id.present?
      GUIDE_KINDS
    else
      (TOWN_KINDS + [ kind ]).compact.uniq
    end
  end

  def maps_url
    return if latitude.blank? || longitude.blank?

    "https://www.google.com/maps/search/?api=1&query=#{latitude},#{longitude}"
  end

  def stale?
    confirmed_at.blank? || confirmed_at < STALE_AFTER.ago
  end

  def photo?
    photo_updated_at.present?
  end

  def photo=(uploaded)
    return if uploaded.blank? || uploaded.is_a?(String)

    @photo_upload = uploaded
  end

  def remove_photo=(value)
    @remove_photo = ActiveModel::Type::Boolean.new.cast(value)
  end

  def store_processed_photo!(processed)
    record = place_photo || build_place_photo
    record.update!(
      data: processed[:data],
      content_type: processed[:content_type],
      byte_size: processed[:byte_size]
    )
    update_columns(photo_updated_at: Time.current, updated_at: Time.current)
    association(:place_photo).reset
  end

  def clear_photo!
    place_photo&.destroy!
    update_columns(photo_updated_at: nil, updated_at: Time.current)
    association(:place_photo).reset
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

    other_user.map_points.where(guide_id: nil).find_by(source_place_id: origin_place_id) ||
      other_user.map_points.where(guide_id: nil, country: country, city: city).detect { |point| point.name.to_s.casecmp?(name.to_s) }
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
    copy_photo_onto(copy) if copy.persisted?
    copy
  rescue ActiveRecord::RecordNotUnique
    saved_copy_for(other_user)
  end

  def imported_copy_in(guide)
    return if guide.blank?

    guide.map_points.find_by(imported_from_id: id)
  end

  def import_copy_for(guide)
    return if guide.blank?
    return unless user_id == guide.user_id
    return if guide_id.present?
    return unless country == guide.country && city_slug == guide.city_slug

    existing = imported_copy_in(guide)
    return existing if existing

    copy = guide.user.map_points.build(
      name: name,
      kind: self.class.guide_kind_for(kind),
      country: country,
      city: city,
      short_description: short_description,
      latitude: latitude,
      longitude: longitude,
      imported_from_id: id,
      guide: guide
    )
    copy.save
    copy_photo_onto(copy) if copy.persisted?
    copy
  rescue ActiveRecord::RecordNotUnique
    imported_copy_in(guide)
  end

  def source_place
    return if source_place_id.blank?

    MapPoint.find_by(id: source_place_id)
  end

  def source_guide
    source_place&.guide
  end

  def source_town_alive?
    return false if source_user.blank?

    if source_guide
      true
    else
      source_user.map_points.where(guide_id: nil).any? { |point| point.city_slug == city_slug }
    end
  end

  def source_path_alive?
    source_town_alive?
  end

  private

  def stamp_confirmation
    self.confirmed_at ||= Time.current
  end

  def copy_guide_town
    return if guide.blank?

    self.country = guide.country
    self.city = guide.city
    self.user_id ||= guide.user_id
  end

  def assign_position
    return if user.blank? || city.blank?
    return if position.present? && position.positive?

    self.position = next_list_position
  end

  def reposition_if_town_changed
    return if guide_id.present?
    return unless city_changed? || country_changed?

    self.position = next_list_position
  end

  def next_list_position
    siblings = if guide_id.present?
      user.map_points.where(guide_id: guide_id).where.not(id: id)
    else
      user.map_points.where(guide_id: nil).where.not(id: id).select { |point| point.city_slug == city_slug }
    end
    (siblings.map { |point| point.position.to_i }.max || 0) + 1
  end

  def resolved_country_code
    return if country.blank?
    return country if countries[country].present?

    countries.key(country)
  end

  def should_geocode?
    return false if source_place_id.present? && latitude.present? && longitude.present?
    return false if imported_from_id.present? && latitude.present? && longitude.present?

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

  def kind_fits_the_list
    allowed = guide_id.present? ? GUIDE_KINDS : KINDS
    return if allowed.include?(kind)

    errors.add(:kind, "is not on this list")
  end

  def guide_belongs_to_owner
    return if guide.blank?
    return if user_id.blank? || guide.user_id == user_id

    errors.add(:guide, "is not yours")
  end

  def imported_from_fits_the_guide
    return if imported_from_id.blank?
    return if imported_from.blank?

    if guide.blank?
      errors.add(:imported_from, "belongs on a lodging guide")
    elsif imported_from.user_id != user_id || imported_from.guide_id.present?
      errors.add(:imported_from, "is not one of your town places")
    elsif imported_from.country != country || imported_from.city_slug != city_slug
      errors.add(:imported_from, "is not in this town")
    end
  end

  def photo_is_usable
    @processed_photo = PlacePhotoProcessor.process(photo_upload)
  rescue PlacePhotoProcessor::InvalidPhoto => error
    errors.add(:photo, error.message)
  end

  def persist_photo_change
    if @processed_photo
      store_processed_photo!(@processed_photo)
      @processed_photo = nil
      @photo_upload = nil
    elsif @remove_photo
      clear_photo!
      @remove_photo = false
    end
  end

  def copy_photo_onto(copy)
    source = place_photo
    return if source.blank?

    copy.store_processed_photo!(
      data: source.data,
      content_type: source.content_type,
      byte_size: source.byte_size
    )
  end
end
