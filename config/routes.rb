Rails.application.routes.draw do
  devise_for :users, controllers: { passwords: "users/passwords" }
  resources :map_points do
    member do
      post :confirm
      post :save
      post :move
    end
  end
  resources :guides, only: %i[ new create edit update destroy ] do
    member do
      get :from_town
      post :from_town, action: :add_from_town
    end
  end

  # A person's book of towns, then one town. Example: /@hugo/morges
  get "/@:handle", to: "books#show", as: :book, constraints: { handle: /[A-Za-z0-9]{2,20}/ }
  patch "/@:handle/:city/order", to: "cities#reorder", as: :city_order, constraints: { handle: /[A-Za-z0-9]{2,20}/, city: /[a-z0-9\-]+/ }
  get "/@:handle/:city", to: "cities#show", as: :city_book, constraints: { handle: /[A-Za-z0-9]{2,20}/, city: /[a-z0-9\-]+/ }

  # A lodging guest guide. Example: /@hugo/stay/lake-house/<token>
  stay = { handle: /[A-Za-z0-9]{2,20}/, slug: /[a-z0-9\-]+/, token: /[A-Za-z0-9_-]{20,}/ }
  get "/@:handle/stay/:slug/:token/print", to: "guides#print", as: :guide_print, constraints: stay
  patch "/@:handle/stay/:slug/:token/order", to: "guides#reorder", as: :guide_order, constraints: stay
  get "/@:handle/stay/:slug/:token", to: "guides#show", as: :guide_book, constraints: stay

  get "/map", to: "map#index"
  get "/map/demo", to: "map#demo"
  get "home/log"
  root "home#index"

  get "up" => "rails/health#show", as: :rails_health_check
  get "places/:id/photo", to: "place_photos#show", as: :place_photo, constraints: { id: /\d+/ }
end
