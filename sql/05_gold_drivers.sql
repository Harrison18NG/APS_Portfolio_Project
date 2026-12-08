-- =====================================================================
-- 05_gold_drivers.sql - Sub-question 2b: WHAT goes with burnout?  (tracker 4.2)
-- For each candidate workplace condition: burnout rate when the condition is PRESENT vs ABSENT.
--   gap_pts   = burnout % (present) - burnout % (absent), in percentage points
--   reach_pct = share of respondents with the condition present (how many people it affects)
-- Direction is set per item from its wording: for positively worded items (e.g. q30d respect)
-- the condition "present" is the NEGATIVE answer (Rarely/Never, Disagree).
-- Excluded on purpose: q31, q32, q33 (other wellbeing OUTCOMES, not drivers - avoids circular reasoning).
-- Association only - not causal. Drivers overlap (e.g. q30a, q30h, q37c all describe workload).
-- =====================================================================
CREATE OR REPLACE TABLE da_project.aps_census_26.gold_driver_ranking
COMMENT 'Burnout rate with vs without each workplace condition (gap in points, reach). Association only. Source: APSC, CC BY 3.0 AU.'
AS
WITH cfg AS (
  SELECT * FROM VALUES
    ('q30a', 'Unrealistic time pressures',                     'Workload',        array('Always','Often'),  array('Rarely','Never'),  true),
    ('q30h', 'Too many different tasks in too little time',     'Workload',        array('Always','Often'),  array('Rarely','Never'),  false),
    ('q37c', 'Too many competing priorities',                   'Workload',        array('To a great extent','To a very great extent'), array('Not at all','Very little'), true),
    ('q36',  'Workload well above capacity',                    'Workload',
             array('Well above capacity - too much work'),
             array('At capacity - about the right amount of work to do','Slightly below capacity - available for more work','Well below capacity - not enough work'), false),
    ('q30f', 'Strained relationships at work',                  'Relationships',   array('Always','Often'),  array('Rarely','Never'),  true),
    ('q30d', 'Not receiving respect from colleagues',           'Relationships',   array('Rarely','Never'),  array('Always','Often'),  true),
    ('q37g', 'Lack of inclusiveness in workgroup',              'Relationships',   array('To a great extent','To a very great extent'), array('Not at all','Very little'), false),
    ('q37a', 'Lack of clarity around role',                     'Clarity',         array('To a great extent','To a very great extent'), array('Not at all','Very little'), true),
    ('q37b', 'Lack of clarity around priorities',               'Clarity',         array('To a great extent','To a very great extent'), array('Not at all','Very little'), false),
    ('q30e', 'Not clear on duties and responsibilities',        'Clarity',         array('Rarely','Never'),  array('Always','Often'),  false),
    ('q30b', 'Little choice in how I do my work',               'Autonomy',        array('Rarely','Never'),  array('Always','Often'),  false),
    ('q19k', 'Cannot take part in decisions affecting my job',  'Autonomy',        array('Disagree','Strongly disagree'), array('Agree','Strongly agree'), false),
    ('q30c', 'Supervisor does not encourage me',                'Supervisor',      array('Rarely','Never'),  array('Always','Often'),  false),
    ('q29e', 'Supervisor not seen to care about my wellbeing',  'Supervisor',      array('Disagree','Strongly disagree'), array('Agree','Strongly agree'), false),
    ('q22f', 'No helpful feedback from supervisor',             'Supervisor',      array('Disagree','Strongly disagree'), array('Agree','Strongly agree'), false),
    ('q29d', 'Agency not seen to care about my wellbeing',      'Agency support',  array('Disagree','Strongly disagree'), array('Agree','Strongly agree'), false),
    ('q30g', 'Staff not consulted about change',                'Agency support',  array('Rarely','Never'),  array('Always','Often'),  false),
    ('q19f', 'Not satisfied with recognition',                  'Reward',          array('Disagree','Strongly disagree'), array('Agree','Strongly agree'), false),
    ('q19g', 'Not fairly remunerated',                          'Reward',          array('Disagree','Strongly disagree'), array('Agree','Strongly agree'), false),
    ('q20j', 'Workgroup lacks tools and resources',             'Resources',       array('Disagree','Strongly disagree'), array('Agree','Strongly agree'), false),
    ('q37d', 'Administrative processes (barrier)',              'Systems',         array('To a great extent','To a very great extent'), array('Not at all','Very little'), false),
    ('q37e', 'Technology (barrier)',                            'Systems',         array('To a great extent','To a very great extent'), array('Not at all','Very little'), false),
    ('q37f', 'Internal communication (barrier)',                'Systems',         array('To a great extent','To a very great extent'), array('Not at all','Very little'), false),
    ('q37h', 'Multiple layers of decision making (barrier)',    'Systems',         array('To a great extent','To a very great extent'), array('Not at all','Very little'), false),
    ('q37i', 'Decision authority higher than required (barrier)','Systems',        array('To a great extent','To a very great extent'), array('Not at all','Very little'), false),
    ('q37l', 'Flexible work practices not supported (barrier)', 'Flexibility',     array('To a great extent','To a very great extent'), array('Not at all','Very little'), false),
    ('q37n', 'Lack of access to learning and development (barrier)','Development', array('To a great extent','To a very great extent'), array('Not at all','Very little'), false)
  AS cfg(item, driver, theme, present_vals, absent_vals, analyst_candidate)
),
long AS (
  SELECT int(q34 IN ('Agree', 'Strongly agree')) AS burnt,
         stack(27, 'q30a', q30a, 'q30h', q30h, 'q37c', q37c, 'q36', q36, 'q30f', q30f, 'q30d', q30d, 'q37g', q37g,
                   'q37a', q37a, 'q37b', q37b, 'q30e', q30e, 'q30b', q30b, 'q19k', q19k, 'q30c', q30c, 'q29e', q29e,
                   'q22f', q22f, 'q29d', q29d, 'q30g', q30g, 'q19f', q19f, 'q19g', q19g, 'q20j', q20j, 'q37d', q37d,
                   'q37e', q37e, 'q37f', q37f, 'q37h', q37h, 'q37i', q37i, 'q37l', q37l, 'q37n', q37n) AS (item, answer)
  FROM da_project.aps_census_26.silver_responses
  WHERE q34 IS NOT NULL
),
agg AS (
  SELECT c.item, c.driver, c.theme, c.analyst_candidate,
         count(l.answer)                                                        AS n_answered,
         count_if(array_contains(c.present_vals, l.answer))                     AS n_present,
         count_if(array_contains(c.absent_vals,  l.answer))                     AS n_absent,
         avg(CASE WHEN array_contains(c.present_vals, l.answer) THEN l.burnt END) AS rate_present,
         avg(CASE WHEN array_contains(c.absent_vals,  l.answer) THEN l.burnt END) AS rate_absent
  FROM long l JOIN cfg c ON l.item = c.item
  WHERE l.answer IS NOT NULL
    AND l.answer NOT IN ('Do not know', 'Not applicable')
  GROUP BY ALL
)
SELECT item, driver, theme, analyst_candidate,
       n_answered, n_present, n_absent,
       round(100 * n_present / n_answered, 1)        AS reach_pct,
       round(100 * rate_present, 1)                   AS burnout_pct_present,
       round(100 * rate_absent, 1)                    AS burnout_pct_absent,
       round(100 * (rate_present - rate_absent), 1)   AS gap_pts,
       round(rate_present / rate_absent, 2)           AS relative_risk,
       rank() OVER (ORDER BY rate_present - rate_absent DESC) AS rank_by_gap,
       -- "excess burnt-out people": how many more burnt out than if the present group had the absent group's rate
       round(n_present * (rate_present - rate_absent)) AS excess_burnt_people,
       rank() OVER (ORDER BY n_present * (rate_present - rate_absent) DESC) AS rank_by_excess
FROM agg
WHERE n_present >= 10 AND n_absent >= 10;
