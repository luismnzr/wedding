Rails.application.routes.draw do
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  # Devise — sign-in only. Guests are created by the RSVP form, so there is no
  # public sign-up page; the couple's admin account is created by db/seeds.rb.
  devise_for :users, skip: [ :registrations ], path: "", path_names: {
    sign_in: "login",
    sign_out: "logout",
    password: "password"
  }

  # The invitation itself.
  root "pages#home"

  # RSVP — one public POST that registers the guest and records their answer.
  resource :rsvp, only: [ :create ], path: "confirmar"
  get "confirmar/gracias", to: "rsvps#thanks", as: :rsvp_thanks

  namespace :admin do
    get "/", to: "dashboard#show", as: :dashboard
    resources :guests, only: [ :index, :show, :edit, :update, :destroy ] do
      get :export, on: :collection
    end
    get "settings", to: "settings#show"
    patch "settings", to: "settings#update"
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # PWA
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
