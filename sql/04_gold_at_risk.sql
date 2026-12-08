-- =====================================================================
-- 04_gold_at_risk.sql - Sub-question 2a: WHO is most at risk?  (tracker 4.2)
-- At risk     = burnt out (q34 agree/strongly agree)
--               AND low agency support (q29d "I think my agency cares about my health and wellbeing"
--                   = 'Disagree' or 'Strongly disagree')
--               AND intends to leave within 12 months (q43 'as soon as possible' or 'within the next 12 months')
-- Denominator = respondents who answered q34, q29d AND q43
-- Sensitivity = supervisor-care (q29e) variants kept as extra columns for the limitations section
-- Ranking     = only groups with n >= 10 and a stated value ('Not stated' / 'Prefer not to say' shown, not ranked)
-- Privacy     = metrics NULL where n_valid < 10
-- =====================================================================
CREATE OR REPLACE TABLE da_project.aps_census_26.gold_at_risk_by_group
COMMENT 'At-risk flag (burnt out + agency not seen to care + intends to leave within 12 months) by group, n<10 suppressed. Source: APSC, CC BY 3.0 AU.'
AS
WITH base AS (
  SELECT coalesce(agency_size, 'Not stated') AS agency_size, coalesce(classification, 'Not stated') AS classification,
         coalesce(age_band, 'Not stated') AS age_band, coalesce(gender, 'Not stated') AS gender,
         q34  IN ('Agree', 'Strongly agree')                           AS burnt,
         q29d IN ('Disagree', 'Strongly disagree')                     AS low_agency_care,
         q29e IN ('Disagree', 'Strongly disagree')                     AS low_supervisor_care,
         q29e IS NOT NULL                                              AS answered_q29e,
         q43  IN ('I want to leave my position as soon as possible',
                  'I want to leave my position within the next 12 months') AS leaving_12m
  FROM da_project.aps_census_26.silver_responses
  WHERE q34 IS NOT NULL AND q29d IS NOT NULL AND q43 IS NOT NULL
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
    count(*)                                                        AS n_valid,
    sum(int(burnt AND low_agency_care AND leaving_12m))             AS n_at_risk,
    sum(int(burnt AND leaving_12m))                                 AS n_burnt_and_leaving,
    sum(int(burnt))                                                 AS n_burnt,
    sum(int(low_agency_care))                                       AS n_low_agency_care,
    sum(int(leaving_12m))                                           AS n_leaving_12m,
    -- sensitivity (among those who also answered q29e)
    sum(int(answered_q29e))                                         AS n_valid_with_q29e,
    sum(int(answered_q29e AND burnt AND leaving_12m AND low_agency_care AND low_supervisor_care))   AS n_at_risk_both_low,
    sum(int(answered_q29e AND burnt AND leaving_12m AND (low_agency_care OR low_supervisor_care))) AS n_at_risk_either_low
  FROM base
  GROUP BY GROUPING SETS ((), (agency_size), (classification), (age_band), (gender),
                 (agency_size, classification), (agency_size, age_band), (agency_size, gender),
                 (classification, age_band), (classification, gender), (age_band, gender))
)
SELECT breakdown, agency_size, classification, age_band, gender,
       n_valid,
       n_valid < 10 AS suppressed,
       CASE WHEN n_valid >= 10 THEN n_at_risk END                                AS n_at_risk,
       CASE WHEN n_valid >= 10 THEN round(100 * n_at_risk / n_valid, 1) END       AS at_risk_pct,
       CASE WHEN n_valid >= 10 THEN round(100 * n_burnt_and_leaving / n_valid, 1) END AS burnt_and_leaving_pct,
       CASE WHEN n_valid >= 10 THEN round(100 * n_burnt / n_valid, 1) END         AS burnt_pct,
       CASE WHEN n_valid >= 10 THEN round(100 * n_low_agency_care / n_valid, 1) END AS low_agency_care_pct,
       CASE WHEN n_valid >= 10 THEN round(100 * n_leaving_12m / n_valid, 1) END   AS leaving_12m_pct,
       CASE WHEN n_valid_with_q29e >= 10 THEN round(100 * n_at_risk_both_low   / n_valid_with_q29e, 1) END AS sens_both_low_pct,
       CASE WHEN n_valid_with_q29e >= 10 THEN round(100 * n_at_risk_either_low / n_valid_with_q29e, 1) END AS sens_either_low_pct,
       CASE WHEN n_valid >= 10 AND (agency_size NOT IN ('Not stated','Prefer not to say') AND classification NOT IN ('Not stated','Prefer not to say') AND age_band NOT IN ('Not stated','Prefer not to say') AND gender NOT IN ('Not stated','Prefer not to say')) THEN
         dense_rank() OVER (PARTITION BY breakdown, n_valid >= 10 AND (agency_size NOT IN ('Not stated','Prefer not to say') AND classification NOT IN ('Not stated','Prefer not to say') AND age_band NOT IN ('Not stated','Prefer not to say') AND gender NOT IN ('Not stated','Prefer not to say')) ORDER BY n_at_risk / n_valid DESC) END AS rank_in_breakdown
FROM agg;
