# Reproducibility notes (tracker 7.2)

## Environment used
| Component | Version / setting |
|---|---|
| Databricks | SQL warehouse `Portfolio_Project` (serverless); catalog/schema `da_project.aps_census_26` |
| Databricks CLI | v1.28.0 – SQL run with `databricks experimental aitools tools query --file <file.sql>` |
| Python | 3.13 with `scipy` 1.18 (only `analysis/stats_tests.py` needs it) |
| Power BI Desktop | any recent version; reads `data/gold/*.csv` only |
| Text from PDFs | `pdftotext` (poppler) – used to transcribe the 2025/2026 published figures |

Tip: avoid `?` and `:name` in SQL text run through the CLI – it treats them as parameter markers.

## Run order and checkpoints
Each step has a number it must reproduce. If it doesn't, stop.

| # | Run | Checkpoint |
|---|---|---|
| 0 | Load the APSC open data CSV to `aps_dataset`, every column as `string` | 149,668 rows, 232 columns (= data dictionary, same order) |
| 1 | `sql/01_profile.sql` (read-only) | blanks are `' '`; 1,076 all-blank rows; `q63` 'Niether' = 42,737 |
| 2 | `sql/02_silver.sql` | `silver_responses` = 148,592 rows; `q34` valid 144,583, burnt 44,234 |
| 3 | `sql/03_gold_burnout.sql` | 115 rows; overall 30.6% |
| 4 | `sql/04_gold_at_risk.sql` | overall 8,369 of 142,221 = 5.9%; sensitivity 2.0 / 6.6 |
| 5 | `sql/05_gold_drivers.sql` | 27 rows; rank 1 by gap = `q30a`, 58.1 pts |
| 6 | `sql/06_gold_wellbeing.sql` | overall burnout 30.6, stress 28.7, demanding 28.0, fair/poor health 16.7 |
| 7 | `sql/07_gold_engagement.sql` | overall 74.0 (73.95), n = 145,110; published 74 |
| 8 | `python3 analysis/stats_tests.py` | Cramér's V ≤ 0.08 for all four breakdowns |
| 9 | `python3 analysis/compare_2025.py` | burnout 28 → 30.6; engagement 75 → 74.0; 98 rows in `data/gold/comparison_2025_2026.csv` |
| 10 | Export each gold table to `data/gold/<table>.csv` (`-o csv`, `SELECT *`) | 115 / 115 / 27 / 115 / 115 rows |
| 11 | Power BI build guide QA table | every QA number matches |

## Generated files
- `sql/02_silver.sql` and `docs/04_recode_rules.md` were **generated** by a one-off Python helper from the profiled answer sets
  (the scale of each column). The helper is **not** in the repo – the committed SQL is the source of truth; edit it directly if
  you change a rule, and update the recode doc to match.
- `data/reference/aps_2025_overall_highlights.csv` was transcribed from `2025 APS Overall results.pdf` (page numbers included);
  `aps_2026_published_check.csv` compares our 2026 figures to `2026 APS Overall results.pdf`.

## Rules applied everywhere
- Denominator = valid answers (blanks and "Do not know" / "Not applicable" / "Prefer not to say" excluded; neutral kept).
- Groups with n < 10 suppressed (`suppressed = true`; rates and outcome counts NULL, group size kept); "Not stated" / "Prefer not to say" shown but not ranked.
- Rounding: whole-number comparisons use round-half-up (APSC convention), applied to unrounded values.
- `aps_dataset` is never modified; all cleaning happens in `silver_responses`.
