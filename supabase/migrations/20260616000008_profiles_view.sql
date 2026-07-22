-- Exposes auth.users names as a queryable view in the public schema.
-- Used by RequestTimeline to resolve changed_by UUIDs → display names.
-- The view runs as its owner (postgres) so it can read auth.users;
-- SELECT is granted to all authenticated users since names are not secret.
CREATE OR REPLACE VIEW public.profiles AS
  SELECT
    id,
    raw_user_meta_data->>'name' AS name
  FROM auth.users;

GRANT SELECT ON public.profiles TO authenticated;
