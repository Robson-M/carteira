Rails.application.routes.draw do

  root to: "portfolio#index"
  
  resources :portfolio do
    resources :categories do
      resources :assets
    end
  end
end
