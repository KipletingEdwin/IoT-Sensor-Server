
# Academic Context: Dynamic Simulation Clock Rate Controller
# Mutates the global runtime state ($simulation_interval) across threads.
# Validates input ranges to prevent CPU starvation at abnormally high rates.
class SimulationConfigController < ApplicationController

    skip_before_action :verify_authenticity_token, raise: false

  def update_interval
    # Safely cast parameter to a float
    requested_interval = params[:interval].to_f

    # Engineering Safeguard: Enforce explicit boundaries (Min: 10ms, Max: 5000ms)
    if requested_interval >= 0.01 && requested_interval <= 5.0
      $simulation_interval = requested_interval
      
      render json: { 
        status: "success", 
        message: "Simulation interval adjusted dynamically", 
        current_interval_seconds: $simulation_interval,
        frequency_hz: (1.0 / $simulation_interval).round(2)
      }, status: :ok
    else
      render json: { 
        status: "error", 
        message: "Invalid interval constraint. Out of safe benchmarking boundaries (0.01s - 5.0s)." 
      }, status: :unprocessable_entity
    end
  end
end
