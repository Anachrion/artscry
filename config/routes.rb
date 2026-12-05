Rails.application.routes.draw do
  resource :session, only: %i[new create destroy]
  resource :registration, only: %i[new create]

  namespace :api do
    resource :profile, only: %i[show update]
    resources :collections, only: %i[index show], param: :username
    resource :state, only: :show
    resources :sets, only: :index
    resource :seen, only: %i[create destroy], controller: :seen
    resources :ratings, only: %i[update destroy], param: :illustration_id do
      put :labels, on: :member
    end
    resources :labels, only: :index
  end

  get "up" => "rails/health#show", as: :rails_health_check

  get "favorites(/:username)", to: "explorer#show", as: :favorites, constraints: { username: /[A-Za-z0-9_-]+/ }
  root "explorer#show"
end
