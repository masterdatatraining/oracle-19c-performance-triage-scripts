-- =============================================================================
-- 07_spm_baselines_audit.sql
-- Purpose : Audit SQL Plan Management (SPM) baselines — enabled, accepted, fixed
-- Safety  : 100% Read-Only (DBA_SQL_PLAN_BASELINES) — Safe for Standard & Enterprise
-- Part of : Oracle 19c Performance Triage Scripts (MasterDataTraining)
-- Full 41-Lesson AI Mentor Guide + Free Sample PDF:
--   https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=sql_header&utm_campaign=19c_triage_repo
-- =============================================================================

SET LINESIZE 190 PAGESIZE 100
COLUMN sql_handle FORMAT A24
COLUMN plan_name  FORMAT A34
COLUMN origin     FORMAT A22
COLUMN enabled    FORMAT A7
COLUMN accepted   FORMAT A8
COLUMN fixed      FORMAT A5
COLUMN last_exec  FORMAT A19

SELECT sql_handle,
       plan_name,
       origin,
       enabled,
       accepted,
       fixed,
       TO_CHAR(last_executed, 'YYYY-MM-DD HH24:MI:SS') AS last_exec
FROM   dba_sql_plan_baselines
ORDER  BY last_executed DESC NULLS LAST, created DESC
FETCH  FIRST 30 ROWS ONLY;
