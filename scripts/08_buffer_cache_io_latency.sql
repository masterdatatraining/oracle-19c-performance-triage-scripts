-- =============================================================================
-- 08_buffer_cache_io_latency.sql
-- Purpose : Diagnose single-block vs. multi-block I/O latency & top read datafiles
-- Safety  : 100% Read-Only (V$SYSTEM_EVENT, V$FILESTAT, V$DATAFILE)
-- Part of : Oracle 19c Performance Triage Scripts (MasterDataTraining)
-- Full 41-Lesson AI Mentor Guide + Free Sample PDF:
--   https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=sql_header&utm_campaign=19c_triage_repo
-- =============================================================================

SET LINESIZE 180 PAGESIZE 100
COLUMN event       FORMAT A40
COLUMN total_waits FORMAT 999,999,999,990
COLUMN avg_ms      FORMAT 999,990.99

PROMPT === Key Database I/O Wait Latencies ===
SELECT event,
       total_waits,
       ROUND((time_waited_micro / NULLIF(total_waits, 0)) / 1000, 2) AS avg_ms
FROM   v$system_event
WHERE  event IN (
           'db file sequential read',
           'db file scattered read',
           'direct path read',
           'direct path read temp',
           'direct path write temp',
           'log file parallel write',
           'log file sync'
       )
ORDER  BY time_waited_micro DESC;

PROMPT === Top 15 Datafiles by Physical Reads & Average Read Latency ===
COLUMN file_name FORMAT A65
COLUMN phyrds    FORMAT 999,999,999,990
COLUMN avg_rd_ms FORMAT 999,990.99

SELECT df.name AS file_name,
       fs.phyrds,
       ROUND((fs.readtim * 10) / NULLIF(fs.phyrds, 0), 2) AS avg_rd_ms
FROM   v$filestat fs
JOIN   v$datafile df ON df.file# = fs.file#
ORDER  BY fs.phyrds DESC
FETCH  FIRST 15 ROWS ONLY;
