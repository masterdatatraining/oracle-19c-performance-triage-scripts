-- =============================================================================
-- 06_shared_pool_hard_parse_literals.sql
-- Purpose : Detect literal SQL storms flooding the Shared Pool (missing bind variables)
-- Safety  : 100% Read-Only (V$SQLAREA) — Safe for Standard & Enterprise
-- Part of : Oracle 19c Performance Triage Scripts (MasterDataTraining)
-- Full 41-Lesson AI Mentor Guide + Free Sample PDF:
--   https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=sql_header&utm_campaign=19c_triage_repo
-- =============================================================================

SET LINESIZE 180 PAGESIZE 100
COLUMN force_matching_signature FORMAT 99999999999999999999
COLUMN distinct_sql_ids         FORMAT 999,999
COLUMN total_executions         FORMAT 999,999,990
COLUMN total_sharable_mb        FORMAT 999,990.99
COLUMN sample_sql               FORMAT A75

SELECT force_matching_signature,
       COUNT(*) AS distinct_sql_ids,
       SUM(executions) AS total_executions,
       ROUND(SUM(sharable_mem) / (1024 * 1024), 2) AS total_sharable_mb,
       SUBSTR(MIN(sql_text), 1, 75) AS sample_sql
FROM   v$sqlarea
WHERE  force_matching_signature <> 0
   AND force_matching_signature <> exact_matching_signature
GROUP  BY force_matching_signature
HAVING COUNT(*) >= 10
ORDER  BY distinct_sql_ids DESC
FETCH  FIRST 20 ROWS ONLY;
