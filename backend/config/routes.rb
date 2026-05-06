Rails.application.routes.draw do
  resources :users, only: [:create, :index, :show]
  resources :wallets, only: [:create, :show] do
    member do
      post :deposit
    end
  end
  post "transfer", to: "transfers#create"
  get "transactions", to: "transactions#index"
end
