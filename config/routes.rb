Rails.application.routes.draw do
  root "dashboard#index"

  resources :workout_sessions do
    member do
      patch :complete
    end
  end

  resources :exercise_sessions, only: [ :update ]

  resources :set_entries, only: [ :update, :create, :destroy ]

  get "/history", to: "history#index"
  get "/exercises", to: "exercises#index"
  get "/exercises/:name", to: "exercises#show", as: :exercise_history, constraints: { name: /.+/ }

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
