class PagesController < ApplicationController
  # The invitation. Everything on it comes from WeddingSetting so the couple can
  # edit it from /admin/settings.
  def home
    @guest = User.new
    @rsvp = Rsvp.new(party_size: 1)
    @rsvp_open = WeddingSetting.rsvp_open?
  end
end
