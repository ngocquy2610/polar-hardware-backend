Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  # root "articles#index"
  namespace "api" do
    namespace "v1" do
      get "pings", to: "pings#index" # api/v1/pings
      get "csrf", to: "csrf#show"
      get "me", to: "me#show"
      post "auth/sign_in", to: "auth#create"
      post "auth/sign_up", to: "auth#register"
      delete "auth/sign_out", to: "auth#destroy"
      resources :products, only: [:index, :show, :create, :update, :destroy]
      resources :brands, only: [:index, :show, :create, :update, :destroy]
      resources :categiries, only: [:index, :update, :create, :destroy]
      resources :product_specifications, only: [:create, :update, :destroy]
      resource :cart, only: [:show]
      resources :cart_items, only: [:create, :update, :destroy]
      resources :orders, only: [:create]
      resources :addresses, only: [:index, :show, :create, :update]
    end
  end
end
