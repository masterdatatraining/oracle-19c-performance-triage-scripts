# Sample AI Mentor Workflow: Diagnosing an Oracle 19c CPU Spike

Most DBAs paste a query output into ChatGPT or Claude and ask *"How do I fix this?"* — and get generic, sometimes risky advice like changing `CURSOR_SHARING=FORCE` or rebuilding indexes blindly.

A far better approach is turning your everyday AI (**Cursor, Claude, ChatGPT, or Copilot**) into a **Socratic Performance Mentor** that challenges your reasoning before you touch production.

---

## Example Triage Loop

### 1. Gather Evidence First (Read-Only)
Run:
- `scripts/01_time_model_cpu_vs_parse.sql`
- `scripts/03_ash_active_blockers_15m.sql` (or `04_live_lock_tree_no_diag_pack.sql` on Standard Edition)
- `scripts/05_sql_plan_flips_and_xplan.sql`

### 2. Formulate Your Hypothesis Before Asking for a Fix
Instead of asking *"give me the fix"*, state your hypothesis to your AI Mentor:

> *"Time Model shows `hard parse elapsed time` is only 4% of DB time, while `DB CPU` is 89%. ASH points to a single `SQL_ID` with two different `plan_hash_value`s after last night's stats job. I suspect a plan flip caused by bind peeking or histogram change. Before I create an SPM baseline, what should I inspect in `DBMS_XPLAN.DISPLAY_CURSOR` to prove it?"*

### 3. Validate & Stabilize Safely
- Confirm peeked binds and predicate selectivity (`ALLSTATS LAST +PEEKED_BINDS`).
- Load the verified good plan into **SQL Plan Management (SPM)** (`DBMS_SPM.LOAD_PLANS_FROM_CURSOR_CACHE`) instead of changing instance-wide parameters.
- Audit the baseline with `scripts/07_spm_baselines_audit.sql`.

---

## Want All 41 Production Lessons + 96 Original Questions + The Full AI Mentor Prompt?

- **41 symptom-first Oracle 19c performance lessons** (15-min self-paced sprints)
- **96 original scenario questions** covering all 16 official 1Z0-084 domains
- **Zero Docker or heavy VM setup required** — study anywhere, even on locked-down work laptops
- **English & Portuguese editions included**

**[Download the Free 2-Page Syllabus & Sample Triage PDF →](https://oracle-26ai-landing-page.vercel.app/19c-performance?utm_source=github&utm_medium=docs_workflow&utm_campaign=19c_triage_repo)**
