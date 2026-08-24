module Admin
  class SettingsController < BaseController
    def show
      @settings = WeddingSetting::ALLOWED_KEYS.index_with { |key| WeddingSetting.get(key) }
    end

    def update
      submitted = params.fetch(:settings, {}).permit(*WeddingSetting::ALLOWED_KEYS)
      submitted.each { |key, value| WeddingSetting.set(key, value) }

      redirect_to admin_settings_path, notice: "Invitación actualizada."
    end
  end
end
