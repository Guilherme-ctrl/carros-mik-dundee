CREATE TABLE leaders (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name       TEXT NOT NULL,
  table_name TEXT,
  phone      TEXT NOT NULL,
  is_active  BOOLEAN NOT NULL DEFAULT true,
  user_id    UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE leaders ENABLE ROW LEVEL SECURITY;

CREATE TRIGGER leaders_updated_at
  BEFORE UPDATE ON leaders
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- All authenticated users can read leaders (needed for request dropdown)
CREATE POLICY "leaders_select_authenticated" ON leaders
  FOR SELECT USING (auth.uid() IS NOT NULL);

-- Only central staff can insert
CREATE POLICY "leaders_insert_central" ON leaders
  FOR INSERT WITH CHECK (get_user_role() IN ('central_admin', 'central_operator'));

-- Only central staff can update (includes is_active toggle)
CREATE POLICY "leaders_update_central" ON leaders
  FOR UPDATE USING (get_user_role() IN ('central_admin', 'central_operator'));
