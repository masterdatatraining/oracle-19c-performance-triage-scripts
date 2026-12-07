-- =============================================================================
-- 02_top_wait_events.sql
-- Purpose : Top non-idle instance wait events ordered by total time waited
-- Safety  : 100% Read-Only (V$SYSTEM_EVENT) — Safe for Standard & Enterprise
-- Part of : Oracle 19c Performance Triage Scripts (MasterDataTraining)
-- Full 41-Lesson AI Mentor Guide + Free Sample PDF:
--   https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=sql_header&utm_campaign=19c_triage_repo
-- =============================================================================

SET LINESIZE 180 PAGESIZE 100
COLUMN wait_class    FORMAT A20
COLUMN event         FORMAT A48
COLUMN total_waits   FORMAT 999,999,999,990
COLUMN time_waited_s FORMAT 999,999,990.99
COLUMN avg_wait_ms   FORMAT 999,990.99

SELECT wait_class,
       event,
       total_waits,
       ROUND(time_waited_micro / 1e6, 2) AS time_waited_s,
       ROUND((time_waited_micro / NULLIF(total_waits, 0)) / 1000, 2) AS avg_wait_ms
FROM   v$system_event
WHERE  wait_class <> 'Idle'
ORDER  BY time_waited_micro DESC
FETCH  FIRST 20 ROWS ONLY;
