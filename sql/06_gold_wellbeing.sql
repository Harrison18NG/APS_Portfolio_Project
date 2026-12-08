-- =====================================================================
-- 06_gold_wellbeing.sql - Sub-question 3: HOW does wellbeing vary?  (tracker 4.3)
-- Four wellbeing measures per group, each with its own valid-answer denominator:
--   burnout_pct      q34 Agree/Strongly agree            "I feel burned out by my work"
--   stress_pct       q33 Always/Often                     "How often do you find your work stressful"
--   demanding_pct    q32 To a large / very large extent   "To what extent is your work emotionally demanding"
--   fair_poor_health_pct  q31 Fair/Poor                   "In general, would you say that your health is"
-- Plus the full q34 answer distribution (for stacked charts). Privacy: NULL where n < 10.
-- =====================================================================
CREATE OR REPLACE TABLE da_project.aps_census_26.gold_wellbeing_by_group
COMMENT 'Burnout, stress, emotional demand and self-rated health by group, n<10 suppressed. Source: APSC, CC BY 3.0 AU.'
AS
WITH base AS (
  SELECT coalesce(agency_size, 'Not stated') AS agency_size, coalesce(classification, 'Not stated') AS classification,
         coalesce(age_band, 'Not stated') AS age_band, coalesce(gender, 'Not stated') AS gender, q31, q32, q33, q34
  FROM da_project.aps_census_26.silver_responses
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
    count(q34) AS n_q34, count_if(q34 IN ('Agree', 'Strongly agree'))                AS n_burnt,
    count(q33) AS n_q33, count_if(q33 IN ('Always', 'Often'))                         AS n_stressed,
    count(q32) AS n_q32, count_if(q32 IN ('To a large extent', 'To a very large extent')) AS n_demanding,
    count(q31) AS n_q31, count_if(q31 IN ('Fair', 'Poor'))                            AS n_fair_poor_health,
    count_if(q34 = 'Strongly agree')             AS q34_strongly_agree,
    count_if(q34 = 'Agree')                      AS q34_agree,
    count_if(q34 = 'Neither agree nor disagree') AS q34_neutral,
    count_if(q34 = 'Disagree')                   AS q34_disagree,
    count_if(q34 = 'Strongly disagree')          AS q34_strongly_disagree
  FROM base
  GROUP BY GROUPING SETS ((), (agency_size), (classification), (age_band), (gender),
                 (agency_size, classification), (agency_size, age_band), (agency_size, gender),
                 (classification, age_band), (classification, gender), (age_band, gender))
)
SELECT breakdown, agency_size, classification, age_band, gender,
       n_q34, n_q34 < 10 AS suppressed,
       CASE WHEN n_q34 >= 10 THEN round(100 * n_burnt / n_q34, 1) END            AS burnout_pct,
       CASE WHEN n_q33 >= 10 THEN round(100 * n_stressed / n_q33, 1) END         AS stress_pct,
       CASE WHEN n_q32 >= 10 THEN round(100 * n_demanding / n_q32, 1) END        AS demanding_pct,
       CASE WHEN n_q31 >= 10 THEN round(100 * n_fair_poor_health / n_q31, 1) END AS fair_poor_health_pct,
       n_q33, n_q32, n_q31,
       CASE WHEN n_q34 >= 10 THEN q34_strongly_agree END    AS q34_strongly_agree,
       CASE WHEN n_q34 >= 10 THEN q34_agree END             AS q34_agree,
       CASE WHEN n_q34 >= 10 THEN q34_neutral END           AS q34_neutral,
       CASE WHEN n_q34 >= 10 THEN q34_disagree END          AS q34_disagree,
       CASE WHEN n_q34 >= 10 THEN q34_strongly_disagree END AS q34_strongly_disagree
FROM agg;
