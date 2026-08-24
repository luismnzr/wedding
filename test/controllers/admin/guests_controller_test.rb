require "test_helper"

class Admin::GuestsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = create_admin
    @guest = create_guest(email: "maria@example.com")
    @rsvp = create_rsvp(user: @guest, attending: true, party_size: 3)
  end

  test "anonymous visitors are sent to sign in" do
    get admin_guests_path

    assert_redirected_to new_user_session_path
  end

  test "a guest cannot reach the guest list" do
    sign_in @guest

    get admin_guests_path

    assert_redirected_to root_path
  end

  test "the admin sees the guest list" do
    sign_in @admin

    get admin_guests_path

    assert_response :success
    assert_select "td", text: /María/
  end

  test "the list can be searched by name or email" do
    sign_in @admin
    create_guest(email: "carlos@example.com", first_name: "Carlos", last_name: "Ruiz")

    get admin_guests_path(q: "carlos")

    assert_response :success
    assert_select "td", text: /Carlos/
    assert_select "td", { text: /María/, count: 0 }
  end

  test "the list can be filtered by answer" do
    sign_in @admin
    declined = create_guest(email: "carlos@example.com", first_name: "Carlos", last_name: "Ruiz")
    create_rsvp(user: declined, attending: false)
    create_guest(email: "sin@example.com", first_name: "Sin", last_name: "Responder")

    get admin_guests_path(status: "attending")
    assert_select "td", text: /María/
    assert_select "td", { text: /Carlos/, count: 0 }

    get admin_guests_path(status: "declined")
    assert_select "td", text: /Carlos/

    get admin_guests_path(status: "pending")
    assert_select "td", text: /Sin/
  end

  test "the admin can open and edit a guest" do
    sign_in @admin

    get admin_guest_path(@guest)
    assert_response :success

    get edit_admin_guest_path(@guest)
    assert_response :success
  end

  test "the admin can correct a guest and their answer" do
    sign_in @admin

    patch admin_guest_path(@guest), params: {
      user: {
        first_name: "Mari", last_name: "González", email: "maria@example.com",
        rsvp: { attending: "true", party_size: "5", dietary_notes: "Sin gluten", message: "" }
      }
    }

    assert_redirected_to admin_guest_path(@guest)
    assert_equal "Mari", @guest.reload.first_name
    assert_equal 5, @rsvp.reload.party_size
    assert_equal "Sin gluten", @rsvp.dietary_notes
  end

  test "an invalid edit is rejected" do
    sign_in @admin

    patch admin_guest_path(@guest), params: {
      user: { first_name: "", last_name: "González", email: "maria@example.com" }
    }

    assert_response :unprocessable_entity
    assert_equal "María", @guest.reload.first_name
  end

  test "the admin can remove a guest" do
    sign_in @admin

    assert_difference "User.guests.count", -1 do
      delete admin_guest_path(@guest)
    end

    assert_redirected_to admin_guests_path
  end

  test "the guest list exports as CSV" do
    sign_in @admin

    get export_admin_guests_path(format: :csv)

    assert_response :success
    assert_equal "text/csv", response.media_type
    assert_match "María", response.body
    assert_match "Confirmado", response.body
  end
end
