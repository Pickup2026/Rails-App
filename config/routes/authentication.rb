Rails.application.routes.draw do
  namespace :authentication do
    resource :session, only: [ :new, :create, :destroy ]
  end
end
