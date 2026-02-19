Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      resources :rates, only: :index
      resources :opportunities, only: :index
      resources :subscriptions, only: :create
      resources :alerts, only: :index
      resources :executions, only: [:index, :create]
    end
  end
end
