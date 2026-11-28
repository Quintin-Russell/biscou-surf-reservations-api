Rails.application.routes.draw do
  mount ActionCable.server => "/cable"

  defaults format: :json do
    namespace :auth do
      post "login", to: "auth#login"
      post "logout", to: "auth#destroy_auth"
      get "current_user", to: "auth#show_current_user"
      get "email_exists", to: "auth#email_exists"
    end

    resources :users, only: [:create, :update, :show, :index] do
      collection do
        post "signup", to: "users#signup"
      end
    end

    resources :profiles, only: [:update, :show] do
      member do
        patch "change_password", to: "profiles#change_password"
      end
    end

    resources :activities, only: [:index, :show, :create, :update, :destroy] do
      collection do
        post "add_instructors", to: "activities#add_instructors"
        delete "remove_instructors", to: "activities#remove_instructors"
        post "create_activity_availability", to: "activities#create_activity_availability"
        patch "update_activity_availability", to: "activities#update_activity_availability"
      end
    end
  end
end
