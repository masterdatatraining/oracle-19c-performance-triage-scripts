# Oracle 19c Performance Triage Scripts (Production-Safe, Read-Only)

![Oracle 19c](https://img.shields.io/badge/Oracle%20Database-19c-F59E0B?style=flat-square&logo=oracle&logoColor=white)
![Read-Only Safe](https://img.shields.io/badge/Queries-100%25%20Read--Only-10B981?style=flat-square)
![1Z0-084 Aligned](https://img.shields.io/badge/1Z0--084-Aligned-06B6D4?style=flat-square)
![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=flat-square)

Battle-tested, **100% read-only SQL diagnostic scripts** for Oracle Database 19c performance incidents. Built for working DBAs who need fast, hypothesis-driven triage at 3 a.m. without guessing or running risky changes in production.

> **Want the complete structured method behind these scripts?**
> Grab the **free 2-page Oracle 19c Syllabus & CPU/ASH Sample Triage PDF** (or explore all **41 production lessons + 96 original questions + Bring-Your-Own-AI Mentor** — English & Portuguese included, zero Docker/VM required):
> **[Download Free Sample PDF & Explore Oracle 19c Performance in Practice →](https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=readme_top&utm_campaign=19c_triage_repo)**

---

## The 4-Step 3 A.M. Triage Order

When CPU hits 94% or latency spikes after a nightly stats job, avoid knee-jerk actions like blindly rebuilding indexes or setting `CURSOR_SHARING=FORCE` instance-wide. Follow evidence in order:

```text
1. Time Model & Waits  -->  Separate DB CPU vs. hard parse vs. I/O & lock waits
2. Active Blockers     -->  Isolate the exact SQL_ID and blocking_session (ASH or V$SESSION)
3. Plan & Memory Proof -->  Check plan flips (V$SQL / DBMS_XPLAN), literal storms, or PGA/TEMP spills
4. Safe Stabilization  -->  Verify remediation (SPM Baseline, bind variables, stats) before touching global params
```

---

## Included SQL Scripts (`scripts/`)

Every query in this repository is strictly `SELECT`-only (zero DDL/DML).

| # | Script | What It Diagnoses | Licensing Note |
| :- | :--- | :--- | :--- |
| 01 | [`01_time_model_cpu_vs_parse.sql`](scripts/01_time_model_cpu_vs_parse.sql) | Separates `DB CPU`, `DB time`, and `hard parse elapsed time` | Standard & Enterprise |
| 02 | [`02_top_wait_events.sql`](scripts/02_top_wait_events.sql) | Top 20 non-idle instance wait events with average wait latency (ms) | Standard & Enterprise |
| 03 | [`03_ash_active_blockers_15m.sql`](scripts/03_ash_active_blockers_15m.sql) | Top active `SQL_ID`s, wait events & `blocking_session` over the last 15 min | **Diagnostics Pack** |
| 04 | [`04_live_lock_tree_no_diag_pack.sql`](scripts/04_live_lock_tree_no_diag_pack.sql) | Live hierarchical blocker-to-waiter session tree (`CONNECT BY`) | Standard & Enterprise |
| 05 | [`05_sql_plan_flips_and_xplan.sql`](scripts/05_sql_plan_flips_and_xplan.sql) | Detects `SQL_ID`s with multiple `plan_hash_value`s & elapsed-time swings | Standard & Enterprise |
| 06 | [`06_shared_pool_hard_parse_literals.sql`](scripts/06_shared_pool_hard_parse_literals.sql) | Finds literal SQL storms via `FORCE_MATCHING_SIGNATURE` in `V$SQLAREA` | Standard & Enterprise |
| 07 | [`07_spm_baselines_audit.sql`](scripts/07_spm_baselines_audit.sql) | Audits enabled, accepted, and fixed SQL Plan Management (SPM) baselines | Standard & Enterprise |
| 08 | [`08_buffer_cache_io_latency.sql`](scripts/08_buffer_cache_io_latency.sql) | Single-block vs. multi-block I/O wait latency and top physical-read datafiles | Standard & Enterprise |
| 09 | [`09_pga_and_temp_spill_check.sql`](scripts/09_pga_and_temp_spill_check.sql) | Checks PGA over-allocation, cache hit ratio & active `TEMP` tablespace hogs | Standard & Enterprise |
| 10 | [`10_inmemory_column_store_status.sql`](scripts/10_inmemory_column_store_status.sql) | Inspects In-Memory Column Store pools, population status & compression ratio | **Database In-Memory** |

---

## Quick Usage (SQL*Plus or SQLcl)

```bash
git clone https://github.com/masterdatatraining/oracle-19c-performance-triage-scripts.git
cd oracle-19c-performance-triage-scripts

sqlplus / as sysdba @scripts/01_time_model_cpu_vs_parse.sql
```

> **Standard Edition reminder:** Never query `V$ACTIVE_SESSION_HISTORY` or `DBA_HIST_*` views unless your database is licensed for the Oracle Diagnostics Pack. Use [`04_live_lock_tree_no_diag_pack.sql`](scripts/04_live_lock_tree_no_diag_pack.sql) and Statspack instead.

---

## Pairing These Scripts With Your Everyday AI (Bring Your Own AI)

Scripts give you raw numbers. What separates a Principal DBA from a script runner is **how you test hypotheses before making a change**.

See [`docs/sample-ai-mentor-workflow.md`](docs/sample-ai-mentor-workflow.md) for a walkthrough on using **ChatGPT, Claude, Cursor, or VS Code Copilot** as a strict diagnostic mentor that challenges weak hypotheses instead of handing out blind copy-paste fixes.

---

## Go Deeper: Complete Hands-On Training Tracks

Created by **Walter Santos** (Senior Oracle DBA & Architect, MasterDataTraining):

| Track | Best For | Highlights | Link |
| :--- | :--- | :--- | :--- |
| **Oracle 19c Performance in Practice (AI Mentor Edition)** | Production 19c DBAs & 1Z0-084 prep | **41 symptom-first lessons**, **96 original questions**, Bring Your Own AI Mentor, **zero heavy Docker/VM needed**, EN & PT included | **[Explore 19c + Free Sample PDF →](https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=readme_table&utm_campaign=19c_triage_repo)** |
| **Oracle AI Database 26ai Hands-On Bootcamp** | DBAs preparing for next-gen 26ai | **20 runbooks**, **11 local Docker failure labs** (True Cache, AI Vector Search, Lock-Free Reservations, SQL Firewall) + AI Mentor | **[Explore 26ai Bootcamp →](https://oracle-26ai-landing-page.vercel.app/?utm_source=github&utm_medium=readme_table&utm_campaign=19c_triage_repo)** |

---

## Disclaimer & License

- **Independent material:** This repository is maintained by MasterDataTraining and is not affiliated with, sponsored by, or endorsed by Oracle Corporation. Oracle and Oracle Database are registered trademarks of Oracle Corporation.
- **License:** [MIT License](LICENSE). Star this repo if these scripts saved you time during a production incident!
