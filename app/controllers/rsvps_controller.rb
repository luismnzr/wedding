class RsvpsController < ApplicationController
  # Registers the guest and stores their answer in one public POST. Re-submitting
  # with the same email updates the existing answer instead of failing on the
  # unique index — guests change their minds, and making them sign in to do it
  # would defeat the point of a link-and-done invitation.
  def create
    return reject_late_rsvp unless WeddingSetting.rsvp_open?

    @guest = User.register_guest(guest_params)
    @rsvp = (@guest.persisted? && @guest.rsvp) || Rsvp.new
    @rsvp.assign_attributes(rsvp_params)
    @rsvp.user = @guest
    @rsvp.responded_at = Time.current

    if save_guest_and_answer
      RsvpMailer.confirmation(@rsvp).deliver_later
      redirect_to rsvp_thanks_path(attending: @rsvp.attending)
    else
      render_form_errors
    end
  end

  def thanks
    @attending = params[:attending] != "false"
  end

  private

  # Both records or neither: a rejected answer must not leave a half-registered
  # guest sitting in the list with nothing to show for it.
  def save_guest_and_answer
    saved = false

    ActiveRecord::Base.transaction do
      saved = @guest.save && @rsvp.save
      raise ActiveRecord::Rollback unless saved
    end

    saved
  end

  def reject_late_rsvp
    redirect_to root_path(anchor: "rsvp"),
                alert: "La fecha límite para confirmar ya pasó. Escríbenos directamente y lo resolvemos."
  end

  def render_form_errors
    @rsvp.validate
    @form_errors = @guest.errors.full_messages + @rsvp.errors.full_messages
    @rsvp_open = true
    flash.now[:alert] = "Revisa los datos del formulario."
    render "pages/home", status: :unprocessable_entity
  end

  def guest_params
    params.require(:rsvp).permit(:first_name, :last_name, :email, :phone).to_h.symbolize_keys
  end

  def rsvp_params
    params.require(:rsvp).permit(:attending, :party_size, :dietary_notes, :message)
  end
end
