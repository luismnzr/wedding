require "test_helper"

class RsvpTest < ActiveSupport::TestCase
  test "attending must be answered either way" do
    rsvp = Rsvp.new(user: create_guest, party_size: 1)

    assert_not rsvp.valid?
    assert rsvp.errors[:attending].any?
  end

  test "a decline is valid and brings nobody" do
    rsvp = Rsvp.new(user: create_guest, attending: false, party_size: 4)

    assert rsvp.valid?
    assert_equal 0, rsvp.party_size
    assert_equal 0, rsvp.companions
  end

  test "party size must be at least one when attending" do
    rsvp = Rsvp.new(user: create_guest, attending: true, party_size: 0)

    assert_not rsvp.valid?
    assert rsvp.errors[:party_size].any?
  end

  test "party size is capped so a typo cannot book the whole venue" do
    rsvp = Rsvp.new(user: create_guest, attending: true, party_size: Rsvp::MAX_PARTY_SIZE + 1)

    assert_not rsvp.valid?
    assert rsvp.errors[:party_size].any?
  end

  test "companions excludes the guest themselves" do
    assert_equal 2, create_rsvp(party_size: 3).companions
    assert_equal 0, create_rsvp(user: create_guest(email: "solo@example.com"), party_size: 1).companions
  end

  test "responded_at is stamped automatically" do
    assert_not_nil create_rsvp.responded_at
  end

  test "total_attendees sums the parties that said yes only" do
    create_rsvp(user: create_guest(email: "a@example.com"), attending: true, party_size: 2)
    create_rsvp(user: create_guest(email: "b@example.com"), attending: true, party_size: 3)
    create_rsvp(user: create_guest(email: "c@example.com"), attending: false)

    assert_equal 5, Rsvp.total_attendees
  end

  test "a guest can only hold one answer" do
    guest = create_guest
    create_rsvp(user: guest)

    assert_raises(ActiveRecord::RecordNotUnique) do
      Rsvp.new(user: guest, attending: true, party_size: 1, responded_at: Time.current).save(validate: false)
    end
  end
end
