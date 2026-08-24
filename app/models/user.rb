# A person in the system. Guests are created by the public RSVP form — they
# never pick a password and never sign in; the record exists so the couple has
# a real guest list to work from. The couple signs in as an admin.
class User < ApplicationRecord
  devise :database_authenticatable, :recoverable, :rememberable, :validatable

  enum :role, { guest: 0, admin: 1 }

  has_one :rsvp, dependent: :destroy

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :phone, length: { maximum: 20 }, allow_blank: true

  before_validation :normalize_phone

  scope :guests, -> { where(role: :guest) }
  scope :admins, -> { where(role: :admin) }
  scope :by_name, -> { order(:first_name, :last_name) }

  # Guests are registered on their behalf, so there is no password field on the
  # RSVP form. We still store a random one to satisfy Devise's validations —
  # nobody knows it, and a guest who ever needs access can use "forgot password".
  def self.register_guest(attrs)
    guest = find_or_initialize_by(email: attrs[:email].to_s.strip.downcase)
    guest.assign_attributes(attrs.except(:email))
    guest.role = :guest if guest.new_record?
    guest.password = Devise.friendly_token(32) if guest.encrypted_password.blank?
    guest
  end

  def full_name
    "#{first_name} #{last_name}".strip
  end

  def initials
    "#{first_name.to_s.first}#{last_name.to_s.first}".upcase
  end

  private

  def normalize_phone
    return if phone.blank?
    self.phone = phone.gsub(/[^\d+]/, "")
  end
end
