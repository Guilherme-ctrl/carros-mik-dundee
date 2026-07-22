-- Enable pg_net so net.http_post is available for async HTTP calls from triggers.
CREATE EXTENSION IF NOT EXISTS pg_net;

-- Recreate both trigger functions with exception handling so a webhook failure
-- never rolls back the triggering transaction (e.g. driver updating mission status).

CREATE OR REPLACE FUNCTION public.fn_webhook_request_assigned()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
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
  EXCEPTION WHEN OTHERS THEN
    NULL; -- swallow HTTP errors; never block the main transaction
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
  EXCEPTION WHEN OTHERS THEN
    NULL;
  END;
  RETURN NEW;
END;
$$;
