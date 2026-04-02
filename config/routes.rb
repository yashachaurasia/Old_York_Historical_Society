Rails.application.routes.draw do
  # Devise authentication
  devise_for :users
  
  # Root route
  root 'home#index'
  
  # Admin dashboard
  namespace :admin do
    get 'dashboard', to: 'dashboard#index'
  end
  
  # Association tables with composite keys
  # Participations
  resources :participations, only: [:index, :new, :create] do
    collection do
      get :search  # GET /participations/search?case_id=123&q=John
    end
  end
  get 'participations/:case_id/:person_id', to: 'participations#show', as: 'participation'
  get 'participations/:case_id/:person_id/edit', to: 'participations#edit', as: 'edit_participation'
  patch 'participations/:case_id/:person_id', to: 'participations#update'
  delete 'participations/:case_id/:person_id', to: 'participations#destroy'
  
  # Relationships - Standalone routes
  resources :relationships, only: [:index, :new, :create]
  get 'relationships/:related_id/:related_to', to: 'relationships#show', as: 'relationship_composite'
  get 'relationships/:related_id/:related_to/edit', to: 'relationships#edit', as: 'edit_relationship_composite'
  patch 'relationships/:related_id/:related_to', to: 'relationships#update'
  delete 'relationships/:related_id/:related_to', to: 'relationships#destroy'
  
  # Case Accusations
  resources :case_accusations, only: [:index, :new, :create]
  get 'case_accusations/:case_id/:accusation_code', to: 'case_accusations#show', as: 'case_accusation'
  get 'case_accusations/:case_id/:accusation_code/edit', to: 'case_accusations#edit', as: 'edit_case_accusation'
  patch 'case_accusations/:case_id/:accusation_code', to: 'case_accusations#update'
  delete 'case_accusations/:case_id/:accusation_code', to: 'case_accusations#destroy'
  
  # Case Citations
  resources :case_citations, only: [:index, :new, :create]
  get 'case_citations/:case_id/:citation_code', to: 'case_citations#show', as: 'case_citation'
  get 'case_citations/:case_id/:citation_code/edit', to: 'case_citations#edit', as: 'edit_case_citation'
  patch 'case_citations/:case_id/:citation_code', to: 'case_citations#update'
  delete 'case_citations/:case_id/:citation_code', to: 'case_citations#destroy'

  # Main resources with full CRUD
  resources :courts do
    member do
      patch :toggle_active
    end
  end

  resources :accusations do
    member do
      patch :toggle_active
    end
  end

  resources :citations, constraints: { id: /[^\/]+/ } do
    member do
      patch :toggle_active
    end
  end

  # People with nested relationships
  resources :people do
    collection do
      get :search
    end
    member do
      patch :toggle_active
    end
    
    resources :relationships, only: [:create, :destroy] do
      collection do
        get :search
        get :search_stats
      end
    end
  end

  resources :court_cases, path: 'cases'
  resources :judgements

  resources :punishments do
    member do
      patch :toggle_active
    end
  end

  resources :verdicts do
    member do
      patch :toggle_active
    end
  end

  get 'research', to: 'research#index', as: :research
  
  # Health check endpoint
  get '/health', to: proc { [200, {}, ['OK']] }
end