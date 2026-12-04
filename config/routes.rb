Rails.application.routes.draw do
  devise_for :users
  root to: "pages#home"

  resources :movies, only: [:index, :show]

  resources :lists, only: [:index, :show, :new, :create, :destroy] do
    resources :chats, only: [:show, :create]
  end

  resources :chats, only: [:show] do
    resources :messages, only: [:create]
  end

  resources :recommendations, only: [:new, :create, :show, :destroy]
end
