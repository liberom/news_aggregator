Rails.application.routes.draw do
  devise_for :users

  root 'home#index'

  get 'up' => 'rails/health#show', as: :rails_health_check
  get 'service-worker' => 'rails/pwa#service_worker', as: :pwa_service_worker
  get 'manifest' => 'rails/pwa#manifest', as: :pwa_manifest

  authenticated :user do
    namespace :dashboard do
      root 'home#index'
      resources :articles, only: [:index, :show] do
        member do
          post :save
          delete :unsave
        end
      end
      resources :feeds do
        collection do
          get :default_feed
        end
      end
      resource :preferences, only: [:show, :update]
    end
  end

  namespace :api do
    namespace :v1 do
      resources :articles, only: [:index, :show] do
        member do
          post :save
          delete :unsave
        end
      end
      resources :feeds, only: [:index, :show, :create, :update, :destroy]
      resource :preferences, only: [:show, :update]
    end
  end

  resources :feeds, only: [:index, :show] do
    get :rss, on: :member, defaults: { format: 'rss' }
  end
end
