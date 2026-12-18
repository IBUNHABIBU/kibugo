Rails.application.routes.draw do
  resources :purchase_items
  resources :purchases
  resources :suppliers

  # config/routes.rb
resources :reports, only: %i[index] do
  collection do
    get :sales
    get :profit
    get :stock
  end
end
  # config/routes.rb
resources :sales, only: %i[index show new edit update destroy] do
   resources :sale_items, only: %i[destroy update]   # ← ongeza hii
  member do
    post :complete
  end
end
  resources :categories
  resources :products
   resources :activity_versions,
            controller: "activity_versions",
            only: :index
  get "pages/offline"
  resources :customers
  resources :activities do
    resources :repair_returns, except: :index
    resources :spare_requests, only: %i[new create]
  end
  resources :spares do
    resources :spare_purchases, only: %i[index new create]
  end
  resources :spare_categories, except: :show
  resources :expenses

  get "/dashboard", to: "dashboard#index", as: :dashboard

  devise_for :users, path: "", path_names: {
    sign_up: "adminregister",
    sign_in: "login",
    sign_out: "logout"
  }

  resources :users, only: %i[index update destroy]
  get "up" => "rails/health#show", as: :rails_health_check
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "offline", to: "pages#offline"

  root "home#index"
end
