BEGIN;

SET search_path = public, pg_catalog;

-- Interactive analyses on suspend-capable operators can be suspended and
-- resumed. Their time limit pauses while they're suspended, and suspended time
-- isn't billed.
ALTER TABLE IF EXISTS ONLY jobs
    ADD IF NOT EXISTS suspended_at timestamp,
    ADD IF NOT EXISTS time_limit_remaining interval,
    ADD IF NOT EXISTS suspended_duration interval NOT NULL DEFAULT '0';

COMMENT ON COLUMN jobs.suspended_at IS
    'When the current suspension began; NULL unless the analysis is suspended.';
COMMENT ON COLUMN jobs.time_limit_remaining IS
    'Time left on the time limit while it is paused by a suspension; NULL when the clock is running or the time limit had already passed.';
COMMENT ON COLUMN jobs.suspended_duration IS
    'Total time the analysis has spent suspended, excluded from its resource usage.';

COMMIT;
