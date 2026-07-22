-- Add all tables that need cross-client Realtime (web + mobile) to the publication.
-- The supabase_realtime publication on this project is table-specific (not FOR ALL TABLES),
-- so each table must be added explicitly.

DO $$ BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.requests;
EXCEPTION WHEN others THEN NULL;
END $$;

DO $$ BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.request_history;
EXCEPTION WHEN others THEN NULL;
END $$;

DO $$ BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.car_locations;
EXCEPTION WHEN others THEN NULL;
END $$;

-- REPLICA IDENTITY FULL ensures UPDATE and DELETE payloads include the full old row,
-- which is required for client-side diffing and filter matching.
ALTER TABLE public.requests       REPLICA IDENTITY FULL;
ALTER TABLE public.request_history REPLICA IDENTITY FULL;
ALTER TABLE public.car_locations  REPLICA IDENTITY FULL;
