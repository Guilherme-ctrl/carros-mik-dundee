-- Migration 007 partially applied on remote: is_valid_transition and
-- update_request_status were not created (likely a parser issue with the
-- row-value IN expression using enum parameters in a SQL IMMUTABLE function).
-- This migration re-creates them.

CREATE OR REPLACE FUNCTION is_valid_transition(
  from_s request_status,
  to_s   request_status
)
RETURNS BOOLEAN AS $$
  SELECT EXISTS (
    SELECT 1 FROM (VALUES
      ('open'::request_status,         'under_review'::request_status),
      ('open'::request_status,         'car_assigned'::request_status),
      ('open'::request_status,         'cancelled'::request_status),
      ('under_review'::request_status, 'car_assigned'::request_status),
      ('under_review'::request_status, 'cancelled'::request_status),
      ('car_assigned'::request_status, 'on_the_way'::request_status),
      ('car_assigned'::request_status, 'cancelled'::request_status),
      ('on_the_way'::request_status,   'on_site'::request_status),
      ('on_site'::request_status,      'returning'::request_status),
      ('on_site'::request_status,      'completed'::request_status),
      ('returning'::request_status,    'completed'::request_status)
    ) AS t(f, t2)
    WHERE t.f = from_s AND t.t2 = to_s
  );
$$ LANGUAGE SQL IMMUTABLE;

CREATE OR REPLACE FUNCTION update_request_status(
  p_request_id UUID,
  p_new_status request_status,
  p_notes      TEXT DEFAULT NULL
)
RETURNS VOID AS $$
DECLARE
  v_current_status request_status;
  v_car_id         UUID;
BEGIN
  SELECT status, assigned_car_id
    INTO v_current_status, v_car_id
    FROM requests WHERE id = p_request_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Solicitação não encontrada';
  END IF;

  IF NOT is_valid_transition(v_current_status, p_new_status) THEN
    RAISE EXCEPTION 'Transição inválida de % para %', v_current_status, p_new_status;
  END IF;

  UPDATE requests
    SET status = p_new_status, updated_at = now()
    WHERE id = p_request_id;

  IF p_new_status IN ('completed', 'cancelled') AND v_car_id IS NOT NULL THEN
    UPDATE cars
      SET operational_status = 'available', updated_at = now()
      WHERE id = v_car_id;
  END IF;

  INSERT INTO request_history (request_id, from_status, to_status, changed_by, notes)
    VALUES (p_request_id, v_current_status, p_new_status, auth.uid(), p_notes);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
