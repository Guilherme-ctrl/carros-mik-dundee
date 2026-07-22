DO $$ BEGIN
  CREATE TYPE notification_type AS ENUM ('mission_assigned', 'status_updated');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS notifications (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  request_id  UUID REFERENCES requests(id) ON DELETE CASCADE,
  type        notification_type NOT NULL,
  title       TEXT NOT NULL,
  body        TEXT NOT NULL,
  read_at     TIMESTAMPTZ,
  created_at  TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

CREATE INDEX IF NOT EXISTS notifications_user_id_idx ON notifications (user_id);
CREATE INDEX IF NOT EXISTS notifications_created_at_idx ON notifications (created_at DESC);
CREATE INDEX IF NOT EXISTS notifications_unread_idx ON notifications (user_id, read_at) WHERE read_at IS NULL;

-- Users can read their own notifications
DO $$ BEGIN
  CREATE POLICY "notifications_select_own" ON notifications
    FOR SELECT USING (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- Users can mark their own notifications as read (only read_at update)
DO $$ BEGIN
  CREATE POLICY "notifications_update_own" ON notifications
    FOR UPDATE USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- No INSERT policy: only service role (Edge Functions via SUPABASE_SERVICE_ROLE_KEY) can insert

-- Enable Realtime for this table (required for Flutter/web Postgres Changes subscriptions)
ALTER PUBLICATION supabase_realtime ADD TABLE notifications;
