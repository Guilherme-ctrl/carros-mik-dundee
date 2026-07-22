CREATE TABLE car_locations (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  car_id      UUID NOT NULL UNIQUE REFERENCES cars(id) ON DELETE CASCADE,
  latitude    DOUBLE PRECISION NOT NULL,
  longitude   DOUBLE PRECISION NOT NULL,
  accuracy    DOUBLE PRECISION,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE car_locations ENABLE ROW LEVEL SECURITY;

CREATE TRIGGER car_locations_updated_at
  BEFORE UPDATE ON car_locations
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Central staff can read all locations (needed for Realtime subscription too)
CREATE POLICY "car_locations_select_central" ON car_locations
  FOR SELECT USING (get_user_role() IN ('central_admin', 'central_operator'));

-- Drivers can insert only for their own car
CREATE POLICY "car_locations_insert_driver" ON car_locations
  FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM cars WHERE id = car_id AND driver_user_id = auth.uid())
  );

-- Drivers can update only their own car's location
CREATE POLICY "car_locations_update_driver" ON car_locations
  FOR UPDATE USING (
    EXISTS (SELECT 1 FROM cars WHERE id = car_id AND driver_user_id = auth.uid())
  );

-- Enable Realtime so the dashboard receives live updates
ALTER PUBLICATION supabase_realtime ADD TABLE car_locations;
