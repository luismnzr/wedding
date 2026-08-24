module ApplicationHelper
  def page_title(title)
    content_for(:title) { title }
    content_for(:page_title) { title }
  end

  def pagy_nav_tag(pagy)
    pagy.series_nav.html_safe
  end

  # Nil-safe localized date/time formatting (l raises on nil)
  def ldate(value, format)
    l(value, format: format) if value.present?
  end

  # "Sábado 12 de julio de 2026" — the invitation's headline date.
  def wedding_date_long
    date = WeddingSetting.wedding_date
    return nil if date.blank?

    l(date.to_date, format: :long).capitalize
  end

  def rsvp_status_badge(rsvp)
    if rsvp.nil?
      render Ui::BadgeComponent.new(text: "Sin responder", variant: :outline)
    elsif rsvp.attending?
      render Ui::BadgeComponent.new(text: "Confirmado", variant: :success)
    else
      render Ui::BadgeComponent.new(text: "No asiste", variant: :secondary)
    end
  end
end
