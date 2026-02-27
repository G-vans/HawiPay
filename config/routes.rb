Rails.application.routes.draw do
  get "dashboard/show"
  get "up" => "rails/health#show", as: :rails_health_check
  get "dashboard" => "dashboard#show"

  namespace :api do
    namespace :v1 do
      resources :rates, only: :index
      resources :opportunities, only: :index
      resources :subscriptions, only: :create
      resources :alerts, only: :index
      resources :executions, only: %i[index create]
      resources :alert_replies, only: :create
      post "circle/callback" => "circle_callbacks#create"
    end
  end
end
