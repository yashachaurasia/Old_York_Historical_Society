Rails.application.routes.draw do
  # Devise authentication
  devise_for :users
  
  # Root route
  root 'home#index'
  
  # Admin dashboard
  namespace :admin do
    get 'dashboard', to: 'dashboard#index'
  end
  
  # Main resources with full CRUD
  resources :people
  resources :courts
  resources :court_cases, path: 'cases'
  resources :judgements
  resources :accusations
  resources :citations
  resources :punishments
  resources :verdicts
  
  # Association tables with composite keys
  # Participations
  resources :participations, only: [:index, :new, :create] do
    collection do
      get ':case_id/:person_id', to: 'participations#show', as: 'show'
      get ':case_id/:person_id/edit', to: 'participations#edit', as: 'edit'
      patch ':case_id/:person_id', to: 'participations#update', as: 'update'
      delete ':case_id/:person_id', to: 'participations#destroy', as: 'destroy'
    end
  end
  
  # Relationships
  resources :relationships, only: [:index, :new, :create] do
    collection do
      get ':related_id/:related_to', to: 'relationships#show', as: 'show'
      get ':related_id/:related_to/edit', to: 'relationships#edit', as: 'edit'
      patch ':related_id/:related_to', to: 'relationships#update', as: 'update'
      delete ':related_id/:related_to', to: 'relationships#destroy', as: 'destroy'
    end
  end
  
  # Case Accusations
  resources :case_accusations, only: [:index, :new, :create] do
    collection do
      get ':case_id/:accusation_code', to: 'case_accusations#show', as: 'show'
      get ':case_id/:accusation_code/edit', to: 'case_accusations#edit', as: 'edit'
      patch ':case_id/:accusation_code', to: 'case_accusations#update', as: 'update'
      delete ':case_id/:accusation_code', to: 'case_accusations#destroy', as: 'destroy'
    end
  end
  
  # Case Citations
  resources :case_citations, only: [:index, :new, :create] do
    collection do
      get ':case_id/:citation_code', to: 'case_citations#show', as: 'show'
      get ':case_id/:citation_code/edit', to: 'case_citations#edit', as: 'edit'
      patch ':case_id/:citation_code', to: 'case_citations#update', as: 'update'
      delete ':case_id/:citation_code', to: 'case_citations#destroy', as: 'destroy'
    end
  end
  
  # Health check endpoint
  get '/health', to: proc { [200, {}, ['OK']] }
end