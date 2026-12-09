-- =====================================================================
-- 07_gold_engagement.sql - Employee Engagement Index by group  (tracker 3.2 / 3.3)
-- Source of the method: 2026 APS Employee Census Explanatory guide (repo root), p.9 and p.14.
--   Items (p.9, "Say, Stay, Strive"):
--     Say    q18b proud to work in my agency; q18c would recommend my agency; q19c satisfied with my job;
--            q18d believe in the purpose and objectives of my agency
--     Stay   q18a strong personal attachment to my agency; q18e committed to my agency's goals
--     Strive q19a suggest ideas; q19b happy to go the 'extra mile'; q19d work beyond what is required;
--            q18f my agency really inspires me to do my best work
--   Method (p.14): each answer scored 0/25/50/75/100 (silver *_score columns), averaged per person;
--   a person counts ONLY if they answered all 10 items; group score = mean of person scores.
--   Reconciliation: overall = 73.95 (n = 145,110) vs 74 published (tracker Facts & risks row 5).
-- Say / Stay / Strive sub-scores are OUR breakdown on the same base (not official APSC indices).
-- burnout_pct (q34 Agree/Strongly agree, base = answered q34) is repeated so both can be plotted together.
-- Privacy: every rate and outcome count is NULL where n_complete < 10 (group size n_complete kept).
-- (Fixed 2026-12-09: burnt / not-burnt counts were previously shown on suppressed rows.)
-- =====================================================================
CREATE OR REPLACE TABLE da_project.aps_census_26.gold_engagement_by_group
COMMENT 'Employee Engagement Index (APSC method) and Say/Stay/Strive by group, n<10 suppressed. Source: APSC, CC BY 3.0 AU.'
AS
WITH person AS (
  SELECT coalesce(agency_size, 'Not stated') AS agency_size, coalesce(classification, 'Not stated') AS classification,
         coalesce(age_band, 'Not stated') AS age_band, coalesce(gender, 'Not stated') AS gender, q34,
         (q18a_score + q18b_score + q18c_score + q18d_score + q18e_score + q18f_score
          + q19a_score + q19b_score + q19c_score + q19d_score) / 10.0  AS eng,
         CASE WHEN q18a_score + q18b_score + q18c_score + q18d_score + q18e_score + q18f_score
                   + q19a_score + q19b_score + q19c_score + q19d_score IS NOT NULL THEN
           (q18b_score + q18c_score + q19c_score + q18d_score) / 4.0 END AS say_score,
         CASE WHEN q18a_score + q18b_score + q18c_score + q18d_score + q18e_score + q18f_score
                   + q19a_score + q19b_score + q19c_score + q19d_score IS NOT NULL THEN
           (q18a_score + q18e_score) / 2.0 END                              AS stay_score,
         CASE WHEN q18a_score + q18b_score + q18c_score + q18d_score + q18e_score + q18f_score
                   + q19a_score + q19b_score + q19c_score + q19d_score IS NOT NULL THEN
           (q19a_score + q19b_score + q19d_score + q18f_score) / 4.0 END    AS strive_score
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
    count(eng) AS n_complete, avg(eng) AS eng, avg(say_score) AS say_s, avg(stay_score) AS stay_s, avg(strive_score) AS strive_s,
    count(CASE WHEN q34 IN ('Agree', 'Strongly agree') THEN eng END)        AS n_burnt_complete,
    avg(CASE WHEN q34 IN ('Agree', 'Strongly agree') THEN eng END)          AS eng_burnt,
    count(CASE WHEN q34 NOT IN ('Agree', 'Strongly agree') THEN eng END)    AS n_not_burnt_complete,
    avg(CASE WHEN q34 NOT IN ('Agree', 'Strongly agree') THEN eng END)      AS eng_not_burnt,
    count(q34) AS n_q34, count_if(q34 IN ('Agree', 'Strongly agree')) AS n_burnt
  FROM person
  GROUP BY GROUPING SETS ((), (agency_size), (classification), (age_band), (gender),
                 (agency_size, classification), (agency_size, age_band), (agency_size, gender),
                 (classification, age_band), (classification, gender), (age_band, gender))
),
scored AS (
  SELECT *, round(eng - first_value(CASE WHEN breakdown = 'Overall' THEN eng END, true) OVER (), 1) AS gap
  FROM agg
)
SELECT breakdown, agency_size, classification, age_band, gender,
       n_complete, n_complete < 10 AS suppressed,
       CASE WHEN n_complete >= 10 THEN round(eng, 1) END      AS engagement_index,
       CASE WHEN n_complete >= 10 THEN gap END                AS gap_vs_overall_pts,
       CASE WHEN n_complete >= 10 THEN round(say_s, 1) END    AS say_score,
       CASE WHEN n_complete >= 10 THEN round(stay_s, 1) END   AS stay_score,
       CASE WHEN n_complete >= 10 THEN round(strive_s, 1) END AS strive_score,
       CASE WHEN n_complete >= 10 THEN n_burnt_complete END AS n_burnt_complete, CASE WHEN n_burnt_complete >= 10 THEN round(eng_burnt, 1) END AS engagement_burnt,
       CASE WHEN n_complete >= 10 THEN n_not_burnt_complete END AS n_not_burnt_complete, CASE WHEN n_not_burnt_complete >= 10 THEN round(eng_not_burnt, 1) END AS engagement_not_burnt,
       CASE WHEN n_complete >= 10 THEN n_q34 END AS n_q34, CASE WHEN n_complete >= 10 AND n_q34 >= 10 THEN round(100 * n_burnt / n_q34, 1) END AS burnout_pct,
       CASE WHEN n_complete >= 10
             AND agency_size NOT IN ('Not stated') AND classification NOT IN ('Not stated')
             AND age_band NOT IN ('Not stated', 'Prefer not to say') AND gender NOT IN ('Not stated', 'Prefer not to say')
            THEN dense_rank() OVER (PARTITION BY breakdown,
                   n_complete >= 10 AND agency_size <> 'Not stated' AND classification <> 'Not stated'
                   AND age_band NOT IN ('Not stated', 'Prefer not to say') AND gender NOT IN ('Not stated', 'Prefer not to say')
                 ORDER BY round(eng, 1) ASC) END AS rank_lowest_in_breakdown
FROM scored;
