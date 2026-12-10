Rails.application.routes.draw do
  # Render and Docker probe /up, which checks boot and never queries the database.
  get "up", to: "rails/health#show", as: :rails_health_check
  # /ready adds a database round trip. Keep it for a manual or infrequent check: a probe
  # every few seconds would keep Neon from sleeping (see DEPLOY.md).
  get "ready", to: "readiness#show", as: :readiness_check

  get "manifest", to: "rails/pwa#manifest", as: :pwa_manifest
  get "privacy", to: "pages#privacy"
  get "terms", to: "pages#terms"

  # Error pages are reached through config.exceptions_app.
  match "/404", to: "errors#not_found", via: :all
  match "/422", to: "errors#unprocessable", via: :all
  match "/500", to: "errors#internal_error", via: :all

  root "crops#index"

  get "/crops/:id/edit/variety_options", to: "crops#edit_variety_options", as: :edit_crop_variety_options, defaults: {format: :json}
  get "/beds/:bed_id/crops/new/variety_options", to: "beds/crops#new_variety_options", as: :new_bed_crop_variety_options, defaults: {format: :json}
  resources :growers, only: %i[index show new create edit update destroy] do
    resources :farms, only: %i[index new create], module: :growers
    resources :varieties, only: %i[index new create], module: :growers
    resources :memberships, only: %i[index new create], module: :growers
  end
  resources :memberships, only: %i[show edit update destroy]
  resources :farms, only: %i[index show edit update destroy] do
    resources :greenhouses, only: %i[index new create], module: :farms
  end
  resources :greenhouses, only: %i[show edit update destroy] do
    resources :beds, only: %i[index new create], module: :greenhouses
  end
  resources :beds, only: %i[show edit update destroy] do
    resources :crops, only: %i[index new create], module: :beds
  end
  resources :varieties, only: %i[index show edit update destroy] do
    resources :crops, only: %i[index], module: :varieties
  end
  resources :crops, only: %i[index show edit update destroy] do
    resources :forecasts, only: %i[index new create], module: :crops
    resources :harvests, only: %i[index new create], module: :crops
    resources :scans, only: %i[index new create], module: :crops
  end
  resources :forecasts, only: %i[show edit update destroy]
  resources :harvests, only: %i[show edit update destroy]
  resources :scans, only: %i[show edit update destroy] do
    resources :photos, only: %i[index new create], module: :scans
  end
  resources :scan_photos, only: %i[show destroy]
  resource :language, only: :update
  resource :account, only: %i[show edit update] do
    resources :team_members, only: %i[new create destroy], module: :accounts
  end
end
