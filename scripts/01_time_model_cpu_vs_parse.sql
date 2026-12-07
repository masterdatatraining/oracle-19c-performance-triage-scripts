-- =============================================================================
-- 01_time_model_cpu_vs_parse.sql
-- Purpose : Separate DB CPU, total DB time, and hard parse overhead in Oracle 19c
-- Safety  : 100% Read-Only (V$SYS_TIME_MODEL) — Safe for Standard & Enterprise
-- Part of : Oracle 19c Performance Triage Scripts (MasterDataTraining)
-- Full 41-Lesson AI Mentor Guide + Free Sample PDF:
--   https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=sql_header&utm_campaign=19c_triage_repo
-- =============================================================================

SET LINESIZE 160 PAGESIZE 100
COLUMN stat_name FORMAT A45
COLUMN seconds   FORMAT 999,999,990.99
COLUMN pct_db_time FORMAT 990.99

WITH db_time AS (
    SELECT value AS total_db_time
    FROM   v$sys_time_model
    WHERE  stat_name = 'DB time'
)
SELECT tm.stat_name,
       ROUND(tm.value / 1e6, 2) AS seconds,
       ROUND((tm.value / NULLIF(dt.total_db_time, 0)) * 100, 2) AS pct_db_time
FROM   v$sys_time_model tm
CROSS  JOIN db_time dt
WHERE  tm.stat_name IN (
           'DB time',
           'DB CPU',
           'sql execute elapsed time',
           'parse time elapsed',
           'hard parse elapsed time',
           'hard parse (sharing criteria) elapsed time',
           'hard parse (bind mismatch) elapsed time',
           'failed parse elapsed time',
           'PL/SQL execution elapsed time',
           'connection management call elapsed time'
       )
ORDER  BY tm.value DESC;
