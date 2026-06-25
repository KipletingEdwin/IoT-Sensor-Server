
# Rails.application.routes.draw do
#   # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

#   # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
#   # Can be used by load balancers and uptime monitors to verify that the app is live.
#   get "up" => "rails/health#show", as: :rails_health_check

#   # Defines the root path route ("/")
#   # root "posts#index"
# end


Rails.application.routes.draw do
  # Mount the core ActionCable WebSocket server infrastructure
  mount ActionCable.server => "/cable"

  # Expose the configuration control endpoint for the frontend dashboard
  post "/api/simulation/interval", to: "simulation_config_controller#update_interval"
end

