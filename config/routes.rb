Rails.application.routes.draw do
  devise_for :users
  root to: "pages#home"

  resources :lists, only: [:index, :show, :new, :create, :destroy] do
    resources :recommendations, only: [:show, :create]
    resources :chats, only: [:create]
  end

  resources :movies, only: [:index, :show]
  resources :recommendations, only: [:create, :destroy]

  resources :chats, only: [:show] do
    resources :messages, only: [:create]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
