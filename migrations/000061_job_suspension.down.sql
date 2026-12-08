BEGIN;

SET search_path = public, pg_catalog;

ALTER TABLE IF EXISTS ONLY jobs
    DROP IF EXISTS suspended_at,
    DROP IF EXISTS time_limit_remaining,
    DROP IF EXISTS suspended_duration;

COMMIT;
