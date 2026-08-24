module MailerHelper
  def couple_names
    WeddingSetting.couple_names
  end

  def contact_email
    WeddingSetting.get("contact_email")
  end

  def contact_phone
    WeddingSetting.get("contact_phone")
  end

  def wedding_location
    WeddingSetting.get("reception_venue").presence || WeddingSetting.get("ceremony_venue")
  end
end
