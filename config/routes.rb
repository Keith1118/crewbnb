Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions",
    passwords: "users/passwords"
  }

  root "pages#home"

  # Static pages
  get "about", to: "pages#about", as: :about
  get "contact", to: "pages#contact", as: :contact
  post "contact", to: "pages#submit_contact"
  # Home-page accommodation enquiry — companies email us their requirements
  # while bookings are closed.
  post "enquiries", to: "pages#submit_enquiry", as: :enquiries
  get "how-it-works", to: "pages#how_it_works", as: :how_it_works
  get "help", to: "pages#help", as: :help_page
  get "safety", to: "pages#safety", as: :safety
  get "privacy", to: "pages#privacy", as: :privacy
  get "terms", to: "pages#terms", as: :terms
  get "cookies", to: "pages#cookies", as: :cookies_policy
  # One landing page per town we have listings in — see Town. The Dublin page
  # spans every town, so it's matched before the town slug.
  get "contractor-accommodation/dublin", to: "towns#dublin", as: :dublin_area
  get "contractor-accommodation/:id", to: "towns#show", as: :town
  get "sitemap.xml", to: "pages#sitemap", defaults: { format: "xml" }, as: :sitemap

  resources :properties, only: [ :index, :show ] do
    resources :bookings, only: [ :new, :create ]
    resources :reviews, only: [ :new, :create ]
    member do
      post :favorite
      delete :unfavorite
    end
  end

  resources :bookings, only: [ :index, :show, :update ] do
    member { get :invoice }
    resource :payment, only: [ :new, :create ] do
      get :complete
    end
    # Card capture at booking time — saved, not charged.
    resource :card, only: [ :new ], controller: "booking_cards" do
      get :complete
    end
    resources :reviews, only: [ :new, :create ]
  end

  resources :conversations, only: [ :index, :show, :create ] do
    resources :messages, only: [ :create ]
  end

  # Guests verify they're a business (VAT number) before booking
  resource :business_verification, only: [ :new, :create ]

  namespace :host do
    root "dashboard#index"
    resource :stripe_account, only: [ :show, :create ] do
      get :refresh
      get :complete
    end
    resources :applications, only: [ :new, :create, :show ]
    resources :properties do
      member { post :sync_ical }
    end
    resources :bookings, only: [ :index, :show, :update ]
    get "calendar", to: "calendar#index", as: :calendar
    patch "calendar/toggle", to: "calendar#toggle", as: :calendar_toggle
    patch "calendar/block_range", to: "calendar#block_range", as: :calendar_block_range
    resources :conversations, only: [ :index, :show ] do
      resources :messages, only: [ :create ]
    end
  end

  namespace :admin do
    root "dashboard#index"
    resources :users do
      member do
        post :verify_business
        post :unverify_business
      end
    end
    resources :host_applications, only: [ :index, :show ] do
      member do
        post :approve
        post :reject
      end
    end
    resources :properties, only: [ :index, :show, :new, :create, :edit, :update, :destroy ] do
      member { post :sync_ical }
    end
    resources :bookings, only: [ :index, :show ]
    resources :payments, only: [] do
      member { post :refund }
    end
    resources :reviews, only: [ :index, :destroy ]
    resources :contact_submissions, only: [ :index, :show, :destroy ]
  end

  namespace :webhooks do
    resource :stripe, only: [ :create ], controller: "stripe"
  end

  # Our own check rather than rails/health#show, which returns 200 whenever the
  # process is up — including while every database-backed page is failing.
  get "up" => "health#show", as: :rails_health_check
end
