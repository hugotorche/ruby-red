class User < ApplicationRecord
  HANDLE_FORMAT = /\A[a-z0-9]{2,20}\z/

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :map_points, dependent: :destroy

  before_validation :normalize_handle

  validates :handle, presence: true,
                     uniqueness: { case_sensitive: false },
                     format: { with: HANDLE_FORMAT, message: "uses lowercase letters and numbers, 2 to 20 characters" }

  private

  def normalize_handle
    self.handle = handle.to_s.downcase.strip
  end
end
