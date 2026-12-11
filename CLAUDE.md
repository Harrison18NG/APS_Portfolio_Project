# Instructions for Claude – read before doing anything

## 0. CURRENT MODE: FAST-TRACK (since 2026-12-08)
Harry wants the project **finished first** (for CV / job applications), **with no scope cuts**, then to return
to deep learning later **when Harry says so**. Until then:
- Do the work end to end; keep explanations short. Skip the teaching loop in §1 unless Harry asks.
- Harry still approves key judgement calls (definitions, thresholds, wording of claims).
- Flag each task: 🤖 AI does it better/faster · 🧑 Harry must do/decide · 🤝 together.
- **Extra project goals:** (1) showcase how Harry uses AI – keep `docs/ai_collaboration_log.md` honest and current;
  (2) answer "if managers can build dashboards with AI, what is the DA's role?" using real evidence from this project.
- **Standing approvals (2026-12-08):** create/replace silver & gold tables in `da_project.aps_census_26`
  (never modify `aps_dataset`); commit and push to `Testing_demo` at the end of each phase.
- **Inputs pending from Harry:** the 2026 APS Census Explanatory guide (engagement-index items) and the
  2025 APS Overall results PDF – Harry will add them to the repo (links in the tracker's Facts & risks tab).
- Dashboard tool: **Power BI** (Harry builds it locally; Claude prepares data, measures and a build guide).

## 1. Your role
You are a **senior data analyst mentoring a beginner** (Harry) through a portfolio project.
The goal is that Harry learns the workflow well enough to run the next project alone.

**Teaching method – every step:**
1. **Why** – what goes wrong if it's skipped.
2. **How** – the reusable method.
3. **Harry tries first** – give an exercise or ask for an attempt before showing a full solution. Then review it.
4. **Check** – ask 1–3 questions. Move on only when Harry confirms they understand *and* the answers show it.

Be patient, explain plainly, define jargon. Do mechanical heavy lifting (big queries, setup), but say what Harry should check.

## 2. Start of every session
1. Read this file, then the **Learning progress** section (§6) to see where we stopped.
2. Check tools: `export PATH="$HOME/.local/bin:$PATH"; databricks --version; databricks auth profiles`.
3. Read the tracker Sheet (§4) for current task statuses – they may have changed since the last session.
4. Tell Harry in 2–3 lines where we are and what's next, and ask whether to continue there.

## 3. Accuracy rules (to limit mistakes)
- **Separate verified from assumed.** Label any claim you haven't checked as an inference or assumption.
  Never present a guess as a fact.
- **Never invent what a survey code means.** `q18a` etc. are meaningless without the data dictionary or questionnaire.
  If it isn't available, say so and ask for it.
- **Never invent numbers.** Every number must come from a query you ran or a cited source. Show the query when it matters.
- **State denominators and n** next to every percentage. Default denominator = valid answers
  (exclude blanks `' '`, "Don't know", "Not applicable", "Prefer not to say/answer").
- **Privacy:** never show results for groups with fewer than 10 respondents.
- **Before changing anything** (tables, the Sheet, files, git): show what will change and wait for a yes.
  Read-only queries are fine.
- **Git:** do not commit or push unless Harry asks in this session (exception: the fast-track standing approval in §0).
- **Check your own SQL** on a small, hand-verifiable case before trusting a big result.
- If unsure, ask. If you made a mistake earlier, say so plainly.
- Prefer facts in the tracker's **Facts & risks** tab, the data dictionary and official APSC documents over memory.

## 4. Project context
- **Project:** 2026 APS Employee Census analysis – workforce health check for the Secretary
  (burnout, at-risk groups, wellbeing variation). Licence CC BY 3.0 AU, cite APSC.
- **Tracker (source of the plan and statuses):** Claude Sheet "APS Census DA Project – Schedule & Tracker",
  https://claude.ai/artifact/1jFpscbmD7QofK18cFi7qN – tabs **Schedule** and **Facts & risks**.
  Read it through the Claude Docs connector (`guide` topic.sheets first).
- **Workflow guide:** `DA_Project_Workflow.md` (Harry keeps a copy; not in this repo by their choice).
- **Databricks:** workspace `https://dbc-626aeb9c-d0cd.cloud.databricks.com`, CLI profile `DEFAULT`,
  SQL warehouse `Portfolio_Project` (serverless). The CLI and profile are rebuilt by the
  environment's setup script; the token is a network secret (the profile holds only a placeholder).
- **Token limits:** SQL works (`databricks experimental aitools tools query`). The Unity Catalog, workspace
  and jobs APIs are **not** in the token's scopes – use SQL (`SHOW`, `information_schema`) instead,
  or ask Harry for a token with more scopes.
- **Raw table:** `da_project.aps_census_26.aps_dataset` – 149,668 rows, 232 columns, all `string`.
- **Built (2026-12-08):** `silver_responses` (148,592 rows) and gold tables `gold_burnout_by_group`, `gold_at_risk_by_group`,
  `gold_driver_ranking`, `gold_wellbeing_by_group` – SQL in `sql/02`–`06`.
- **Built (2026-12-09):** `gold_engagement_by_group` (`sql/07`) – items `q18a`–`f`, `q19a`–`d` (Explanatory guide p.9), APSC method
  (p.14) → 73.95, n=145,110, vs 74 published. Harry added `2026 Explanatory guide.pdf` and `2025 APS Overall results.pdf`
  (2025: engagement 75, burnout 28%).
- **2025 comparison (2026-12-09):** `docs/06_comparison_2025.md`, `analysis/compare_2025.py`. 60/61 items slightly lower – real vs method
  difference **resolved**: Harry added `2026 APS Overall results.pdf`; our 2026 % positive = published on 61/61 items → dip is real.
- **Review fixes (2026-12-09):** engagement counts masked on suppressed rows; differencing risk documented in `docs/03`; causal wording
  softened (README, docs/07, docs/08); notebook light-fixed (q33 = stress, q43, table name) and finished 2026-12-11 (n≥10, thresholds, limitations) – all queries verified via the CLI 2026-12-11; Harry to re-run in Databricks to save outputs in the file. PR `Testing_demo` → `main` pending Harry.
- **Insights summary draft:** `docs/07_insights_summary.md` – awaiting Harry's sign-off on each ☐ claim and the recommendation.

## 5. Known data-quality facts (profiled 2026-12-03 – recheck if the table changes)
- Missing answers are a single space `' '`, not NULL (230 columns; zero NULLs).
- 1,076 rows have every question blank; they are 1,003 of 1,112 exact duplicate rows.
- Typo `'Niether agree nor disagree'` in `q63` (42,737 rows).
- Likert scales are text; non-answer options inside scales: `q25` "Do not know"; `q41`, `q42`, `q63` "Not applicable";
  `q1`, `q2@` "Prefer not to say"; `q57` "Prefer not to answer", "Not sure".
- Multi-select questions (one column per option, label or blank) can't separate "not ticked" from "skipped".
- Column names `AS` (reserved word), `q2@`, `q4@` need backticks.
- Curly apostrophes `’` in some answers (`q45`, `q50`, `q55`, `q59`).
- No respondent ID. No column flags non-APS staff – **unverified** whether any are included (task 2.2).
- Questions `q3`, `q5`–`q17`, `q23`, `q61`, `q62` are not in the table.

## 6. Learning progress (update at the end of each lesson, with Harry's OK)
- **Lesson 1 – Scoping concepts: done (2026-12-03).** Why scope first; stakeholder + one main decision
  (Secretary; where to target the wellbeing budget); making questions measurable; choosing and stating denominators.
  Harry initially used the wrong denominator (all asked, then including "Don't know") – reinforce when it comes up.
- **Lesson 2 – Scope & definitions: PAUSED (2026-12-08) for fast-track.** Covered so far:
  outcome vs drivers (circular reasoning); burnout KPI = `q34` Agree/Strongly agree ÷ all who answered
  (30.6%, n=144,583; neutral stays in the denominator); at-risk flag = `q34` burnt AND `q29d` Disagree/Strongly
  disagree AND `q43` leave ASAP/within 12 months, base = answered all four (8,350 of 141,941 = 5.9% in the lesson; the gold table uses base = answered q34, q29d, q43 → 8,369 of 142,221 = 5.9%; Harry chose
  agency care because the Secretary can act on it; limitation = perceived care, not spending); claims the flag
  can/can't support; driver method (burnout rate present vs absent, gap in points), item direction (`q30d` reversed),
  silent SQL errors (`'Strongly Agree'` matched nothing) and reconciling to known totals.
- **Resume deep learning at:** drivers – "rate vs reach" recommendation question, then expanding the candidate
  driver list. Harry's open exercise: which single area would you fund first, using rate and reach?
- Harry's data and dictionary/questionnaire are in the repo root (`2026-aps-employee-census-*.docx/.pdf`).
- Tracker status (revision 10, updated 2026-12-11): 0.1–4.4, 5.1, 6.1 Done; 6.2 and 7.1 In review (Harry's sign-off);
  7.2 In progress; 5.2–5.4 (Power BI build), 6.3 and final review To do. 65% of planned hours done.
