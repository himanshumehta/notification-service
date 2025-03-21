Rails.application.routes.draw do
  mount ActionCable.server => "/cable"
  namespace :v1 do
    resources :notification_templates, only: %i[show create update]
    resources :notifications, only: [:create]
    resources :users, only: %i[create update]
    resources :user_notifications, only: [:create]
    resources :failed_notifications, only: [:create]
    resources :subtype_icons, only: %i[show create update]
    resources :events, only: [:create]
  end
end
