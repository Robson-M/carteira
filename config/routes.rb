Rails.application.routes.draw do
  resources :categories
  get "portfolio/index"
  get "portfolio/show"
  get "portfolio/new"
  get "portfolio/edit"

  resources :portfolios

  root "portfolio#index"

end
