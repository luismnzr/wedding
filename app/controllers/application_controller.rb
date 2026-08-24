class ApplicationController < ActionController::Base
  include Pagy::Method
  allow_browser versions: :modern

  private

  # The admin area is the couple's own guest list — only admins get in.
  def require_admin!
    authenticate_user!
    return if current_user.admin?

    redirect_to root_path, alert: "No tienes acceso a esta sección."
  end

  def after_sign_in_path_for(resource)
    resource.admin? ? admin_dashboard_path : root_path
  end
end
