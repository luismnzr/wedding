# One guest's answer to the invitation. Created (or updated) by the public RSVP
# form; `party_size` counts everyone that guest is bringing, themselves included.
class Rsvp < ApplicationRecord
  MAX_PARTY_SIZE = 10

  belongs_to :user

  validates :attending, inclusion: { in: [ true, false ] }
  validates :party_size,
            numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: MAX_PARTY_SIZE },
            if: :attending?
  validates :dietary_notes, length: { maximum: 500 }, allow_blank: true
  validates :message, length: { maximum: 1000 }, allow_blank: true

  before_validation :set_responded_at
  before_validation :clear_party_size_when_declining

  scope :attending, -> { where(attending: true) }
  scope :declined, -> { where(attending: false) }
  scope :recent_first, -> { order(responded_at: :desc) }

  # Total headcount that said yes — what the venue actually needs.
  def self.total_attendees
    attending.sum(:party_size)
  end

  def companions
    return 0 unless attending?
    [ party_size.to_i - 1, 0 ].max
  end

  private

  def set_responded_at
    self.responded_at ||= Time.current
  end

  # A "no" brings nobody, whatever the form happened to submit.
  def clear_party_size_when_declining
    self.party_size = 0 unless attending?
  end
end
