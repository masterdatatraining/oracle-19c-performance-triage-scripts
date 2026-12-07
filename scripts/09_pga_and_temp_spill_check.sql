-- =============================================================================
-- 09_pga_and_temp_spill_check.sql
-- Purpose : Inspect PGA memory health, active workarea spills, and TEMP consumers
-- Safety  : 100% Read-Only (V$PGASTAT, V$TEMPSEG_USAGE, V$SESSION)
-- Part of : Oracle 19c Performance Triage Scripts (MasterDataTraining)
-- Full 41-Lesson AI Mentor Guide + Free Sample PDF:
--   https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=sql_header&utm_campaign=19c_triage_repo
-- =============================================================================

SET LINESIZE 180 PAGESIZE 100
COLUMN name  FORMAT A48
COLUMN value FORMAT 999,999,999,990.99
COLUMN unit  FORMAT A10

PROMPT === PGA Health Summary ===
SELECT name,
       CASE WHEN unit = 'bytes' THEN ROUND(value / (1024 * 1024), 2) ELSE value END AS value,
       CASE WHEN unit = 'bytes' THEN 'MB' ELSE NVL(unit, 'count') END AS unit
FROM   v$pgastat
WHERE  name IN (
           'aggregate PGA target parameter',
           'aggregate PGA auto target',
           'total PGA inuse',
           'total PGA allocated',
           'maximum PGA allocated',
           'over allocation count',
           'cache hit percentage'
       );

PROMPT === Top Active Temporary Tablespace Consumers ===
COLUMN username   FORMAT A18
COLUMN sql_id     FORMAT A15
COLUMN tablespace FORMAT A18
COLUMN segtype    FORMAT A12
COLUMN temp_mb    FORMAT 999,990.99

SELECT s.sid,
       s.username,
       u.sql_id,
       u.tablespace,
       u.segtype,
       ROUND((u.blocks * p.value) / (1024 * 1024), 2) AS temp_mb
FROM   v$tempseg_usage u
JOIN   v$session s ON s.saddr = u.session_addr
CROSS  JOIN (SELECT TO_NUMBER(value) AS value FROM v$parameter WHERE name = 'db_block_size') p
ORDER  BY temp_mb DESC
FETCH  FIRST 15 ROWS ONLY;
