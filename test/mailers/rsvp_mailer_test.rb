require "test_helper"

class RsvpMailerTest < ActionMailer::TestCase
  test "the confirmation greets the guest and names the couple" do
    WeddingSetting.set("partner_one", "Ana")
    WeddingSetting.set("partner_two", "Luis")
    rsvp = create_rsvp(user: create_guest(first_name: "María"), attending: true, party_size: 2)

    mail = RsvpMailer.confirmation(rsvp)

    assert_equal [ rsvp.user.email ], mail.to
    assert_match "Ana & Luis", mail.subject
    assert_match "María", mail.text_part.decoded
  end

  test "a decline gets its own wording" do
    rsvp = create_rsvp(attending: false)

    mail = RsvpMailer.confirmation(rsvp)

    assert_match "Recibimos tu respuesta", mail.subject
  end
end
