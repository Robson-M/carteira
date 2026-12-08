Rails.application.routes.draw do
  root "portfolios#index"

  # A página da carteira (show) é também o editor: tudo é editado num único formulário.
  resources :portfolios, only: %i[index show create update destroy]

  # Health check usado pelo Kamal / load balancers
  get "up" => "rails/health#show", as: :rails_health_check
end
