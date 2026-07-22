-- T22.1: outcome enum and column
CREATE TYPE request_outcome AS ENUM ('found', 'not_found');
ALTER TABLE requests ADD COLUMN outcome request_outcome;

-- T22.1: extend notification_type for outcome notifications
ALTER TYPE notification_type ADD VALUE IF NOT EXISTS 'outcome_set';

-- T22.2: driver can update outcome on their active assigned missions
CREATE POLICY "requests_outcome_driver" ON requests
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM cars
      WHERE cars.id = requests.assigned_car_id
        AND cars.driver_user_id = auth.uid()
    )
    AND status NOT IN ('completed', 'cancelled')
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM cars
      WHERE cars.id = requests.assigned_car_id
        AND cars.driver_user_id = auth.uid()
    )
  );

-- T22.4 helper: atomically set outcome=found, status=completed, release car, insert history
CREATE OR REPLACE FUNCTION set_mission_outcome_found(
  p_request_id     UUID,
  p_driver_user_id UUID
)
RETURNS VOID AS $$
DECLARE
  v_assigned_car_id UUID;
  v_from_status     request_status;
  v_driver_user_id  UUID;
BEGIN
  SELECT assigned_car_id, status
    INTO v_assigned_car_id, v_from_status
    FROM requests WHERE id = p_request_id FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Solicitação não encontrada';
  END IF;

  IF v_from_status IN ('completed', 'cancelled') THEN
    RAISE EXCEPTION 'Missão já encerrada';
  END IF;

  SELECT driver_user_id INTO v_driver_user_id
    FROM cars WHERE id = v_assigned_car_id;

  IF v_driver_user_id IS DISTINCT FROM p_driver_user_id THEN
    RAISE EXCEPTION 'Não autorizado';
  END IF;

  UPDATE requests
    SET outcome = 'found', status = 'completed', updated_at = now()
    WHERE id = p_request_id;

  IF v_assigned_car_id IS NOT NULL THEN
    UPDATE cars
      SET operational_status = 'available', updated_at = now()
      WHERE id = v_assigned_car_id;
  END IF;

  INSERT INTO request_history (request_id, from_status, to_status, changed_by, notes)
    VALUES (p_request_id, v_from_status, 'completed', p_driver_user_id, 'Achei');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- T22.5: webhook trigger fires when outcome changes
CREATE OR REPLACE FUNCTION public.fn_webhook_outcome_set()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  IF (NEW.outcome IS DISTINCT FROM OLD.outcome) AND NEW.outcome IS NOT NULL THEN
    BEGIN
      PERFORM net.http_post(
        url         := 'https://fxsyskhljkxtyyghdkra.supabase.co/functions/v1/on-outcome-set',
        body        := jsonb_build_object(
                         'type',       TG_OP,
                         'table',      TG_TABLE_NAME,
                         'schema',     TG_TABLE_SCHEMA,
                         'record',     to_jsonb(NEW),
                         'old_record', to_jsonb(OLD)
                       ),
        headers     := '{"Content-Type":"application/json"}'::jsonb,
        timeout_milliseconds := 5000
      );
    EXCEPTION WHEN OTHERS THEN
      NULL;
    END;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_outcome_set_webhook ON public.requests;
CREATE TRIGGER on_outcome_set_webhook
  AFTER UPDATE ON public.requests
  FOR EACH ROW
  EXECUTE FUNCTION public.fn_webhook_outcome_set();
