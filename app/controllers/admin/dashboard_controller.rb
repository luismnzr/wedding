module Admin
  class DashboardController < BaseController
    def show
      @confirmed = Rsvp.attending.count
      @declined = Rsvp.declined.count
      @total_attendees = Rsvp.total_attendees
      @latest = Rsvp.includes(:user).recent_first.limit(8)
      @with_dietary_notes = Rsvp.attending.where.not(dietary_notes: [ nil, "" ]).count
    end
  end
end
