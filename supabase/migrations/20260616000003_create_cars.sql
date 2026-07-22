CREATE TYPE car_operational_status AS ENUM (
  'available', 'on_mission', 'offline', 'unavailable'
);

CREATE TABLE cars (
  id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  number             TEXT NOT NULL UNIQUE,
  pilot_name         TEXT NOT NULL,
  copilot_name       TEXT,
  pilot_phone        TEXT NOT NULL,
  copilot_phone      TEXT,
  operational_status car_operational_status NOT NULL DEFAULT 'available',
  driver_user_id     UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at         TIMESTAMPTZ DEFAULT now(),
  updated_at         TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE cars ENABLE ROW LEVEL SECURITY;

CREATE TRIGGER cars_updated_at
  BEFORE UPDATE ON cars
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- All authenticated users can read cars
CREATE POLICY "cars_select_authenticated" ON cars
  FOR SELECT USING (auth.uid() IS NOT NULL);

-- Only central staff can insert/delete
CREATE POLICY "cars_insert_central" ON cars
  FOR INSERT WITH CHECK (get_user_role() IN ('central_admin', 'central_operator'));

CREATE POLICY "cars_delete_central" ON cars
  FOR DELETE USING (get_user_role() IN ('central_admin', 'central_operator'));

-- Central staff can update any field; driver can update status of own car
CREATE POLICY "cars_update_central" ON cars
  FOR UPDATE USING (get_user_role() IN ('central_admin', 'central_operator'));

CREATE POLICY "cars_driver_update_own" ON cars
  FOR UPDATE USING (driver_user_id = auth.uid());

-- Secure function: returns users with role 'driver' (auth.users not accessible via PostgREST)
CREATE OR REPLACE FUNCTION get_driver_users()
RETURNS TABLE (id UUID, email TEXT, display_name TEXT)
SECURITY DEFINER
LANGUAGE SQL STABLE
AS $$
  SELECT
    u.id,
    u.email::TEXT,
    COALESCE(u.raw_user_meta_data->>'full_name', u.email)::TEXT AS display_name
  FROM auth.users u
  JOIN user_roles ur ON ur.user_id = u.id
  WHERE ur.role = 'driver';
$$;
