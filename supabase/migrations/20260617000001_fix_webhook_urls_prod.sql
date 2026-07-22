-- Fixes webhook trigger functions to call the correct (production) Edge Function URLs.
-- Migrations 13/14 hardcoded the sandbox URL (wbltecjgbthahmhsgwah); this corrects them for prod.

CREATE OR REPLACE FUNCTION public.fn_webhook_request_assigned()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  BEGIN
    PERFORM net.http_post(
      url         := 'https://fxsyskhljkxtyyghdkra.supabase.co/functions/v1/on-request-assigned',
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
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.fn_webhook_status_updated()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  BEGIN
    PERFORM net.http_post(
      url         := 'https://fxsyskhljkxtyyghdkra.supabase.co/functions/v1/on-status-updated',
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
  RETURN NEW;
END;
$$;
