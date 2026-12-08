# Scope – APS Workforce Health Check (2026 APS Employee Census)

*Status: draft for approval · Tracker task 1.2 · Last updated 2026-12-08*

## Stakeholder and decision
- **Stakeholder:** the department Secretary (as briefed in the case study).
- **Decision supported:** *where to target the next cycle's wellbeing investment* – which groups and which
  workplace conditions to prioritise.

## The question
**How healthy is the APS workforce, and where should wellbeing effort go first?**

| # | Sub-question | KPI (one number that answers it) | Survey items |
|---|---|---|---|
| 1 | **Where** is burnout highest? | % who agree/strongly agree "I feel burned out by my work", by group | `q34` |
| 2a | **Who** is most at risk? | % flagged at risk = burnt out **and** feel their agency doesn't care about their wellbeing **and** intend to leave within 12 months | `q34`, `q29d`, `q43` |
| 2b | **What** goes with burnout? | Gap in burnout rate (percentage points) between staff with and without each workplace condition; top 5 | `q30a`–`q30h`, `q36`, `q37a`–`q37n`, `q29a`–`q29e` and others (see analysis notes) |
| 3 | **How** does wellbeing vary? | Spread of burnout, stress and self-rated health across groups; size of the largest gap with an effect size | `q34`, `q33`, `q31` |
| – | Context | APS Employee Engagement index (APSC method), reconciled to the published 2026 figure of 74 | 10 index items (per APSC Explanatory guide) |

**Groups available for "where" and "who":** agency size (`AS`), classification (`q4@`), age band (`q2@`), gender (`q1`).
The open dataset does **not** name agencies, so "where" means *which kinds of agencies and roles*, not which agency.

## Definitions and rules
| Term | Definition |
|---|---|
| Burnt out | `q34` = Agree or Strongly agree |
| Low agency support | `q29d` ("I think my agency cares about my health and wellbeing") = Disagree or Strongly disagree. Chosen because agency-level support is what the Secretary can act on. Measures *perceived* care, not spending. |
| Intends to leave | `q43` = "leave as soon as possible" or "leave within the next 12 months" |
| Driver present / absent | Defined per item from its wording and scale; negatively and positively worded items are aligned (e.g. `q30d` respect is reversed). |
| Denominator | Respondents who gave a **valid answer** to every item in the measure. Blanks (stored as `' '`) and non-answers ("Do not know", "Not applicable", "Prefer not to say/answer", "Not sure") are excluded. Middle options (e.g. "Neither agree nor disagree") **are** valid answers and stay in. |
| Minimum group size | No result shown for any group with fewer than **10** respondents. |

## Out of scope
- Naming or ranking individual agencies (not in the open data).
- Causal claims – the survey is cross-sectional, so results are **associations**.
- Evaluating spending or programs (no cost data).
- Free-text responses (not in the open data).
- Bullying, harassment, discrimination and corruption sections (`q46`–`q60`) except as context – different question,
  sensitive small cells.

## Privacy and ethics
- n<10 suppression everywhere (APSC rule); no attempt to identify individuals; no combining of small groups to re-identify.
- Data is the public open dataset, CC BY 3.0 AU (see `03_licence_privacy.md`).

## Deliverables
Bronze/silver/gold tables in Databricks · SQL in `sql/` · Power BI dashboard (screenshots) · 1-page insights summary ·
README · data-quality log · AI collaboration log.

## Done when
1. Each sub-question is answered with numbers, n and caveats.
2. The engagement index reconciles to 74 within ±1, or the gap is explained.
3. Every dashboard number matches a gold table.
4. The gold tables rebuild from the README alone.
