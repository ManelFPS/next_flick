Rails.application.routes.draw do
  devise_for :users
  root to: "pages#home"

  resources :lists, only: [:index, :show, :new, :create, :destroy] do
    resources :recommendations, only: [:show, :create, :new, :destroy]
    resources :chats, only: [:create]
  end

  resources :recommendations, only: [:destroy]

  resources :chats, only: [:show] do
    resources :messages, only: [:create]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
