-- =============================================================================
-- 05_sql_plan_flips_and_xplan.sql
-- Purpose : Find SQL_IDs with multiple plan hash values (plan flips) & varying elapsed time
-- Safety  : 100% Read-Only (V$SQL) — Safe for Standard & Enterprise
-- Tip     : Once you find a suspicious SQL_ID, inspect its real plan with:
--           SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR('<sql_id>', NULL, 'ALLSTATS LAST +PEEKED_BINDS +OUTLINE'));
-- Part of : Oracle 19c Performance Triage Scripts (MasterDataTraining)
-- Full 41-Lesson AI Mentor Guide + Free Sample PDF:
--   https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=sql_header&utm_campaign=19c_triage_repo
-- =============================================================================

SET LINESIZE 180 PAGESIZE 100
COLUMN sql_id        FORMAT A15
COLUMN plan_hash_val FORMAT 999999999999
COLUMN executions    FORMAT 999,999,990
COLUMN avg_ela_ms    FORMAT 999,990.99
COLUMN avg_lio       FORMAT 999,999,990
COLUMN avg_pio       FORMAT 999,999,990

WITH multi_plan_sql AS (
    SELECT sql_id
    FROM   v$sql
    WHERE  executions > 0
    GROUP  BY sql_id
    HAVING COUNT(DISTINCT plan_hash_value) > 1
)
SELECT s.sql_id,
       s.plan_hash_value AS plan_hash_val,
       SUM(s.executions) AS executions,
       ROUND(SUM(s.elapsed_time) / NULLIF(SUM(s.executions), 0) / 1000, 2) AS avg_ela_ms,
       ROUND(SUM(s.buffer_gets)  / NULLIF(SUM(s.executions), 0), 0) AS avg_lio,
       ROUND(SUM(s.disk_reads)   / NULLIF(SUM(s.executions), 0), 0) AS avg_pio
FROM   v$sql s
JOIN   multi_plan_sql m ON m.sql_id = s.sql_id
WHERE  s.executions > 0
GROUP  BY s.sql_id, s.plan_hash_value
ORDER  BY s.sql_id, avg_ela_ms DESC
FETCH  FIRST 40 ROWS ONLY;
