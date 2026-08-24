class ApplicationMailer < ActionMailer::Base
  default from: -> { "#{WeddingSetting.couple_names} <#{from_address}>" }
  layout "mailer"

  helper :mailer

  private

  def from_address
    ENV.fetch("MAILER_FROM_ADDRESS", "hola@boda.test")
  end
end
