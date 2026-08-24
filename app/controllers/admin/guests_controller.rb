require "csv"

module Admin
  class GuestsController < BaseController
    before_action :set_guest, only: [ :show, :edit, :update, :destroy ]

    def index
      scope = User.guests.includes(:rsvp)
      scope = scope.where(filter_sql, query: "%#{params[:q].downcase}%") if params[:q].present?
      scope = apply_status_filter(scope)

      @pagy, @guests = pagy(scope.by_name, limit: 25)
      @status = params[:status]
    end

    def show
    end

    def edit
    end

    def update
      if @guest.update(guest_params) && update_rsvp
        redirect_to admin_guest_path(@guest), notice: "Invitado actualizado."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @guest.destroy
      redirect_to admin_guests_path, notice: "Invitado eliminado."
    end

    def export
      guests = User.guests.includes(:rsvp).by_name
      send_data csv_for(guests),
                filename: "invitados-#{Date.current.iso8601}.csv",
                type: "text/csv"
    end

    private

    def set_guest
      @guest = User.guests.find(params[:id])
    end

    def filter_sql
      "LOWER(first_name) LIKE :query OR LOWER(last_name) LIKE :query OR LOWER(email) LIKE :query"
    end

    def apply_status_filter(scope)
      case params[:status]
      when "attending" then scope.joins(:rsvp).merge(Rsvp.attending)
      when "declined" then scope.joins(:rsvp).merge(Rsvp.declined)
      when "pending" then scope.where.missing(:rsvp)
      else scope
      end
    end

    def update_rsvp
      return true if @guest.rsvp.blank?

      @guest.rsvp.update(rsvp_params)
    end

    def guest_params
      params.require(:user).permit(:first_name, :last_name, :email, :phone)
    end

    def rsvp_params
      return {} unless params[:user][:rsvp].present?

      params[:user].require(:rsvp).permit(:attending, :party_size, :dietary_notes, :message)
    end

    def csv_for(guests)
      CSV.generate(headers: true) do |csv|
        csv << [ "Nombre", "Apellido", "Email", "Teléfono", "Asistencia", "Personas", "Restricciones", "Mensaje", "Respondió" ]

        guests.each do |guest|
          rsvp = guest.rsvp
          csv << [
            guest.first_name,
            guest.last_name,
            guest.email,
            guest.phone,
            rsvp.nil? ? "Sin responder" : (rsvp.attending? ? "Confirmado" : "No asiste"),
            rsvp&.party_size,
            rsvp&.dietary_notes,
            rsvp&.message,
            rsvp&.responded_at&.strftime("%Y-%m-%d %H:%M")
          ]
        end
      end
    end
  end
end
