# Analysis notes

*Tracker 4.1–4.4 · Source: gold tables in `da_project.aps_census_26` (SQL `sql/03`–`06`), stats `analysis/stats_tests.py`*
*All percentages use valid answers as the denominator; groups with n<10 are suppressed; "Not stated" / "Prefer not to say"
groups are shown but not ranked. Results are associations from a one-off survey, not causes.*

## Headline
**Burnout tracks working conditions far more than who people are.** Demographic gaps are real but small
(Cramér's V ≤ 0.08); the gap between staff with and without heavy workload pressure is about **58 percentage points**
(Cohen's h ≈ 1.3, a large effect).

---

## Sub-question 1 – Where is burnout highest? (4.1)
Overall: **30.6%** agree or strongly agree "I feel burned out by my work" (44,234 of 144,583).

| Breakdown | Highest | Lowest | Gap |
|---|---|---|---|
| Classification | EL 34.1% (n=50,316) | SES 26.0% (n=3,386) | 8.1 pts |
| Age | Under 40 33.3% (n=54,067) | 55+ 23.1% (n=22,616) | 10.2 pts |
| Gender | Non-binary 45.6% (n=853) | Man/male 29.4% (n=53,174) | 16.2 pts |
| Agency size | Small 31.6% (n=4,192) | Medium 30.0% (n=13,338) | 1.6 pts – not significant |

- Respondents who chose **"Prefer not to say"** for gender (44.8%, n=5,531) or age (40.4%, n=7,156) report much higher burnout –
  not ranked, but worth noting: people uneasy about sharing demographics may also be less comfortable at work.
- Two-way highest (n≥100): gender-diverse staff under 40 and at EL level (45–53%). Lowest: **SES aged 55+ (18.4%, n=631)**.

## Sub-question 2a – Who is most at risk? (4.2)
At risk = burnt out **and** feel their agency doesn't care about their wellbeing **and** intend to leave within 12 months.
Overall: **5.9%** (8,369 of 142,221). Sensitivity: 2.0% if supervisor care must also be low; 6.6% if either is low.

| Breakdown | Highest at-risk rate | Lowest |
|---|---|---|
| Classification | EL 6.6% | SES 2.8% |
| Age | Under 40 6.5% | 55+ 3.7% |
| Gender | "I use a different term" 16.9% (n=219), non-binary 11.5% (n=841) | Woman/female 5.4% |
| Agency size | Small 7.6% | Medium 5.4% |

- Gender-diverse staff are **2–3× more likely to be at risk**, but are small groups (≈1,000 people) – a targeted response, not a budget-wide one.
- EL and under-40 staff combine a higher rate **with large numbers** – the biggest pool of at-risk people.

## Sub-question 2b – What goes with burnout? (4.2) – ranked by gap
27 workplace conditions tested (`gold_driver_ranking`). Top 5 by gap:

| # | Condition (present) | Burnout present | Burnout absent | Gap | Reach |
|---|---|---|---|---|---|
| 1 | Unrealistic time pressures (always/often) | 68.2% | 10.1% | **58.1** | 23.7% |
| 2 | Workload well above capacity | 70.9% | 13.4% | **57.5** | 17.6% |
| 3 | Too many tasks in too little time (always/often) | 65.1% | 9.2% | **55.9** | 28.2% |
| 4 | Too many competing priorities (great barrier) | 64.5% | 10.5% | **54.0** | 25.8% |
| 5 | Agency not seen to care about wellbeing | 67.4% | 20.3% | **47.1** | 13.7% |

- **Workload is the theme** – the top four describe one problem (too much to do), so they are reported together, not as four findings.
- **Reach view:** weighting by how many people are affected brings in system barriers – multiple layers of decision-making (32.0% reach)
  and administrative processes (28.8%) – smaller gaps (~30 pts) but very widespread.
- Analyst's original five candidates (`q30a`, `q37c`, `q30f`, `q30d`, `q37a`) rank 1st, 4th, 6th, 8th and 12th by gap among the 27.

## Sub-question 3 – How does wellbeing vary? (4.3)
Statistical tests (chi-square + effect size), burnout yes/no × group:

| Breakdown | Chi-square (df) | p | Cramér's V | Largest gap (95% CI) | Cohen's h |
|---|---|---|---|---|---|
| Agency size | 4.3 (2) | 0.115 | 0.005 negligible | +1.6 pts (0.0 to 3.2) | 0.03 |
| Classification | 459.5 (2) | <0.001 | 0.056 negligible | EL vs SES +8.1 pts (6.6 to 9.7) | 0.18 |
| Age | 796.1 (2) | <0.001 | 0.076 negligible | <40 vs 55+ +10.2 pts (9.5 to 10.9) | 0.23 small |
| Gender | 133.7 (3) | <0.001 | 0.031 negligible | Non-binary vs men +16.2 pts (12.9 to 19.6) | 0.34 small |

For comparison, top workload drivers: Cohen's h **1.21–1.30 (large)**; agency care 0.99 (large).

- With ~145,000 respondents almost any difference is "significant" (p<0.001) – **effect sizes** show demographic gaps are small.
- **Wellbeing is not one thing.** SES: lowest burnout (26.0%) but highest stress (33.7% always/often) and emotional demand (39.0%),
  and the best self-rated health (9.4% fair/poor vs 16.7% overall). Gender-diverse staff: worst on all four measures (fair/poor health 35–38%).

## Engagement (3.2–3.3) – `gold_engagement_by_group`
Method from the 2026 Explanatory guide (p.9 items, p.14 scoring): 10 Say/Stay/Strive items (`q18a`–`f`, `q19a`–`d`) scored 0–100,
averaged per person, only people who answered all 10; group score = mean of person scores. **Index scores are not percentages.**

| Group | Engagement index | n (answered all 10) |
|---|---|---|
| **APS overall** | **74.0** (73.95; published 74 ✔) | 145,110 |
| SES | 85.3 | 3,374 |
| EL | 74.5 | 50,389 |
| Trainee/Graduate/Cadet/APS | 73.3 | 91,337 |
| Burnt out (`q34` Agree/Strongly agree) | 67.2 | – |
| Not burnt out (neutral or disagree) | 77.0 | – |
| Non-binary / "I use a different term" | 70.6 / 63.2 | 854 / 227 |

- Burnt-out staff score about **10 points lower** on engagement – an association, not a cause.
- **EL is the odd one out:** highest burnout (34.1%) but engagement at average (74.5) – consistent with committed staff
  working beyond capacity (inference; not tested).
- SES is highest on both engagement and the stress/demand measures (see sub-question 3) – a good interview talking point.
- Say/Stay/Strive sub-scores are our own split on the same base, **not** official APSC indices.

## Caveats
1. Cross-sectional survey – associations, not causes; burnt-out people may also rate conditions worse.
2. Drivers overlap (workload items move together) – gaps are not additive.
3. "Agency not seen to care" is a perception, not a measure of programs or spending.
4. No agency names in the open data – "where" means kinds of roles and agencies.
5. Small gender-diverse groups (n≈200–850) have wider confidence intervals.
6. Non-APS respondents appear to be excluded from the open file (inference – see data-quality log).
