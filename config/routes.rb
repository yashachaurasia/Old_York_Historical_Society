Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  # root "posts#index"
  # Core resources (backed by your existing MySQL schema)
  resources :people
  resources :courts
  resources :court_cases
  resources :accusations
  resources :citations
  resources :punishments
  resources :verdicts
  resources :judgements

  # Join / bridge tables
  resources :case_accusations, only: [:index, :create]
  resources :case_citations,   only: [:index, :create]
  resources :participations,   only: [:index, :create]
  resources :relationships,    only: [:index, :create]

  # Root page – you can change this to :people or anything else later
  root "court_cases#index"
end
