class Guide < ApplicationRecord
  PRACTICAL_FIELDS = %i[arrival wifi parking house_rules].freeze

  belongs_to :user
  has_many :map_points, dependent: :destroy

  validates :name, presence: true, length: { maximum: 80 }
  validates :welcome_note, length: { maximum: 160 }
  validates :country, presence: true
  validates :city, inclusion: { in: ->(record) { record.cities }, message: "is not a town we know. Check the spelling." }
  validates :city, presence: { if: ->(record) { record.cities.present? } }
  validates :slug, presence: true, uniqueness: { scope: :user_id }
  validates :share_token, presence: true, uniqueness: true
  validates :arrival, :wifi, :parking, :house_rules, length: { maximum: 400 }

  before_validation :normalize_country
  before_validation :assign_slug, on: :create
  before_validation :assign_share_token, on: :create
  before_validation :blank_practical_fields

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

  def practical_info?
    PRACTICAL_FIELDS.any? { |field| public_send(field).present? }
  end

  def record_guest_visit
    self.class.increment_counter(:visit_count, id)
  end

  def places_in_order
    MapPoint.for_guide(self)
  end

  def town_places
    MapPoint.for_town(user, city_slug).select { |point| point.country == country }
  end

  def imported_from_ids
    map_points.where.not(imported_from_id: nil).pluck(:imported_from_id)
  end

  def importable_town_places
    imported = imported_from_ids
    town_places.reject { |place| imported.include?(place.id) }
  end

  def share_token_matches?(token)
    given = token.to_s
    expected = share_token.to_s
    given.bytesize == expected.bytesize && ActiveSupport::SecurityUtils.secure_compare(given, expected)
  end

  private

  def normalize_country
    code = resolved_country_code
    self.country = code if code.present?
  end

  def assign_share_token
    self.share_token = SecureRandom.urlsafe_base64(18) if share_token.blank?
  end

  def assign_slug
    return if user.blank?

    base = name.to_s.parameterize.presence || "lodging"
    candidate = base
    n = 2
    while user.guides.where.not(id: id).exists?(slug: candidate)
      candidate = "#{base}-#{n}"
      n += 1
    end
    self.slug = candidate
  end

  def blank_practical_fields
    PRACTICAL_FIELDS.each do |field|
      value = public_send(field)
      public_send("#{field}=", value.to_s.strip.presence)
    end
    self.welcome_note = welcome_note.to_s.strip.presence
  end

  def resolved_country_code
    return if country.blank?
    return country if countries[country].present?

    countries.key(country)
  end
end
