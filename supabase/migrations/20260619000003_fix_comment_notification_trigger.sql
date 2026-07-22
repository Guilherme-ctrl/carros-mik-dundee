-- T27.3: fix DATATYPE_MISMATCH (42804) — explicit cast of 'comment_added' to notification_type.
-- PostgreSQL cannot implicitly coerce a text literal to an enum in INSERT...SELECT context.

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
                  'comment_added'::notification_type,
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
