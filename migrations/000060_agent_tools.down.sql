BEGIN;

SET search_path = public, pg_catalog;

ALTER TABLE IF EXISTS ONLY tools
    DROP CONSTRAINT IF EXISTS tools_agent_pinned_and_interactive,
    DROP CONSTRAINT IF EXISTS tools_container_image_digest_format,
    DROP COLUMN IF EXISTS container_image_digest;

-- Fails while agent tools still exist, rather than leaving them without a type.
DELETE FROM tool_types WHERE id = '79A85926-12C5-4F6E-8AEE-1FDBAF392770';

COMMIT;
