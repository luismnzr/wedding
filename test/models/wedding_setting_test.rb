require "test_helper"

class WeddingSettingTest < ActiveSupport::TestCase
  test "get falls back to the default when unset" do
    assert_equal WeddingSetting::DEFAULTS["dress_code"], WeddingSetting.get("dress_code")
  end

  test "a saved blank value wins over the default" do
    WeddingSetting.set("dress_code", "")

    assert_equal "", WeddingSetting.get("dress_code"),
                 "clearing a field must mean 'hide it', not 'restore the placeholder'"
  end

  test "set stores a value and get reads it back" do
    WeddingSetting.set("dress_code", "Coctel")

    assert_equal "Coctel", WeddingSetting.get("dress_code")
  end

  test "set ignores keys that are not part of the invitation" do
    WeddingSetting.set("arbitrary_key", "value")

    assert_not WeddingSetting.exists?(key: "arbitrary_key")
  end

  test "couple_names joins both partners and skips a blank one" do
    WeddingSetting.set("partner_one", "Ana")
    WeddingSetting.set("partner_two", "Luis")
    assert_equal "Ana & Luis", WeddingSetting.couple_names

    WeddingSetting.set("partner_two", "")
    assert_equal "Ana", WeddingSetting.couple_names
  end

  test "wedding_date combines the date and ceremony time" do
    WeddingSetting.set("wedding_date", "2027-02-24")
    WeddingSetting.set("ceremony_time", "17:30")

    assert_equal Time.zone.parse("2027-02-24 17:30"), WeddingSetting.wedding_date
  end

  test "wedding_date is nil when unset or unparseable" do
    WeddingSetting.set("wedding_date", "")
    assert_nil WeddingSetting.wedding_date

    WeddingSetting.set("wedding_date", "no es una fecha")
    assert_nil WeddingSetting.wedding_date
  end

  test "rsvps stay open with no deadline and through the deadline day" do
    WeddingSetting.set("rsvp_deadline", "")
    assert WeddingSetting.rsvp_open?

    WeddingSetting.set("rsvp_deadline", Date.current.to_s)
    assert WeddingSetting.rsvp_open?, "the deadline day itself should still accept answers"

    WeddingSetting.set("rsvp_deadline", 1.day.ago.to_date.to_s)
    assert_not WeddingSetting.rsvp_open?
  end
end
