CREATE TABLE request_history (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id  UUID NOT NULL REFERENCES requests(id) ON DELETE CASCADE,
  from_status request_status,
  to_status   request_status NOT NULL,
  changed_by  UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at  TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE request_history ENABLE ROW LEVEL SECURITY;

CREATE INDEX request_history_request_id_idx ON request_history (request_id);

CREATE POLICY "request_history_select_authenticated" ON request_history
  FOR SELECT USING (auth.uid() IS NOT NULL);

CREATE OR REPLACE FUNCTION record_initial_request_status()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO request_history (request_id, from_status, to_status, changed_by)
  VALUES (NEW.id, NULL, NEW.status, NEW.leader_user_id);
  RETURN NEW;
END;
$$;

CREATE TRIGGER after_request_insert
  AFTER INSERT ON requests
  FOR EACH ROW EXECUTE FUNCTION record_initial_request_status();
