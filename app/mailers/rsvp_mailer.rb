class RsvpMailer < ApplicationMailer
  def confirmation(rsvp)
    @rsvp = rsvp
    @guest = rsvp.user
    subject = rsvp.attending? ? "¡Confirmamos tu asistencia!" : "Recibimos tu respuesta"

    mail to: @guest.email, subject: "#{subject} — #{WeddingSetting.couple_names}"
  end
end
