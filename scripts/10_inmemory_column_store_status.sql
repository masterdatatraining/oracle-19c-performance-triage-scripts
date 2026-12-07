-- =============================================================================
-- 10_inmemory_column_store_status.sql
-- Purpose : Inspect Oracle 19c In-Memory Column Store pools & populated segments
-- Safety  : 100% Read-Only (V$INMEMORY_AREA, V$IM_SEGMENTS)
-- Part of : Oracle 19c Performance Triage Scripts (MasterDataTraining)
-- Full 41-Lesson AI Mentor Guide + Free Sample PDF:
--   https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=sql_header&utm_campaign=19c_triage_repo
-- =============================================================================

SET LINESIZE 180 PAGESIZE 100
COLUMN pool        FORMAT A20
COLUMN alloc_mb    FORMAT 999,990.99
COLUMN used_mb     FORMAT 999,990.99
COLUMN populate_st FORMAT A18

PROMPT === In-Memory Area Pool Utilization ===
SELECT pool,
       ROUND(alloc_bytes / (1024 * 1024), 2) AS alloc_mb,
       ROUND(used_bytes  / (1024 * 1024), 2) AS used_mb,
       populate_status AS populate_st
FROM   v$inmemory_area;

PROMPT === Populated In-Memory Segments & Compression Ratio ===
COLUMN owner           FORMAT A18
COLUMN segment_name    FORMAT A32
COLUMN orig_mb         FORMAT 999,990.99
COLUMN inmemory_mb     FORMAT 999,990.99
COLUMN comp_ratio      FORMAT 990.99
COLUMN populate_status FORMAT A16

SELECT owner,
       segment_name,
       ROUND(bytes / (1024 * 1024), 2) AS orig_mb,
       ROUND(inmemory_size / (1024 * 1024), 2) AS inmemory_mb,
       ROUND(bytes / NULLIF(inmemory_size, 0), 2) AS comp_ratio,
       populate_status
FROM   v$im_segments
ORDER  BY inmemory_size DESC
FETCH  FIRST 20 ROWS ONLY;
