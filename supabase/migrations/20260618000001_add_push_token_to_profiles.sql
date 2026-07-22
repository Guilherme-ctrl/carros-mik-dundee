-- push_tokens stores FCM device tokens per user.
-- profiles VIEW is extended with push_token via LEFT JOIN so the
-- Edge Function can fetch both name and token in a single query.

CREATE TABLE IF NOT EXISTS public.push_tokens (
  user_id    uuid        PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  push_token text        NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.push_tokens ENABLE ROW LEVEL SECURITY;

CREATE POLICY "push_tokens_self"
  ON public.push_tokens
  FOR ALL
  TO authenticated
  USING  (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- Rebuild profiles view to include push_token.
CREATE OR REPLACE VIEW public.profiles AS
  SELECT
    u.id,
    u.raw_user_meta_data->>'name' AS name,
    pt.push_token
  FROM auth.users u
  LEFT JOIN public.push_tokens pt ON pt.user_id = u.id;

GRANT SELECT ON public.profiles TO authenticated;
