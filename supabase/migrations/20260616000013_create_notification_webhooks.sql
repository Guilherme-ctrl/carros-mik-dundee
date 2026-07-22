-- Creates trigger functions that POST webhook payloads to Edge Functions via pg_net.
-- Edge Functions are deployed with --no-verify-jwt so no auth header is needed.

CREATE OR REPLACE FUNCTION public.fn_webhook_request_assigned()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  PERFORM net.http_post(
    url         := 'https://wbltecjgbthahmhsgwah.supabase.co/functions/v1/on-request-assigned',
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
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_request_assigned_webhook ON public.requests;
CREATE TRIGGER on_request_assigned_webhook
  AFTER UPDATE ON public.requests
  FOR EACH ROW
  EXECUTE FUNCTION public.fn_webhook_request_assigned();

CREATE OR REPLACE FUNCTION public.fn_webhook_status_updated()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  PERFORM net.http_post(
    url         := 'https://wbltecjgbthahmhsgwah.supabase.co/functions/v1/on-status-updated',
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
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_status_updated_webhook ON public.requests;
CREATE TRIGGER on_status_updated_webhook
  AFTER UPDATE ON public.requests
  FOR EACH ROW
  EXECUTE FUNCTION public.fn_webhook_status_updated();
