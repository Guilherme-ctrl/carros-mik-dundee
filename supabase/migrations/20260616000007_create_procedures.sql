-- notifications table (required by assignment notification flow — spec 008/012)
CREATE TYPE notification_type AS ENUM (
  'mission_assigned', 'status_updated', 'comment_added'
);

CREATE TABLE notifications (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  request_id  UUID REFERENCES requests(id) ON DELETE SET NULL,
  type        notification_type NOT NULL,
  title       TEXT NOT NULL,
  body        TEXT NOT NULL,
  read_at     TIMESTAMPTZ,
  created_at  TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

CREATE INDEX notifications_user_id_idx ON notifications (user_id, created_at DESC);

-- Each user sees only their own notifications
CREATE POLICY "notifications_own" ON notifications
  FOR ALL USING (user_id = auth.uid());

-- ─────────────────────────────────────────────────────────────────────────────
-- assign_car_to_request
--
-- Atomically: locks the car row (SELECT FOR UPDATE) to prevent race conditions,
-- then sets car → on_mission and request → car_assigned in the same transaction.
-- Raises an exception if the car is no longer available by the time the lock
-- is acquired (handles concurrent assignments from two operators).
-- ─────────────────────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION assign_car_to_request(p_request_id UUID, p_car_id UUID)
RETURNS VOID AS $$
DECLARE
  v_from_status request_status;
BEGIN
  -- Lock the car row; raises implicit serialization error if car row doesn't
  -- match 'available' — prevents two operators assigning the same car.
  PERFORM id FROM cars
    WHERE id = p_car_id AND operational_status = 'available'
    FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Car is not available';
  END IF;

  SELECT status INTO v_from_status FROM requests WHERE id = p_request_id;

  UPDATE cars
    SET operational_status = 'on_mission', updated_at = now()
    WHERE id = p_car_id;

  UPDATE requests
    SET status = 'car_assigned', assigned_car_id = p_car_id, updated_at = now()
    WHERE id = p_request_id;

  INSERT INTO request_history (request_id, from_status, to_status, changed_by)
  VALUES (p_request_id, v_from_status, 'car_assigned', auth.uid());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ─────────────────────────────────────────────────────────────────────────────
-- is_valid_transition — spec 009
--
-- Immutable truth-table of allowed status transitions.
-- ─────────────────────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION is_valid_transition(from_s request_status, to_s request_status)
RETURNS BOOLEAN AS $$
  SELECT (from_s, to_s) IN (
    ('open',         'under_review'),
    ('open',         'car_assigned'),
    ('open',         'cancelled'),
    ('under_review', 'car_assigned'),
    ('under_review', 'cancelled'),
    ('car_assigned', 'on_the_way'),
    ('car_assigned', 'cancelled'),
    ('on_the_way',   'on_site'),
    ('on_site',      'returning'),
    ('on_site',      'completed'),
    ('returning',    'completed')
  );
$$ LANGUAGE SQL IMMUTABLE;

-- ─────────────────────────────────────────────────────────────────────────────
-- update_request_status — spec 009
--
-- Validates the transition, updates the request, releases the car on terminal
-- states, and records the change in request_history — all in one transaction.
-- ─────────────────────────────────────────────────────────────────────────────
ALTER TABLE request_history ADD COLUMN IF NOT EXISTS notes TEXT;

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

  -- Release the assigned car when the mission reaches a terminal state
  IF p_new_status IN ('completed', 'cancelled') AND v_car_id IS NOT NULL THEN
    UPDATE cars
      SET operational_status = 'available', updated_at = now()
      WHERE id = v_car_id;
  END IF;

  INSERT INTO request_history (request_id, from_status, to_status, changed_by, notes)
    VALUES (p_request_id, v_current_status, p_new_status, auth.uid(), p_notes);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ─────────────────────────────────────────────────────────────────────────────
-- reassign_car
--
-- Releases the previously assigned car (sets it back to 'available') then
-- assigns the new car atomically. Both car rows are locked before any update.
-- ─────────────────────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION reassign_car(p_request_id UUID, p_new_car_id UUID)
RETURNS VOID AS $$
DECLARE
  v_old_car_id  UUID;
  v_from_status request_status;
BEGIN
  SELECT assigned_car_id, status INTO v_old_car_id, v_from_status
    FROM requests WHERE id = p_request_id;

  -- Lock old car first (if any) to avoid partial-update inconsistency
  IF v_old_car_id IS NOT NULL THEN
    PERFORM id FROM cars WHERE id = v_old_car_id FOR UPDATE;
  END IF;

  -- Lock and validate new car
  PERFORM id FROM cars
    WHERE id = p_new_car_id AND operational_status = 'available'
    FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Car is not available';
  END IF;

  -- Release old car
  IF v_old_car_id IS NOT NULL THEN
    UPDATE cars SET operational_status = 'available', updated_at = now()
      WHERE id = v_old_car_id;
  END IF;

  -- Assign new car
  UPDATE cars SET operational_status = 'on_mission', updated_at = now()
    WHERE id = p_new_car_id;

  UPDATE requests
    SET assigned_car_id = p_new_car_id, updated_at = now()
    WHERE id = p_request_id;

  INSERT INTO request_history (request_id, from_status, to_status, changed_by)
  VALUES (p_request_id, v_from_status, 'car_assigned', auth.uid());
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
