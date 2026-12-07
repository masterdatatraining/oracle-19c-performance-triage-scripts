-- =============================================================================
-- 03_ash_active_blockers_15m.sql
-- Purpose : Identify top active SQL_IDs, waits, and blocking sessions (last 15 min)
-- Safety  : 100% Read-Only (V$ACTIVE_SESSION_HISTORY)
-- License : Requires Oracle Diagnostics Pack (Enterprise Edition).
--           On Standard Edition, use 04_live_lock_tree_no_diag_pack.sql instead.
-- Part of : Oracle 19c Performance Triage Scripts (MasterDataTraining)
-- Full 41-Lesson AI Mentor Guide + Free Sample PDF:
--   https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=sql_header&utm_campaign=19c_triage_repo
-- =============================================================================

SET LINESIZE 180 PAGESIZE 100
COLUMN sql_id           FORMAT A15
COLUMN session_state    FORMAT A10
COLUMN event            FORMAT A42
COLUMN blocking_session FORMAT 999999
COLUMN samples          FORMAT 999,999
COLUMN pct_activity     FORMAT 990.99

WITH ash_15m AS (
    SELECT NVL(sql_id, 'NO_SQL_ID') AS sql_id,
           session_state,
           NVL(event, 'ON CPU') AS event,
           blocking_session,
           COUNT(*) AS samples
    FROM   v$active_session_history
    WHERE  sample_time > SYSDATE - (15 / 1440)
    GROUP  BY NVL(sql_id, 'NO_SQL_ID'),
              session_state,
              NVL(event, 'ON CPU'),
              blocking_session
),
total_s AS (
    SELECT SUM(samples) AS total_samples FROM ash_15m
)
SELECT a.sql_id,
       a.session_state,
       a.event,
       a.blocking_session,
       a.samples,
       ROUND((a.samples / NULLIF(t.total_samples, 0)) * 100, 2) AS pct_activity
FROM   ash_15m a
CROSS  JOIN total_s t
ORDER  BY a.samples DESC
FETCH  FIRST 20 ROWS ONLY;
