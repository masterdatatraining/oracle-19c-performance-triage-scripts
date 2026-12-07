-- =============================================================================
-- 04_live_lock_tree_no_diag_pack.sql
-- Purpose : Show live blocking chains without requiring Oracle Diagnostics Pack
-- Safety  : 100% Read-Only (V$SESSION) — Safe for Standard Edition & Enterprise
-- Part of : Oracle 19c Performance Triage Scripts (MasterDataTraining)
-- Full 41-Lesson AI Mentor Guide + Free Sample PDF:
--   https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=sql_header&utm_campaign=19c_triage_repo
-- =============================================================================

SET LINESIZE 190 PAGESIZE 100
COLUMN sid_tree   FORMAT A20
COLUMN username   FORMAT A18
COLUMN status     FORMAT A10
COLUMN sql_id     FORMAT A15
COLUMN event      FORMAT A38
COLUMN wait_sec   FORMAT 999,990
COLUMN program    FORMAT A30

SELECT LPAD(' ', (LEVEL - 1) * 2) || sid || ',' || serial# AS sid_tree,
       username,
       status,
       sql_id,
       event,
       seconds_in_wait AS wait_sec,
       SUBSTR(program, 1, 30) AS program
FROM   v$session
WHERE  blocking_session IS NOT NULL
   OR  sid IN (SELECT blocking_session FROM v$session WHERE blocking_session IS NOT NULL)
CONNECT BY PRIOR sid = blocking_session
START WITH blocking_session IS NULL;
