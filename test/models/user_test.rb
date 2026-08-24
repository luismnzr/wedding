require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "register_guest builds a guest with a password nobody needs to know" do
    guest = User.register_guest(first_name: "María", last_name: "González", email: "maria@example.com")

    assert guest.save
    assert guest.guest?
    assert guest.encrypted_password.present?
  end

  test "register_guest downcases and strips the email" do
    guest = User.register_guest(first_name: "María", last_name: "González", email: "  Maria@Example.COM ")
    guest.save!

    assert_equal "maria@example.com", guest.email
  end

  test "register_guest returns the existing record for a known email" do
    existing = create_guest(email: "maria@example.com", first_name: "María")

    found = User.register_guest(first_name: "Mari", last_name: "González", email: "maria@example.com")

    assert_equal existing.id, found.id
    assert_equal "Mari", found.first_name
  end

  test "register_guest never rewrites an existing password" do
    existing = create_guest(email: "maria@example.com")
    original_digest = existing.encrypted_password

    found = User.register_guest(first_name: "María", last_name: "González", email: "maria@example.com")
    found.save!

    assert_equal original_digest, found.reload.encrypted_password
  end

  test "register_guest does not downgrade an admin to a guest" do
    admin = create_admin(email: "novios@example.com")

    found = User.register_guest(first_name: "Ana", last_name: "y Luis", email: "novios@example.com")
    found.save!

    assert found.admin?, "an admin answering their own invitation must stay an admin"
    assert_equal admin.id, found.id
  end

  test "requires a first and last name" do
    guest = User.new(email: "sin@example.com", password: "password123")

    assert_not guest.valid?
    assert guest.errors[:first_name].any?
    assert guest.errors[:last_name].any?
  end

  test "normalizes the phone to digits and a leading plus" do
    guest = create_guest(phone: "+52 (55) 1234-5678")

    assert_equal "+525512345678", guest.phone
  end

  test "destroying a guest destroys their answer" do
    rsvp = create_rsvp

    assert_difference "Rsvp.count", -1 do
      rsvp.user.destroy
    end
  end
end
