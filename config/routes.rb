Rails.application.routes.draw do
  devise_for :users, controllers: { passwords: "users/passwords" }
  resources :map_points do
    member do
      post :confirm
      post :save
      post :move
    end
  end
  resources :guides, only: %i[ new create edit update destroy ]

  # A person's book of towns, then one town. Example: /@hugo/morges
  get "/@:handle", to: "books#show", as: :book, constraints: { handle: /[A-Za-z0-9]{2,20}/ }
  patch "/@:handle/:city/order", to: "cities#reorder", as: :city_order, constraints: { handle: /[A-Za-z0-9]{2,20}/, city: /[a-z0-9\-]+/ }
  get "/@:handle/:city", to: "cities#show", as: :city_book, constraints: { handle: /[A-Za-z0-9]{2,20}/, city: /[a-z0-9\-]+/ }

  # A lodging guest guide. Example: /@hugo/stay/lake-house
  get "/@:handle/stay/:slug/print", to: "guides#print", as: :guide_print, constraints: { handle: /[A-Za-z0-9]{2,20}/, slug: /[a-z0-9\-]+/ }
  patch "/@:handle/stay/:slug/order", to: "guides#reorder", as: :guide_order, constraints: { handle: /[A-Za-z0-9]{2,20}/, slug: /[a-z0-9\-]+/ }
  get "/@:handle/stay/:slug", to: "guides#show", as: :guide_book, constraints: { handle: /[A-Za-z0-9]{2,20}/, slug: /[a-z0-9\-]+/ }

  get "/map", to: "map#index"
  get "/map/demo", to: "map#demo"
  get "home/log"
  root "home#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
