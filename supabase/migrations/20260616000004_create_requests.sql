CREATE TYPE request_status AS ENUM (
  'open', 'under_review', 'assigned', 'on_the_way', 'on_site', 'returning', 'completed', 'cancelled'
);

CREATE TABLE requests (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  leader_id       UUID NOT NULL REFERENCES leaders(id),
  leader_user_id  UUID NOT NULL REFERENCES auth.users(id),
  event           TEXT NOT NULL,
  stage           TEXT NOT NULL,
  street          TEXT NOT NULL,
  street_number   TEXT NOT NULL,
  neighborhood    TEXT NOT NULL,
  objective       TEXT NOT NULL,
  maps_link       TEXT,
  notes           TEXT,
  status          request_status NOT NULL DEFAULT 'open',
  assigned_car_id UUID REFERENCES cars(id) ON DELETE SET NULL,
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE requests ENABLE ROW LEVEL SECURITY;

CREATE INDEX requests_leader_user_id_idx ON requests (leader_user_id);
CREATE INDEX requests_status_idx ON requests (status);
CREATE INDEX requests_created_at_idx ON requests (created_at DESC);

CREATE TRIGGER requests_updated_at
  BEFORE UPDATE ON requests
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- All authenticated users can read requests (central staff needs full visibility)
CREATE POLICY "requests_select_authenticated" ON requests
  FOR SELECT USING (auth.uid() IS NOT NULL);

-- Leaders can create their own requests
CREATE POLICY "requests_insert_leader" ON requests
  FOR INSERT WITH CHECK (
    leader_user_id = auth.uid()
    AND get_user_role() = 'table_leader'
  );

-- Leaders can cancel their own open/under_review requests
CREATE POLICY "requests_cancel_leader" ON requests
  FOR UPDATE USING (
    leader_user_id = auth.uid()
    AND status IN ('open', 'under_review')
  )
  WITH CHECK (status = 'cancelled');

-- Central staff can update any request (dispatch, status changes)
CREATE POLICY "requests_update_central" ON requests
  FOR UPDATE USING (
    get_user_role() IN ('central_admin', 'central_operator')
  );
