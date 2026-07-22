-- The driver RLS policy on car_locations uses auth.uid() inside an EXISTS subquery.
-- With the new sb_publishable_ key format in supabase-flutter 2.x, auth.uid() can
-- resolve differently than the client-side user.id in certain JWT configurations.
-- Using a SECURITY DEFINER function bypasses this ambiguity entirely.

CREATE OR REPLACE FUNCTION upsert_car_location(
  p_car_id     UUID,
  p_latitude   DOUBLE PRECISION,
  p_longitude  DOUBLE PRECISION,
  p_accuracy   DOUBLE PRECISION,
  p_recorded_at TIMESTAMPTZ DEFAULT now()
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Verify caller owns the car
  IF NOT EXISTS (
    SELECT 1 FROM cars WHERE id = p_car_id AND driver_user_id = auth.uid()
  ) THEN
    RAISE EXCEPTION 'Forbidden: car % does not belong to current user', p_car_id;
  END IF;

  INSERT INTO car_locations (car_id, latitude, longitude, accuracy, recorded_at)
  VALUES (p_car_id, p_latitude, p_longitude, p_accuracy, p_recorded_at)
  ON CONFLICT (car_id) DO UPDATE SET
    latitude    = EXCLUDED.latitude,
    longitude   = EXCLUDED.longitude,
    accuracy    = EXCLUDED.accuracy,
    recorded_at = EXCLUDED.recorded_at,
    updated_at  = now();
END;
$$;

-- Helper for client-side debugging — returns the server-side auth.uid()
CREATE OR REPLACE FUNCTION debug_auth_uid()
RETURNS TEXT
LANGUAGE SQL
STABLE
AS $$
  SELECT auth.uid()::TEXT;
$$;
