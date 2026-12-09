# APS Workforce Health Check – 2026 APS Employee Census

**Question:** How healthy is the Australian Public Service workforce, and where should the Secretary target wellbeing investment first?

**Answer (draft, pending analyst sign-off):** About **3 in 10 staff feel burnt out (30.6%)**, slightly up on 2025 (28%).
Burnout is far more strongly linked to **workload** than to who people are: staff who always or often face unrealistic time pressures
are burnt out at **68%**, vs **10%** for those who rarely or never do, while gaps by level, age and gender are small (2–16 points). **5.9%** of staff are burnt out, don't feel their
agency cares about their wellbeing, and plan to leave within a year. The largest numbers are EL and under-40 staff; the highest rates are among
gender-diverse staff. → One-page summary: [`docs/07_insights_summary.md`](docs/07_insights_summary.md)

| Key figure | Value | Base |
|---|---|---|
| Burnout ("I feel burned out by my work": agree/strongly agree) | **30.6%** | 44,234 of 144,583 who answered |
| At risk (burnt out + agency not seen to care + leaving ≤12 months) | **5.9%** | 8,369 of 142,221 |
| Largest burnout gap: unrealistic time pressures | **58 pts** (68.2% vs 10.1%) | 27 conditions tested |
| Engagement index (APSC method) | **74** (2025: 75) | 145,110 who answered all 10 items |
| Matches APSC's published 2026 report | **61 of 61** items, responses and engagement index | `data/reference/aps_2026_published_check.csv` |

*Results are associations from a one-off survey, not causes. Groups under 10 people are hidden. Percentages use valid answers.*

---

## How it was built
```
aps_dataset (raw, 149,668 rows × 232 text columns – never modified)
  └─ silver_responses  (sql/02)  blanks → NULL, typo fixed, 98 scales scored 0–100, 1,076 empty rows dropped → 148,592
       ├─ gold_burnout_by_group     (sql/03)  Where is burnout highest?
       ├─ gold_at_risk_by_group     (sql/04)  Who is most at risk? (+ sensitivity range 2.0–6.6%)
       ├─ gold_driver_ranking       (sql/05)  What goes with burnout? 27 conditions, gap and reach
       ├─ gold_wellbeing_by_group   (sql/06)  How does wellbeing vary? burnout, stress, demand, health
       └─ gold_engagement_by_group  (sql/07)  Engagement index, reconciled to the published 74
  analysis/stats_tests.py   chi-square, Cramér's V, Cohen's h – significance vs size of effect
  analysis/compare_2025.py  2025 vs 2026, validated against APSC's published reports
  data/gold/*.csv           → Power BI (dashboard/powerbi_build_guide.md)
```
**Tools:** Databricks SQL (serverless warehouse), Python (scipy), Power BI, Claude Code (AI assistant) with the Databricks CLI.

| Step | Document |
|---|---|
| 1. Scope – stakeholder, decision, measurable sub-questions, definitions | [`docs/01_scope.md`](docs/01_scope.md) |
| 2. Data quality – 12 issues found and how each was handled | [`docs/02_data_quality_log.md`](docs/02_data_quality_log.md) |
| 3. Licence and privacy (CC BY 3.0 AU, n<10 rule) | [`docs/03_licence_privacy.md`](docs/03_licence_privacy.md) |
| 4. Recode rules – how every answer scale was scored | [`docs/04_recode_rules.md`](docs/04_recode_rules.md) |
| 5. Analysis notes – findings, statistics, caveats | [`docs/05_analysis_notes.md`](docs/05_analysis_notes.md) |
| 6. 2025 comparison and validation | [`docs/06_comparison_2025.md`](docs/06_comparison_2025.md) |
| 7. Insights summary for the Secretary | [`docs/07_insights_summary.md`](docs/07_insights_summary.md) |
| Interview prep – 12 likely questions with model answers | [`docs/08_interview_prep.md`](docs/08_interview_prep.md) |
| Reproducibility – run order and checkpoints | [`docs/09_reproducibility.md`](docs/09_reproducibility.md) |
| Dashboard | [`dashboard/powerbi_build_guide.md`](dashboard/powerbi_build_guide.md) – *screenshots to be added* |

### Reproduce
1. Load the APSC open data file into a Databricks table `da_project.aps_census_26.aps_dataset` (all columns as text).
2. Run `sql/01_profile.sql` (checks only), then `sql/02`–`07` in order on a SQL warehouse.
3. `python3 analysis/stats_tests.py` and `python3 analysis/compare_2025.py` (need the Databricks CLI and `scipy`).
4. Load `data/gold/*.csv` into Power BI and follow the build guide; its QA table lists the numbers every page must show.

---

## How I used AI – and where I didn't
I used Claude (through Claude Code) as a fast, careful junior colleague: it wrote and ran most of the SQL, profiled all 232
columns, and drafted the documents. **I** framed the question, made every judgement call and checked results against
known totals and the published APSC reports. Every step is logged, including mistakes on both sides:
[`docs/ai_collaboration_log.md`](docs/ai_collaboration_log.md).

| AI did faster | I decided |
|---|---|
| Profiled all 232 columns, surfacing the 12 logged data-quality issues | The stakeholder (the Secretary) and the decision (where to target wellbeing money) |
| Generated cleaning SQL for 98 answer scales | Which question measures burnout, and that neutral answers stay in the denominator |
| Built 5 gold tables with privacy suppression | The at-risk definition – agency care, because the Secretary can act on it |
| Ran statistics and sensitivity checks | To lead the driver ranking with gap, not reach |
| Matched 61 survey items across two years of reports | Which claims the data can and can't support, and the recommendation |

---

## If managers can build dashboards with AI, what is the data analyst's role?
My answer from this project: **AI made the building cheap. The value was in deciding what to build and knowing when the numbers were wrong.**
None of the mistakes below threw an error message. Each one would have produced a clean-looking dashboard with a wrong number on it.

| What happened | What a quick AI-built dashboard would have shown | What caught it |
|---|---|---|
| Excluding "neutral" answers from the burnout denominator | **45.1%** burnt out instead of **30.6%** | Choosing and stating the denominator up front (scope) |
| `'Strongly Agree'` vs `'Strongly agree'` in a filter | Top driver gap of **33.6** instead of **58.1** points – no error raised | Reconciling to the known total of 44,234 burnt-out staff |
| AI quoted a group size from a subset of rows | "Small agency × SES = **1** person" (actually **167**) | Re-querying before publishing |
| AI read the wrong column of the 2026 PDF, then Python rounded .5 to even | Items appearing up to 90 points off (wrong column), then 1 point off (rounding) | Checking every item against APSC's published report until **61 of 61** matched |
| A 10-person "Not stated" group | Ranked **#1** for burnout | Judging which groups belong in a ranking |
| Changing one word in the at-risk rule | Anywhere from **2.0% to 6.6%** at risk | Sensitivity check, then a definition chosen for the decision |
| ~145,000 respondents | Every demographic gap "significant" (p < 0.001) | Effect sizes: demographic gaps are small; workload gaps are large |

So the analyst's job shifts from *making charts* to:
1. **Framing** – turning "how are our people?" into a decision and measurable questions.
2. **Defining** – denominators, thresholds and definitions that change the answer by a factor of two or more.
3. **Verifying** – reconciling to known totals and official figures; AI output is a draft until it reconciles.
4. **Judging claims** – significance vs size, association vs cause, what the data can't say.
5. **Owning it** – privacy (n<10), licensing and putting your name to the number.

*This is one portfolio project, not a study. It shows where the risk was in this piece of work, not how every team works.*

---

## Data and licence
Source: **2026 APS Employee Census**, Australian Public Service Commission – open dataset, data dictionary, questionnaire,
Explanatory guide and the 2025/2026 APS Overall Highlights Reports (copies in the repo root). Licensed under
[Creative Commons Attribution 3.0 Australia (CC BY 3.0 AU)](https://creativecommons.org/licenses/by/3.0/au/). This analysis is
not endorsed by the APSC. `APS-Employee-Census-Showcase-5-SQL-Analyses.ipynb` is an earlier learning notebook, kept for history; the SQL
pipeline above is the source of truth. Its burnout and satisfaction rates match the pipeline. Known issues, now corrected or flagged
in the notebook: it read `q33` ("How often do you find your work stressful?") as work-life balance, so its risk score pointed the
wrong way; it used `q44` (a follow-up asked only of people planning to leave) as intention to leave instead of `q43`; its
gender and age shares (Analysis 2) use all rows as the base; and its outputs were typed in rather than saved.
