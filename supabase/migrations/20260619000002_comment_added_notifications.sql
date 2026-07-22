-- T27.1: trigger that inserts notifications when a comment is added.
-- Notifies: all central staff + the request leader + the assigned driver, excluding the comment author.

-- Guard: add 'comment_added' to the enum in case this runs before 000007 does (safe no-op otherwise).
DO $$ BEGIN
  ALTER TYPE notification_type ADD VALUE IF NOT EXISTS 'comment_added';
EXCEPTION WHEN others THEN NULL;
END $$;

-- T27.2: partial index for fast unread-chat queries per user.
CREATE INDEX IF NOT EXISTS idx_notifications_unread_chat
  ON notifications (user_id, request_id, type, read_at)
  WHERE type = 'comment_added' AND read_at IS NULL;

-- Required so Realtime UPDATE payloads include the old row (read_at before → after),
-- letting the frontend decrement counts without a full refetch.
ALTER TABLE notifications REPLICA IDENTITY FULL;

-- T27.1: trigger function (SECURITY DEFINER = runs as DB owner, bypasses RLS INSERT block).
CREATE OR REPLACE FUNCTION fn_notify_comment_added()
RETURNS TRIGGER AS $$
DECLARE
  v_leader_user_id UUID;
  v_driver_user_id UUID;
  v_event_name     TEXT;
BEGIN
  SELECT r.leader_user_id, c.driver_user_id, r.event
  INTO   v_leader_user_id, v_driver_user_id, v_event_name
  FROM   requests r
  LEFT JOIN cars c ON c.id = r.assigned_car_id
  WHERE  r.id = NEW.request_id;

  INSERT INTO notifications (user_id, request_id, type, title, body)
  SELECT DISTINCT u.user_id,
                  NEW.request_id,
                  'comment_added',
                  'Nova mensagem',
                  'Nova mensagem em ' || coalesce(v_event_name, 'solicitação')
  FROM (
    SELECT user_id FROM user_roles WHERE role IN ('central_admin', 'central_operator')
    UNION ALL
    SELECT v_leader_user_id WHERE v_leader_user_id IS NOT NULL
    UNION ALL
    SELECT v_driver_user_id WHERE v_driver_user_id IS NOT NULL
  ) u
  WHERE u.user_id <> NEW.author_id;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_comment_added_notify ON public.request_comments;
CREATE TRIGGER on_comment_added_notify
  AFTER INSERT ON public.request_comments
  FOR EACH ROW EXECUTE FUNCTION fn_notify_comment_added();
