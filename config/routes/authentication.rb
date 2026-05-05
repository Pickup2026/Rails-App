Rails.application.routes.draw do
  namespace :authentication do
    resources :sessions, only: [ :new, :create, :destroy ]
  end
end
