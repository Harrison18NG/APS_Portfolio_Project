# Recode rules (silver layer)

*Tracker task 3.1 · generated from `sql/02_silver.sql` rules*

Every ordinal scale is scored 0–100 in equal steps. **Higher = more of what the item says** (e.g. for `q30a` *unrealistic time pressures*, 100 = Always). Items are not reversed in silver; each gold metric states its direction. Non-answer options score NULL but keep their label.

## agree

| Label | Score |
|---|---|
| Strongly disagree | 0 |
| Disagree | 25 |
| Neither agree nor disagree | 50 |
| Agree | 75 |
| Strongly agree | 100 |
| Do not know | NULL (non-answer) |
| Not applicable | NULL (non-answer) |

**Columns:** `q18a`, `q18b`, `q18c`, `q18d`, `q18e`, `q18f`, `q19a`, `q19b`, `q19c`, `q19d`, `q19e`, `q19f`, `q19g`, `q19h`, `q19i`, `q19j`, `q19k`, `q19l`, `q20a`, `q20b`, `q20c`, `q20d`, `q20e`, `q20f`, `q20g`, `q20h`, `q20i`, `q20j`, `q22a`, `q22b`, `q22c`, `q22d`, `q22e`, `q22f`, `q22g`, `q22h`, `q22i`, `q22j`, `q24a`, `q24b`, `q24c`, `q24d`, `q24e`, `q24f`, `q24g`, `q24h`, `q25a`, `q25b`, `q26a`, `q26b`, `q26c`, `q26d`, `q26e`, `q26f`, `q26g`, `q26h`, `q28a`, `q28b`, `q28c`, `q28d`, `q28e`, `q29a`, `q29b`, `q29c`, `q29d`, `q29e`, `q29f`, `q34`, `q41`, `q42`, `q63`

## frequency

| Label | Score |
|---|---|
| Never | 0 |
| Rarely | 25 |
| Sometimes | 50 |
| Often | 75 |
| Always | 100 |

**Columns:** `q30a`, `q30b`, `q30c`, `q30d`, `q30e`, `q30f`, `q30g`, `q30h`, `q33`

## barrier_extent

| Label | Score |
|---|---|
| Not at all | 0 |
| Very little | 25 |
| Somewhat | 50 |
| To a great extent | 75 |
| To a very great extent | 100 |

**Columns:** `q37a`, `q37b`, `q37c`, `q37d`, `q37e`, `q37f`, `q37g`, `q37h`, `q37i`, `q37j`, `q37k`, `q37l`, `q37m`, `q37n`

## demand_extent

| Label | Score |
|---|---|
| To a very small extent | 0 |
| To a small extent | 25 |
| Somewhat | 50 |
| To a large extent | 75 |
| To a very large extent | 100 |

**Columns:** `q32`

## health

| Label | Score |
|---|---|
| Poor | 0 |
| Fair | 25 |
| Good | 50 |
| Very good | 75 |
| Excellent | 100 |

**Columns:** `q31`

## performance

| Label | Score |
|---|---|
| Well below average | 0 |
| Below average | 25 |
| Average | 50 |
| Very good | 75 |
| Excellent | 100 |

**Columns:** `q35`

## workload

| Label | Score |
|---|---|
| Well below capacity - not enough work | 0 |
| Slightly below capacity - available for more work | 25 |
| At capacity - about the right amount of work to do | 50 |
| Slightly above capacity - lots of work to do | 75 |
| Well above capacity - too much work | 100 |

**Columns:** `q36`

## Not scored (categorical, kept as labels)

`q38`, `q39`, `q43`, `q44`, `q45`, `q46`, `q47`, `q50`, `q52`, `q55`, `q57`, `q59`

Multi-select option columns (`q21_*`, `q27_*`, `q40_*`, `q48_*`–`q60_*`) are kept as label-or-NULL.
