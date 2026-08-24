require "test_helper"

class RsvpsControllerTest < ActionDispatch::IntegrationTest
  setup do
    WeddingSetting.set("rsvp_deadline", "")
  end

  def valid_params(overrides = {})
    {
      rsvp: {
        first_name: "María",
        last_name: "González",
        email: "maria@example.com",
        phone: "+525512345678",
        attending: "true",
        party_size: "2",
        dietary_notes: "Vegetariana",
        message: "¡Felicidades!"
      }.merge(overrides)
    }
  end

  test "an answer registers the sender as a guest" do
    assert_difference [ "User.count", "Rsvp.count" ], 1 do
      post rsvp_path, params: valid_params
    end

    guest = User.find_by(email: "maria@example.com")
    assert guest.guest?
    assert_equal "María González", guest.full_name
    assert_equal 2, guest.rsvp.party_size
    assert_equal "Vegetariana", guest.rsvp.dietary_notes
    assert_redirected_to rsvp_thanks_path(attending: true)
  end

  test "a decline is recorded and brings nobody" do
    post rsvp_path, params: valid_params(attending: "false", party_size: "4")

    rsvp = User.find_by(email: "maria@example.com").rsvp
    assert_not rsvp.attending?
    assert_equal 0, rsvp.party_size
    assert_redirected_to rsvp_thanks_path(attending: false)
  end

  test "answering again with the same email updates instead of duplicating" do
    post rsvp_path, params: valid_params

    assert_no_difference [ "User.count", "Rsvp.count" ] do
      post rsvp_path, params: valid_params(attending: "false")
    end

    assert_not User.find_by(email: "maria@example.com").rsvp.attending?
  end

  test "a rejected answer leaves no half-registered guest behind" do
    assert_no_difference [ "User.count", "Rsvp.count" ] do
      post rsvp_path, params: valid_params(party_size: "99")
    end

    assert_response :unprocessable_entity
  end

  test "a missing email is rejected" do
    assert_no_difference "User.count" do
      post rsvp_path, params: valid_params(email: "")
    end

    assert_response :unprocessable_entity
  end

  test "an answer sends the guest a confirmation" do
    assert_enqueued_emails 1 do
      post rsvp_path, params: valid_params
    end
  end

  test "answers are refused once the deadline has passed" do
    WeddingSetting.set("rsvp_deadline", 1.day.ago.to_date.to_s)

    assert_no_difference "User.count" do
      post rsvp_path, params: valid_params
    end

    assert_redirected_to root_path(anchor: "rsvp")
  end

  test "the thank-you page renders for both answers" do
    get rsvp_thanks_path(attending: true)
    assert_response :success

    get rsvp_thanks_path(attending: false)
    assert_response :success
  end
end
