# Data-quality log

*Tracker tasks 2.1–2.2 · Source table `da_project.aps_census_26.aps_dataset` (bronze, loaded unchanged)*
*Profiled 2026-12-03 to 2026-12-08. Queries: `sql/01_profile.sql`.*

## Load check (task 2.1)
| Check | Expected | Found | Result |
|---|---|---|---|
| Rows | 149,668 respondents (APSC) | 149,668 | ✅ |
| Columns vs data dictionary | 232 variables | 232, same names, same order | ✅ |
| Data types | – | all 232 stored as `string` | ⚠️ see DQ-04 |

## Issues found and how they are handled
| ID | Issue | Evidence | Impact if ignored | Handling (silver layer) |
|---|---|---|---|---|
| DQ-01 | Missing answers stored as a single space `' '`, not NULL | 230 of 232 columns; zero NULLs in the table | `COUNT`, `IS NULL`, averages treat blanks as answers | Convert `' '` → NULL in every column |
| DQ-02 | 1,076 rows have every question blank (profile columns only) | 0.7% of rows; they make up 1,003 of the 1,112 exact-duplicate rows | Inflates row counts and denominators | Exclude from silver; count logged |
| DQ-03 | Label typo `'Niether agree nor disagree'` in `q63` | 42,737 rows | `q63` neutral answers split from every other item | Correct to `'Neither agree nor disagree'` |
| DQ-04 | Ordinal scales stored as text | ~15 different scales | Alphabetical sorting; no averages | Recode to numbers (0–100 for the index) via a documented recode table |
| DQ-05 | Non-answer options inside scales | `q25` "Do not know"; `q41`,`q42`,`q63` "Not applicable"; `q1`,`q2@` "Prefer not to say"; `q57` "Prefer not to answer", "Not sure" | Counted as opinions / midpoints | Set to NULL for scoring; kept as labels for reporting |
| DQ-06 | Multi-select questions can't separate "not ticked" from "skipped" | `q21`,`q27`,`q40`,`q48`,`q49`,`q51`,`q53`,`q54`,`q56`,`q58`,`q60`; e.g. 91,374 rows ticked nothing in `q40` | Wrong denominators | Use only with a gate question; otherwise report counts, not rates |
| DQ-07 | Follow-up questions skipped by people meant to answer them | `q44` 247; `q50` 329; `q55` 313; `q59` 54. No contradictions found | Small undercount | Denominator = people who answered the follow-up |
| DQ-08 | Awkward column names | `AS` (reserved word), `q2@`, `q4@` | Queries fail without backticks | Rename: `agency_size`, `age_band`, `classification` |
| DQ-09 | Curly apostrophes in some labels | `q45`, `q50`, `q55`, `q59` (`agency’s`) | Exact-match filters typed with `'` fail | Match on copied labels or normalise |
| DQ-10 | No respondent ID | – | Can't de-duplicate with certainty; can't join | 109 non-blank duplicates kept as plausible genuine identical answers |
| DQ-11 | Small groups | e.g. `q54_10` Minister/adviser = 31; Small agency × SES = 167, which falls fast when split further by gender or age | Privacy risk | n<10 suppression in gold |
| DQ-12 | Questions missing from the open file | `q3`, `q5`–`q17`, `q23`, `q61`, `q62` | Some breakdowns impossible (e.g. agency name, tenure) | Scope adjusted |

## Population check – non-APS respondents (tracker risk, Facts & risks row 12)
- The questionnaire's classification question has 12 options, including **Non-APS—outside Australia** and **Non-APS—within Australia**.
- The open file's `q4@` has only **3** values (Trainee/Graduate/Cadet/APS 94,539; EL 51,669; SES 3,450) and just
  **10 blanks** – far too few to hide a non-APS group.
- The row count equals the APSC's published count of APS respondents (149,668).
- **Conclusion (inference, not confirmed by the APSC):** non-APS respondents appear to have been removed from the open file.
  No further exclusion is applied before reconciling to the published index.

## Silent-error lessons (method)
- A filter on `'Strongly Agree'` (capital A) matched no rows and raised no error – it understated burnout by a quarter of the gap.
  Rule: copy labels from the data; reconcile every query to a known total (e.g. 44,234 burnt-out respondents).
