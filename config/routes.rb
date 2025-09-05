Rails.application.routes.draw do

  resources :actives

  root "actives#index"

end
