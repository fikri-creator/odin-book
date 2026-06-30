Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: 'users/registrations' }

  # Landing — sign-in page if not signed in, post feed if signed in
  devise_scope :user do
    authenticated :user do
      root 'posts#index', as: :authenticated_root
    end
    unauthenticated do
      root 'devise/sessions#new', as: :unauthenticated_root
    end
  end

  resources :posts, only: [:index, :show, :new, :create, :destroy] do
    resources :comments, only: [:create, :destroy]
    resource  :like,     only: [:create, :destroy]
  end

  resources :users, only: [:index, :show] do
    member do
      post   'follow_requests', to: 'follow_requests#create'
      delete 'follow_requests', to: 'follow_requests#destroy'
      patch  'follow_requests/accept',  to: 'follow_requests#accept',  as: :accept_follow_request
      patch  'follow_requests/decline', to: 'follow_requests#decline', as: :decline_follow_request
    end
  end

  # Convenience: explicit follow toggle
  post   'users/:id/follow', to: 'follow_requests#create',  as: :follow_user
  delete 'users/:id/follow', to: 'follow_requests#destroy', as: :unfollow_user

  # Health check
  get 'up' => 'rails/health#show', as: :rails_health_check
end
