-- ALTER TABLE from migration 007 never applied on remote because it came
-- after the is_valid_transition statement that failed.
ALTER TABLE request_history ADD COLUMN IF NOT EXISTS notes TEXT;
