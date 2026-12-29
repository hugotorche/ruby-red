class User < ApplicationRecord
  HANDLE_FORMAT = /\A[a-z0-9]{2,20}\z/

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :map_points, dependent: :destroy
  has_many :guides, dependent: :destroy
  has_many :sourced_map_points, class_name: "MapPoint", foreign_key: :source_user_id, dependent: :nullify

  def self.mail_delivery_enabled?
    !Rails.env.production? || ENV["SMTP_ADDRESS"].present?
  end

  def send_devise_notification(notification, *args)
    return unless self.class.mail_delivery_enabled?

    super
  end

  before_validation :normalize_handle

  validates :handle, presence: true,
                     uniqueness: { case_sensitive: false },
                     format: { with: HANDLE_FORMAT, message: "uses lowercase letters and numbers, 2 to 20 characters" }

  private

  def normalize_handle
    self.handle = handle.to_s.downcase.strip
  end
end
