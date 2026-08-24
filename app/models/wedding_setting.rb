# Everything the couple can change about their invitation without touching code:
# names, date, venue, times. Key/value pairs, edited from /admin/settings.
class WeddingSetting < ApplicationRecord
  validates :key, presence: true, uniqueness: true

  DEFAULTS = {
    "partner_one" => "Ana",
    "partner_two" => "Luis",
    "wedding_date" => "",
    "ceremony_time" => "17:00",
    "ceremony_venue" => "",
    "ceremony_address" => "",
    "reception_time" => "19:00",
    "reception_venue" => "",
    "reception_address" => "",
    "maps_url" => "",
    "dress_code" => "Formal",
    "rsvp_deadline" => "",
    "contact_email" => "",
    "contact_phone" => "",
    "invitation_message" => "Nos casamos y queremos celebrarlo contigo."
  }.freeze

  ALLOWED_KEYS = DEFAULTS.keys.freeze

  # Read straight through: the table holds a dozen rows and Rails' per-request
  # query cache dedupes repeats, so there is nothing here worth caching across
  # requests (and nothing to invalidate across web processes).
  #
  # A saved row wins even when it is blank — the defaults seed a fresh instance,
  # they are not a floor. Clearing the dress code means "don't show one", and
  # falling back would put a placeholder name back on the couple's invitation.
  def self.get(key)
    setting = find_by(key: key)
    return setting.value.to_s if setting

    DEFAULTS[key.to_s]
  end

  def self.set(key, value)
    unless ALLOWED_KEYS.include?(key.to_s)
      Rails.logger.warn "Rejected unknown wedding setting key: #{key}"
      return
    end

    find_or_initialize_by(key: key).update!(value: value.to_s)
  end

  def self.couple_names
    [ get("partner_one"), get("partner_two") ].reject(&:blank?).join(" & ")
  end

  # Parsed in the app's configured zone so the countdown and the printed date
  # agree with what the couple typed into the admin form.
  def self.wedding_date
    raw = get("wedding_date")
    return nil if raw.blank?

    date = Date.strptime(raw, "%Y-%m-%d")
    Time.zone.parse("#{date.iso8601} #{get('ceremony_time').presence || '00:00'}")
  rescue Date::Error, ArgumentError
    nil
  end

  def self.rsvp_deadline
    raw = get("rsvp_deadline")
    return nil if raw.blank?

    Date.strptime(raw, "%Y-%m-%d")
  rescue Date::Error
    nil
  end

  # RSVPs close at the end of the deadline day; no deadline means always open.
  def self.rsvp_open?
    deadline = rsvp_deadline
    deadline.nil? || Date.current <= deadline
  end
end
