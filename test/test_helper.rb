ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    parallelize(workers: :number_of_processors)

    def create_guest(email: "invitada@example.com", **attrs)
      User.create!(
        {
          first_name: "María",
          last_name: "González",
          email: email,
          role: :guest,
          password: Devise.friendly_token(32)
        }.merge(attrs)
      )
    end

    def create_admin(email: "novios@example.com")
      User.create!(
        first_name: "Ana",
        last_name: "y Luis",
        email: email,
        role: :admin,
        password: "password123"
      )
    end

    def create_rsvp(user: nil, attending: true, party_size: 2, **attrs)
      Rsvp.create!(
        { user: user || create_guest, attending: attending, party_size: party_size }.merge(attrs)
      )
    end
  end
end

class ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
end
