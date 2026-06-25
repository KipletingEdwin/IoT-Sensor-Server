
class IotTelemetryChannel < ApplicationCable::Channel
  def subscribed
    # stream_from "some_channel"
    stream_from "iot_telemetry_stream"
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end
end
