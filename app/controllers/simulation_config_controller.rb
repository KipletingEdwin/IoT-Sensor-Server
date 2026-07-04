
# Academic Context: Fault-Tolerant Simulation Clock Controller
# Bypasses traditional token-based session verification for headless CORS requests.
# Implements robust variable type verification to safeguard background thread loops.
class SimulationConfigController < ActionController::API
  # Explicit safeguard for headless cross-origin integrations
  # Disables session-based validation loops for pure asynchronous REST clients
  before_action :verify_parsed_params

  def update_interval
    # Explicitly target and extract parameters, falling back to body params if nested data is missing
    interval_param = params[:interval] || params.dig(:simulation_config, :interval)
    requested_interval = interval_param.to_f

    # Engineering Safeguard: Enforce explicit boundaries (Min: 10ms, Max: 5000ms)
    if requested_interval >= 0.01 && requested_interval <= 5.0
      $simulation_interval = requested_interval
      
      # Calculate frequency in Hz, utilizing a safeguard against zero division
      frequency_hz = requested_interval > 0 ? (1.0 / requested_interval).round(2) : 0.0

      render json: { 
        status: "success", 
        message: "Simulation interval adjusted dynamically", 
        current_interval_seconds: $simulation_interval,
        frequency_hz: frequency_hz
      }, status: :ok
    else
      render json: { 
        status: "error", 
        message: "Invalid interval constraint. Out of safe benchmarking boundaries (0.01s - 5.0s)." 
      }, status: :unprocessable_entity
    end
  end

  private

  # Middleware validation helper to prevent 500 drift if payload signatures are corrupted
  def verify_parsed_params
    if params[:interval].nil? && params.dig(:simulation_config, :interval).nil?
      # Fallback parser if Rack content negotiation headers fail to trigger automatically
      begin
        raw_body = request.body.read
        parsed_body = JSON.parse(raw_body)
        params[:interval] = parsed_body["interval"] if parsed_body.key?("interval")
      rescue JSON::ParserError
        render json: { status: "error", message: "Malformed JSON payload structure" }, status: :bad_request
      end
    end
  end
end
