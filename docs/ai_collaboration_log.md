# AI collaboration log

How AI (Claude, used through Claude Code with the Databricks CLI) was used in this project – and where human
judgement, verification and accountability came in. Kept honest on purpose: AI did much of the building;
the analyst framed the questions, made the judgement calls and checked the results.

**Key:** 🤖 AI did it · 🧑 analyst decided/did it · 🤝 together · ✅ verified by

| Date | Task | 🤖 AI did | 🧑 Analyst decided / did | Verification and what it caught |
|---|---|---|---|---|
| 2026-12-02 | Tooling | Installed and configured the Databricks CLI; set up the token securely | Chose the auth method; approved environment changes | ✅ `current-user me` returned the expected user |
| 2026-12-03 | Data profile (2.2) | Profiled all 232 columns in one query; checked skip logic, duplicates, blank rows | Reviewed findings | Caught: blanks stored as `' '`, 1,076 empty responses, `'Niether'` typo, non-answers inside scales |
| 2026-12-03 | Scope (1.2) | Explained scoping; proposed structure | Named the stakeholder and decision (Secretary; target wellbeing budget) | – |
| 2026-12-04 | Burnout KPI | Calculated the KPI under different denominators | Chose `q34` as the direct burnout measure | **Denominator choice changed the answer from 30.6% to 45.1%.** Analyst's first choice excluded neutral answers; corrected to "all valid answers" → 30.6% (n=144,583) |
| 2026-12-04 | Outcome vs drivers | Mapped analyst's ideas to questionnaire items | Brainstormed drivers (workload, priorities, clarity, support) | Caught **circular reasoning risk**: drivers can't also be used to measure burnout |
| 2026-12-06 | At-risk flag | Ran a sensitivity check of 4 support rules | Chose agency care (`q29d`) because the Secretary can act on it; wrote the limitation | Flag size ranged **2.0%–6.6%** with one rule change; final 5.9% (8,350 of 141,941). Hand-checks: totals add to 149,668; either = agency + supervisor − both |
| 2026-12-06 | Claims check | Posed which claims the flag supports | Identified the only valid claim (descriptive, not causal or program-evaluation) | – |
| 2026-12-06 | Driver SQL | Reviewed the analyst's query; reran it | Wrote the driver query (CTE + CASE) | **Silent bug:** `'Strongly Agree'` (capital A) matched no rows, no error – understated the gap (33.6 vs 58.1 points). Caught by reconciling to the known 44,234 burnt-out total |
| 2026-12-06 | Driver ranking | Ranked 5 drivers; flagged item direction (`q30d` reversed) and overlap | Chose the candidate drivers | First row matched the analyst's own query exactly |
| 2026-12-08 | Load check (2.1) | Compared table columns to the data dictionary | – | 232 = 232, same order |
| 2026-12-08 | Non-APS check | Compared questionnaire options, dictionary values and row count | – | AI first said `q4@` had no blanks; the query showed **10** – corrected. Conclusion unchanged (inference) |
| 2026-12-08 | DQ log review | Re-queried a small-group example before publishing | – | AI had quoted "Small × SES = 1" from a subset (blank rows only); the real count is **167** – corrected |
| 2026-12-08 | Silver layer (3.1) | Generated the cleaning SQL from the profiled answer sets (98 scales scored 0–100); built the table | Approved cleaning rules (DQ log) | Reconciled: 148,592 rows = 149,668 − 1,076; 44,234 burnt of 144,583 valid (unchanged); typo count 0; non-answers scored NULL. AI's first two generator versions had syntax bugs (comment swallowing a comma; empty shell variables) – caught by the failed build, fixed before any numbers were used |
| 2026-12-08 | Gold layer (3.4, 4.1–4.3) | Built burnout, at-risk, driver and wellbeing tables with n<10 suppression and ranking | Driver list: analyst's 5 candidates kept and flagged; AI proposed 22 more for review | Analyst's 5 drivers matched the earlier hand-written query exactly. AI noticed a 10-person "Not stated" group ranking #1 and excluded non-stated groups from ranking (still shown) |
| 2026-12-08 | At-risk base | Applied the analyst's definition literally (base = answered q34, q29d, q43) | – | Changed n from 141,941 to 142,221 (8,369 at risk, still 5.9%) – documented rather than silently changed |
| 2026-12-09 | Decisions (4.2) | Proposed gap vs reach ranking | **Chose to lead with gap**, grouped by theme; approved the 27-item driver list and the at-risk base | – |
| 2026-12-09 | Stats test (4.3) | Wrote `analysis/stats_tests.py` (chi-square, Cramér's V, risk difference CI, Cohen's h) | – | Showed demographic gaps are significant but **small** (V ≤ 0.08), while workload gaps are **large** (h ≈ 1.3) – the large-n risk in the plan, handled with effect sizes |
| 2026-12-09 | Power BI kit (M5) | Exported gold tables to CSV; wrote the build guide, DAX measures and QA list | Builds the dashboard in Power BI Desktop | QA numbers in the guide re-checked against the exported CSVs |
| 2026-12-09 | Engagement index (3.2–3.3) | Read the guide's item list from a page image (the PDF text layer missed it); mapped items to `q18`/`q19` codes; built `gold_engagement_by_group` | Supplied the Explanatory guide and 2025 results PDFs | **Reconciled 73.95 to the published 74** (n=145,110); all breakdowns sum to 145,110 |
| 2026-12-09 | 2025 comparison (6.1) | Transcribed 2025 figures with page refs; matched 61 items to 2026 codes word for word; wrote `analysis/compare_2025.py` | Asked that the denominator be checked before any change was claimed | Bounded the burnout change for rounding (+1.6 to +3.6); **flagged that 60 of 61 items dipping is a pattern to verify, not yet a finding** – needs the published 2026 report |
| 2026-12-09 | Validation vs published 2026 (6.1) | Matched 61 items to the 2026 Highlights Report; **caught its own bugs**: read the wrong column (% negative) at first, then Python's round-half-to-even and double rounding made 5–6 items look 1 pt off | Added the 2026 Overall results PDF, which settled the open question | 61 of 61 items, responses (149,668) and engagement (74) match APSC – the 2025→2026 dip is real, not method |
| 2026-12-09 | Insights summary (6.2) | Drafted `docs/07_insights_summary.md` with options A–D and a draft lean | **Owns the recommendation and claim wording** (☐ sign-off boxes) | Every number traced to a gold table, notes or the published reports |
| 2026-12-09 | README (7.1) | Drafted the README, the AI-use table and the "role of the DA" section from logged evidence | Reviews the framing and the opinion in the DA-role section | Every example in the DA-role table traced to an entry above |
| 2026-12-09 | Interview prep & reproducibility (7.2) | Drafted 12 model answers and a run-order checklist with a checkpoint number per step | Practises and rewords the answers in their own voice | Each answer cites its source file; checkpoints taken from earlier reconciliations |
| 2026-12-09 | Independent review (2 sub-agents) | Sub-agent 1 checked another session's review: it had read a **stale branch** (`main`), so most "gaps" were already closed; confirmed the notebook's **q33 inversion** (stress read as work-life balance – EL, not APS, is highest-risk once fixed). Sub-agent 2 tested the fixes before applying them | Approved all fixes; chose a light notebook fix; PR to `main` later | **AI's own privacy slip caught:** `sql/07` showed burnt-out counts on suppressed (n<10) rows – masked (48 cells, 0 other cells changed). Differencing risk found in all 4 group tables – documented and accepted (public unit-record source). 9 causal phrasings softened to "associated with". README's note on the notebook was **false** ("includes blanks") – rewritten |

## Patterns so far
- **AI was fastest at:** profiling hundreds of columns, writing and running SQL, sensitivity checks, searching documentation.
- **Human judgement was essential for:** the stakeholder and decision, which item measures burnout, what counts as
  "low support", which claims the data can support.
- **Verification caught errors from both sides:** the analyst's denominator and label errors, and an AI misreading
  (`q4@` blanks). Reconciling to known totals was the most effective check.
