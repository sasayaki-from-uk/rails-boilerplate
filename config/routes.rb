Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resource :session
  resource :registration, only: %i[new create]
  resources :passwords, param: :token

  resources :organizations do
    member do
      post :switch
    end
    resources :memberships, only: %i[index update destroy]
    resources :invitations, only: %i[create destroy]
  end

  resources :invitations, param: :token, only: %i[show] do
    member do
      post :accept
    end
  end

  resources :posts do
    post :preview, on: :collection
  end

  get "about", to: "home#about", as: :about

  root "home#index"
end
