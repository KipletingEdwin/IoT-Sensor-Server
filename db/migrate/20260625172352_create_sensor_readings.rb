class CreateSensorReadings < ActiveRecord::Migration[8.1]
  def change
    create_table :sensor_readings do |t|
      t.string :sensor_id, null: false
      t.float :value, null: false
      t.string :status, null: false
      t.string :zone_identifier, null: false

      # Creates standard created_at and updated_at fields
      t.timestamps
    end

    # High-performance compound index for O(log N) append-only time-series lookups
    add_index :sensor_readings, [:sensor_id, :created_at], order: { created_at: :desc }
  end
end


# class CreateSensorReadings < ActiveRecord::Migration[8.0]
#   def change
#     create_table :sensor_readings do |t|
#       t.string :sensor_id, null: false
#       t.float :value, null: false
#       t.string :status, null: false
#       t.string :zone_identifier, null: false

#       # Creates standard created_at and updated_at fields
#       t.timestamps
#     end

#     # High-performance compound index for O(log N) append-only time-series lookups
#     add_index :sensor_readings, [:sensor_id, :created_at], order: { created_at: :desc }
#   end
# end
