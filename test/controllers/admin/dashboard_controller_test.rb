require "test_helper"

class Admin::DashboardControllerTest < ActionDispatch::IntegrationTest
  test "a guest cannot reach the dashboard" do
    sign_in create_guest

    get admin_dashboard_path

    assert_redirected_to root_path
  end

  test "the dashboard counts answers and total attendees" do
    sign_in create_admin
    create_rsvp(user: create_guest(email: "a@example.com"), attending: true, party_size: 2)
    create_rsvp(user: create_guest(email: "b@example.com"), attending: true, party_size: 3)
    create_rsvp(user: create_guest(email: "c@example.com"), attending: false)

    get admin_dashboard_path

    assert_response :success
    assert_equal 2, assigns(:confirmed)
    assert_equal 1, assigns(:declined)
    assert_equal 5, assigns(:total_attendees)
  end
end
