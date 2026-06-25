
# Academic Context: Embedded High-Throughput Simulation Engine
# Spawns a dedicated, isolated native OS thread inside the application process.
# This approach completely eliminates the network latency and memory overhead of
# polling external background worker systems (like Redis and Sidekiq) during testing.

# Globally accessible clock speed variable (can be adjusted dynamically at runtime)
$simulation_interval = 0.25 # Default baseline matches 250ms

Thread.new do
  # Delay startup slightly to guarantee ActionCable boot sequence has completed
  sleep 2.0

  # Replicate the exact 10 factory device IDs from the frontend schema
  sensor_ids = %w[TEMP_01 TEMP_02 PRES_01 PRES_02 VIB_01 VIB_02 HUM_01 FLOW_01 VOLT_01 CURR_01]

  loop do
    begin
      # Fetch the current volatile tick delay safely
      current_interval = $simulation_interval || 0.25

      # Select a random target node to emit telemetry
      target_id = sensor_ids.sample

      # Synthesise realistic industrial metrics matching the frontend logic
      value = rand(30..70)
      status = "Normal"

      if target_id.include?("PRES")
        value = rand(400..500)
        status = value > 480 ? "Critical" : (value > 460 ? "Warning" : "Normal")
      elsif target_id.include?("VIB")
        value = rand(0.0..5.0).round(2)
        status = value > 4.0 ? "Critical" : (value > 2.5 ? "Warning" : "Normal")
      elsif target_id.include?("VOLT")
        value = rand(225..235)
        status = value > 233 ? "Warning" : "Normal"
      elsif target_id.include?("CURR")
        value = rand(0.0..15.0).round(1)
        status = value > 13.0 ? "Critical" : "Normal"
      else
        status = value > 65 ? "Critical" : (value > 55 ? "Warning" : "Normal")
      end

      # Construct the data payload shape expected by the frontend cards
      payload = {
        id: target_id,
        value: value,
        status: status,
        lastUpdated: Time.now.iso8601(3), # 3-digit millisecond accuracy for time tracking
        zoneIdentifier: "Assembly Floor Alpha"
      }

      # Broadcast directly into the asynchronous WebSocket channel layer
      ActionCable.server.broadcast("iot_telemetry_stream", payload)

    rescue => e
      # Absolute error shielding to prevent unexpected worker death from halting the parent loop
      Rails.logger.error "[IoT Simulator Thread Error]: #{e.message}"
    end

    # Block execution precisely to regulate telemetry stream pacing
    sleep(current_interval)
  end
end
