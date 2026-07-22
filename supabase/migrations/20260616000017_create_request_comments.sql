CREATE TABLE request_comments (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id  UUID NOT NULL REFERENCES requests(id) ON DELETE CASCADE,
  author_id   UUID NOT NULL REFERENCES auth.users(id),
  author_name TEXT NOT NULL DEFAULT '',
  content     TEXT NOT NULL CHECK (char_length(content) > 0),
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE request_comments ENABLE ROW LEVEL SECURITY;

CREATE INDEX request_comments_request_id_idx ON request_comments (request_id, created_at ASC);

-- Populate author_name from profiles at insert time (RN-14.5)
CREATE OR REPLACE FUNCTION fill_comment_author_name()
RETURNS TRIGGER AS $$
BEGIN
  SELECT name INTO NEW.author_name FROM public.profiles WHERE id = auth.uid();
  IF NEW.author_name IS NULL OR NEW.author_name = '' THEN
    NEW.author_name := 'Usuário';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER request_comments_fill_author
  BEFORE INSERT ON request_comments
  FOR EACH ROW EXECUTE FUNCTION fill_comment_author_name();

-- SELECT: any authenticated user (same visibility as requests)
CREATE POLICY "comments_select_authenticated" ON request_comments
  FOR SELECT USING (auth.uid() IS NOT NULL);

-- INSERT: central staff can comment on any request
CREATE POLICY "comments_insert_central" ON request_comments
  FOR INSERT WITH CHECK (
    get_user_role() IN ('central_admin', 'central_operator')
    AND author_id = auth.uid()
  );

-- INSERT: leader can comment on own requests
CREATE POLICY "comments_insert_leader" ON request_comments
  FOR INSERT WITH CHECK (
    get_user_role() = 'table_leader'
    AND author_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM requests
      WHERE id = request_id AND leader_user_id = auth.uid()
    )
  );

-- INSERT: driver can comment on missions assigned to their car
CREATE POLICY "comments_insert_driver" ON request_comments
  FOR INSERT WITH CHECK (
    get_user_role() = 'driver'
    AND author_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM requests r
      JOIN cars c ON c.id = r.assigned_car_id
      WHERE r.id = request_id AND c.driver_user_id = auth.uid()
    )
  );

-- Add to realtime publication
DO $$ BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.request_comments;
EXCEPTION WHEN others THEN NULL;
END $$;

ALTER TABLE public.request_comments REPLICA IDENTITY FULL;
