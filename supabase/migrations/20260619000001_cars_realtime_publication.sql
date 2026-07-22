-- Add cars table to the supabase_realtime publication so that INSERT/UPDATE/DELETE
-- events are broadcast to subscribers (e.g. DashboardPage and CarsPage).
-- Without this the frontend subscription fires but receives no events.

DO $$ BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.cars;
EXCEPTION WHEN others THEN NULL;
END $$;

-- REPLICA IDENTITY FULL is required so UPDATE payloads include the full new row,
-- which the client needs to apply the diff without a refetch.
ALTER TABLE public.cars REPLICA IDENTITY FULL;
