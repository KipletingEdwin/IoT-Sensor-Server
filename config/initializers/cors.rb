# Be sure to restart your server when you modify this file.

# Avoid CORS issues when API is called from the frontend app.
# Handle Cross-Origin Resource Sharing (CORS) in order to accept cross-origin Ajax requests.

# Read more: https://github.com/cyu/rack-cors

# Rails.application.config.middleware.insert_before 0, Rack::Cors do
#   allow do
#     origins "*"

#     resource "*",
#       headers: :any,
#       methods: [:get, :post, :put, :patch, :delete, :options, :head]
#   end
# end




# Academic Context: Low-Latency Headless CORS Middleware Configuration
# Configures intercept rules to allow cross-origin HTTP methods from our Vite preview port.
# Essential for preventing browser security sandboxes from dropping high-frequency benchmark metrics.

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins "http://localhost:5173", "http://127.0.0.1:5173"

    resource "*",
      headers: :any,
      methods: [:post, :options], # Targets our benchmarking synchronization paths
      credentials: false
  end
end

