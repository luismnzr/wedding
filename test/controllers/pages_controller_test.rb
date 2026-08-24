require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "the invitation renders with the RSVP form" do
    WeddingSetting.set("rsvp_deadline", "")

    get root_path

    assert_response :success
    assert_select "form[action=?]", rsvp_path
  end

  test "the form is replaced by a notice once the deadline has passed" do
    WeddingSetting.set("rsvp_deadline", 1.day.ago.to_date.to_s)

    get root_path

    assert_response :success
    assert_select "form[action=?]", rsvp_path, count: 0
  end
end
