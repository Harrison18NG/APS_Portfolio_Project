# Power BI build guide – APS Workforce Health Check

*Tracker M5 (5.1–5.4) · 🧑 Harry builds in Power BI Desktop (~2–3 h) · 🤖 data, model, measures and QA list prepared*

## 0. What you need
- Power BI Desktop (Windows, free).
- The four CSV files in `data/gold/` – download the repo (GitHub → **Code → Download ZIP**) or the folder.
  They are exports of the gold tables, already aggregated and with n<10 suppressed – **no calculation of rates happens in Power BI**,
  so every number on the dashboard matches a gold table by construction.

| File | One row per | Key columns |
|---|---|---|
| `gold_burnout_by_group.csv` | group (115) | `breakdown`, `agency_size`, `classification`, `age_band`, `gender`, `n_valid`, `burnout_pct`, `rank_in_breakdown` |
| `gold_at_risk_by_group.csv` | group (115) | as above + `at_risk_pct`, `n_at_risk`, `sens_both_low_pct`, `sens_either_low_pct` |
| `gold_driver_ranking.csv` | workplace condition (27) | `driver`, `theme`, `gap_pts`, `reach_pct`, `burnout_pct_present/absent`, `rank_by_gap` |
| `gold_wellbeing_by_group.csv` | group (115) | `burnout_pct`, `stress_pct`, `demanding_pct`, `fair_poor_health_pct`, `q34_*` counts |

## 1. Load the data (5 min)
1. **Home → Get data → Text/CSV** → pick each file → **Transform Data** (not Load).
2. In Power Query, for each of the three `*_by_group` tables add a readable group label:
   **Add Column → Custom Column**, name `group_label`:
   ```
   Text.Combine(List.Select({[agency_size], [classification], [age_band], [gender]}, each _ <> "All"), " · ")
   ```
   (Overall row → empty; that's fine.)
3. Check types: `*_pct`, `n_*`, `gap_pts`, `reach_pct` = **Decimal/Whole number**; `suppressed`, `analyst_candidate` = **True/False**.
4. **Close & Apply.** No relationships are needed – each table is self-contained.

## 2. Measures (10 min)
Create a table for measures: **Home → Enter data** → name it `_Measures` → Load. Then **New measure** for each:

```DAX
Overall Burnout % =
CALCULATE ( MAX ( gold_burnout_by_group[burnout_pct] ), gold_burnout_by_group[breakdown] = "Overall" ) / 100

Burnt-out Staff =
CALCULATE ( MAX ( gold_burnout_by_group[n_burnt] ), gold_burnout_by_group[breakdown] = "Overall" )

Respondents (q34) =
CALCULATE ( MAX ( gold_burnout_by_group[n_valid] ), gold_burnout_by_group[breakdown] = "Overall" )

At-risk % =
CALCULATE ( MAX ( gold_at_risk_by_group[at_risk_pct] ), gold_at_risk_by_group[breakdown] = "Overall" ) / 100

At-risk Staff =
CALCULATE ( MAX ( gold_at_risk_by_group[n_at_risk] ), gold_at_risk_by_group[breakdown] = "Overall" )

Top Driver Gap (pts) =
CALCULATE ( MAX ( gold_driver_ranking[gap_pts] ), gold_driver_ranking[rank_by_gap] = 1 )

Burnout % (selected) = DIVIDE ( MAX ( gold_burnout_by_group[burnout_pct] ), 100 )
At-risk % (selected) = DIVIDE ( MAX ( gold_at_risk_by_group[at_risk_pct] ), 100 )
```
Format the `%` measures as **Percentage, 1 decimal**; staff counts as **Whole number with thousands separator**.

## 3. Pages (90 min)

**Every page:** title top-left; footer text box:
*"Source: 2026 APS Employee Census, Australian Public Service Commission (CC BY 3.0 AU). Groups with fewer than 10 respondents suppressed.
Percentages use valid answers. Associations, not causes."*

### Page 1 – Overview: "Where is burnout highest?"
| Visual | Fields | Filters |
|---|---|---|
| 4 cards | `Overall Burnout %`, `Burnt-out Staff`, `At-risk %`, `At-risk Staff` | – |
| Bar (horizontal) – "Burnout by classification" | Y: `classification`, X: `burnout_pct` | `breakdown` = Classification |
| Bar – "by age" | Y: `age_band`, X: `burnout_pct` | `breakdown` = Age |
| Bar – "by gender" | Y: `gender`, X: `burnout_pct` | `breakdown` = Gender |
| Constant line on each bar | value **30.6**, label "APS overall" | Analytics pane → Constant line |

Tip: sort bars by value; colour "Prefer not to say"/"Not stated" grey (Format → Bars → conditional colour by `rank_in_breakdown` blank).
Add `n_valid` to **Tooltips** on every bar – a reader should always be able to see n.

### Page 2 – Drivers: "What goes with burnout?"
| Visual | Fields | Filters |
|---|---|---|
| Bar – "Burnout gap: with vs without each condition (pts)" | Y: `driver`, X: `gap_pts`, Legend: `theme` | Top N = 10 by `gap_pts` |
| Clustered bar – "Burnout rate with / without" | Y: `driver`, X: `burnout_pct_present`, `burnout_pct_absent` | `rank_by_gap` ≤ 5 |
| Scatter – "Rate vs reach" | X: `reach_pct`, Y: `gap_pts`, Size: `n_present`, Legend: `theme`, Details: `driver` | – |
| Text box | "Workload conditions show the largest gaps (54–58 pts). System barriers have smaller gaps but reach ~30% of staff." | – |

### Page 3 – Who is at risk and how wellbeing varies
| Visual | Fields | Filters |
|---|---|---|
| Slicer | `breakdown` (single select, default Classification) | on `gold_at_risk_by_group` and `gold_wellbeing_by_group` – use **Sync slicers** only if you add a shared breakdown table; otherwise one slicer per visual group |
| Bar – "At-risk rate" | Y: `group_label`, X: `at_risk_pct`, Tooltips: `n_valid`, `n_at_risk` | `suppressed` = False |
| Clustered bar – "Four wellbeing measures" | Y: `group_label`, X: `burnout_pct`, `stress_pct`, `demanding_pct`, `fair_poor_health_pct` | `suppressed` = False |
| 100% stacked bar – "How people answered 'I feel burned out'" | Y: `group_label`, X: `q34_strongly_agree` … `q34_strongly_disagree` | `breakdown` = Classification |
| Text box (sensitivity) | "At-risk = 5.9%. If supervisor care must also be low: 2.0%; if either: 6.6%." | – |

### Page 4 (optional, recommended for the portfolio) – "How this was built"
Text + simple table from `docs/ai_collaboration_log.md`: *what AI did · what I decided · what verification caught*
(e.g. denominator choice 30.6% vs 45.1%; silent `'Strongly Agree'` bug; at-risk range 2.0–6.6%).

## 4. QA – numbers must match the gold tables exactly (tracker 5.4)
| Check | Expected |
|---|---|
| Overall burnout | **30.6%** (44,234 of 144,583) |
| At-risk | **5.9%** (8,369 of 142,221) |
| EL burnout | **34.1%** |
| Top driver gap (unrealistic time pressures) | **58.1 pts** (68.2% vs 10.1%) |
| Non-binary at-risk | **11.5%** |

Take screenshots of each page (**File → Export → PDF** or Windows Snipping Tool) into `dashboard/screenshots/` and save the
`.pbix` as `dashboard/APS_Workforce_Health.pbix`.
