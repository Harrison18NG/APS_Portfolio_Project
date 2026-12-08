-- =====================================================================
-- 03_gold_burnout.sql - Sub-question 1: WHERE is burnout highest?  (tracker 3.4, 4.1)
-- Burnt out   = q34 'Agree' or 'Strongly agree' ("I feel burned out by my work")
-- Denominator = respondents with a valid q34 answer (neutral included)
-- Ranking     = only groups with n >= 10 and a stated value ('Not stated' / 'Prefer not to say' shown, not ranked)
-- Privacy     = metrics NULL where n_valid < 10 (APSC rule)
-- One row per group, for one-way and two-way breakdowns ('All' = not split by that dimension)
-- =====================================================================
CREATE OR REPLACE TABLE da_project.aps_census_26.gold_burnout_by_group
COMMENT 'Burnout rate (q34 agree/strongly agree) by group, n<10 suppressed. Source: APSC 2026 APS Employee Census, CC BY 3.0 AU.'
AS
WITH base AS (
  SELECT coalesce(agency_size, 'Not stated') AS agency_size, coalesce(classification, 'Not stated') AS classification,
         coalesce(age_band, 'Not stated') AS age_band, coalesce(gender, 'Not stated') AS gender,
         int(q34 IN ('Agree', 'Strongly agree')) AS burnt
  FROM da_project.aps_census_26.silver_responses
  WHERE q34 IS NOT NULL
),
agg AS (
  SELECT
  CASE WHEN grouping(agency_size)    = 0 THEN agency_size    ELSE 'All' END AS agency_size,
  CASE WHEN grouping(classification) = 0 THEN classification ELSE 'All' END AS classification,
  CASE WHEN grouping(age_band)       = 0 THEN age_band       ELSE 'All' END AS age_band,
  CASE WHEN grouping(gender)         = 0 THEN gender         ELSE 'All' END AS gender,
  coalesce(nullif(concat_ws(' x ',
    CASE WHEN grouping(agency_size)    = 0 THEN 'Agency size' END,
    CASE WHEN grouping(classification) = 0 THEN 'Classification' END,
    CASE WHEN grouping(age_band)       = 0 THEN 'Age' END,
    CASE WHEN grouping(gender)         = 0 THEN 'Gender' END), ''), 'Overall') AS breakdown,
    count(*)   AS n_valid,
    sum(burnt) AS n_burnt
  FROM base
  GROUP BY GROUPING SETS ((), (agency_size), (classification), (age_band), (gender),
                 (agency_size, classification), (agency_size, age_band), (agency_size, gender),
                 (classification, age_band), (classification, gender), (age_band, gender))
),
overall AS (SELECT n_burnt / n_valid AS rate FROM agg WHERE breakdown = 'Overall')
SELECT a.breakdown, a.agency_size, a.classification, a.age_band, a.gender,
       a.n_valid,
       a.n_valid < 10                                                  AS suppressed,
       CASE WHEN a.n_valid >= 10 THEN a.n_burnt END                     AS n_burnt,
       CASE WHEN a.n_valid >= 10 THEN round(100 * a.n_burnt / a.n_valid, 1) END AS burnout_pct,
       CASE WHEN a.n_valid >= 10 THEN round(100 * (a.n_burnt / a.n_valid - o.rate), 1) END AS gap_vs_overall_pts,
       CASE WHEN a.n_valid >= 10 AND (a.agency_size NOT IN ('Not stated','Prefer not to say') AND a.classification NOT IN ('Not stated','Prefer not to say') AND a.age_band NOT IN ('Not stated','Prefer not to say') AND a.gender NOT IN ('Not stated','Prefer not to say')) THEN
         dense_rank() OVER (PARTITION BY a.breakdown, a.n_valid >= 10 AND (a.agency_size NOT IN ('Not stated','Prefer not to say') AND a.classification NOT IN ('Not stated','Prefer not to say') AND a.age_band NOT IN ('Not stated','Prefer not to say') AND a.gender NOT IN ('Not stated','Prefer not to say')) ORDER BY a.n_burnt / a.n_valid DESC) END AS rank_in_breakdown
FROM agg a CROSS JOIN overall o;
