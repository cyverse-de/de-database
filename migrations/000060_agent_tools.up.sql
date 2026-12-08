BEGIN;

SET search_path = public, pg_catalog;

-- Agent tools are interactive tools that run in suspendable sandboxes on
-- substrate-operator. Services refer to the type by this fixed ID.
INSERT INTO tool_types (id, name, label, description, hidden, notification_type_id)
SELECT '79A85926-12C5-4F6E-8AEE-1FDBAF392770', 'agent', 'Agent tools.',
       'AI agents that run in suspendable sandboxes.', false, nt.id
FROM notification_types nt
WHERE nt.name = 'analysis'
ON CONFLICT DO NOTHING;

-- The digest an agent tool's image tag resolved to when the tool was saved.
-- It's per tool rather than on container_images because those rows are shared
-- between tools.
ALTER TABLE IF EXISTS ONLY tools
    ADD IF NOT EXISTS container_image_digest text;

-- ADD CONSTRAINT has no IF NOT EXISTS guard, so check pg_constraint to keep
-- the migration idempotent.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'tools_container_image_digest_format'
    ) THEN
        ALTER TABLE tools
            ADD CONSTRAINT tools_container_image_digest_format
            CHECK (container_image_digest IS NULL OR container_image_digest ~ '^sha256:[0-9a-f]{64}$');
    END IF;

    -- An agent runs its image by digest only, and is launched like any other
    -- interactive tool.
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'tools_agent_pinned_and_interactive'
    ) THEN
        ALTER TABLE tools
            ADD CONSTRAINT tools_agent_pinned_and_interactive
            CHECK (tool_type_id <> '79A85926-12C5-4F6E-8AEE-1FDBAF392770'
                   OR (container_image_digest IS NOT NULL AND interactive));
    END IF;
END$$;

COMMIT;
