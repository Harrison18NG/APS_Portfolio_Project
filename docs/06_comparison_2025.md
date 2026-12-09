# 2026 vs 2025 comparison (tracker 6.1)

*Script: `analysis/compare_2025.py` · 2025 source: `2025 APS Overall results.pdf` (APSC Highlights Report, APS Overall excl. non-APS),
transcribed to `data/reference/aps_2025_overall_highlights.csv` with PDF page numbers · output: `data/gold/comparison_2025_2026.csv`*

## Bottom line
- **Burnout is up slightly:** 28% (2025) → **30.6%** (2026). Because the 2025 figure is the sum of two rounded numbers (7% + 21%),
  the true change is somewhere between about **+1.6 and +3.6 points** – **below** the report's own 5-point "worthy of attention" line.
- **Engagement index 75 → 74 (−1).** Our 2026 figure (73.95) matches the published 2026 index of 74 (2026 APS Overall results, p.3: "74, −1 from 2025").
- **Other wellbeing measures are flat (+1 point each):** stress 28 → 28.7%, emotionally demanding 27 → 28.0%,
  fair/poor health 16 → 16.7%, workload well above capacity 17 → 17.6%, want to leave within 12 months 29 → 29.6%.
- **A broad, small dip in % positive:** **60 of 61** matched agree-scale items are lower in our unrounded 2026 figures
  (mean −1.8 pts, range −4.7 to +0.9); the published 2026 report shows 56 down and 5 unchanged (whole numbers).
  Largest falls: fair pay (66 → 61.3), agency inspires me (67 → 63.4), job security (86 → 82.2), change managed well (48 → 43.6),
  **agency cares about my wellbeing (69 → 65.2)** – the last is part of our at-risk definition and the 5th-largest burnout driver.
- **Only one item reaches the 5-point line** (fair pay, −5 after rounding; −4.7 unrounded) – so this is a pattern of small drops,
  not a single big change.

## Validation against the published 2026 report ✔ (resolved 2026-12-09)
`2026 APS Overall results.pdf` (APSC Highlights Report, APS Overall excl. non-APS) was added to check our 2026 numbers:
- **Responses: 149,668** – exactly the raw row count of `aps_dataset`.
- **All 61 matched items: our % positive = the published % positive** (whole numbers, 61 of 61) – see
  `data/reference/aps_2026_published_check.csv`. Burnout categories match too (Strongly agree 8%, Agree 22%).
- **The published report shows the same dip:** 56 of 61 items down vs 2025, 5 unchanged, none up.
- So the denominator assumption holds, our method reproduces APSC's, and **the broad small decline is real**, not a method artefact.
- Bug caught on the way: Python's `round()` rounds .5 to the nearest even number (86.5 → 86); APSC rounds .5 up. Five items
  looked 1 point off until the script used round-half-up on unrounded values (also avoiding double rounding).

## What we can and can't claim
| Claim | Supported? |
|---|---|
| "Burnout is slightly higher than in 2025 (about +2 to +3 points)" | ✔ with the rounding caveat |
| "Engagement fell by 1 point (75 → 74)" | ✔ published figures |
| "Views of the agency fell slightly but almost across the board (56 of 61 items down, none up)" | ✔ confirmed by the published 2026 report |
| "Burnout rose *because* agency care fell" | ✘ two survey years, no causal design |

## Method
- Agree-scale items: % Agree + Strongly agree ÷ everyone who gave a scale answer (blanks, "Do not know", "Not applicable" excluded).
- Category items (`q31`–`q34`, `q36`, `q43`): % of people who answered. Combined headlines add the published 2025 categories.
- Change = 2026 rounded to a whole number − 2025 published whole number. ±1 can be rounding alone.
- 61 agree items matched to 2026 codes **word for word** (automatic match, ratio 1.0, then checked); 2 innovation items whose
  wording was split in the PDF text layer were left out rather than guessed.

## Full table (headlines and agree items, sorted by size of change)
| Item | Measure | Wording / category | 2025 | 2026 | Change (pts) | n 2026 |
|---|---|---|---|---|---|---|
| q19g | % positive | I am fairly remunerated (e.g. salary, superannuation) for the work that I do | 66 | 61.3 | -5 | 147,621 |
| q18f | % positive | My agency really inspires me to do my best work every day | 67 | 63.4 | -4 | 148,052 |
| q19i | % positive | I am satisfied with the stability and security of my job | 86 | 82.2 | -4 | 147,657 |
| q26e | % positive | Change is managed well in my agency | 48 | 43.6 | -4 | 145,218 |
| q29d | % positive | I think my agency cares about my health and wellbeing | 69 | 65.2 | -4 | 144,932 |
| q18c | % positive | I would recommend my agency as a good place to work | 77 | 73.9 | -3 | 148,127 |
| q19c | % positive | Overall, I am satisfied with my job | 77 | 74.5 | -3 | 147,557 |
| q19f | % positive | I am satisfied with the recognition I receive for doing a good job | 69 | 66.1 | -3 | 147,563 |
| q19k | % positive | Where appropriate, I am able to take part in decisions that affect my job | 72 | 69.2 | -3 | 147,447 |
| q20j | % positive | My workgroup has the tools and resources we need to perform well | 60 | 57.2 | -3 | 146,743 |
| q24g | % positive | My SES manager creates an environment that enables us to deliver our best | 68 | 65.2 | -3 | 144,100 |
| q25a | % positive | In my agency, the SES work as a team | 58 | 55.2 | -3 | 132,563 |
| q25b | % positive | In my agency, the SES clearly articulate the direction and priorities for our agency | 67 | 63.9 | -3 | 139,348 |
| q26b | % positive | Internal communication within my agency is effective | 62 | 58.5 | -3 | 145,260 |
| q29c | % positive | My agency does a good job of promoting health and wellbeing | 71 | 67.9 | -3 | 144,894 |
| q30g | % positive | Staff are consulted about change at work | 52 | 48.9 | -3 | 144,509 |
| q34 | Headline (combined categories) | Burnout: Agree + Strongly agree | 28 | 30.6 | +3 | 144,583 |
| q18a | % positive | I feel a strong personal attachment to my agency | 65 | 63.0 | -2 | 148,088 |
| q18b | % positive | I am proud to work in my agency | 81 | 78.7 | -2 | 148,127 |
| q18e | % positive | I feel committed to my agency's goals | 88 | 85.8 | -2 | 148,115 |
| q19b | % positive | I am happy to go the 'extra mile' at work when required | 91 | 88.8 | -2 | 147,632 |
| q19h | % positive | I am satisfied with my non-monetary employment conditions (e.g. leave, flexible work arrangements, other benefits) | 85 | 82.9 | -2 | 147,647 |
| q20f | % positive | The people in my workgroup use time and resources efficiently | 75 | 73.0 | -2 | 146,762 |
| q20h | % positive | When changes occur, the impacts are communicated well within my workgroup | 67 | 65.2 | -2 | 146,829 |
| q24c | % positive | My SES manager clearly articulates the direction and priorities for our area | 71 | 69.5 | -2 | 144,181 |
| q24d | % positive | My SES manager promotes cooperation within and between agencies | 70 | 67.8 | -2 | 143,907 |
| q24e | % positive | My SES manager encourages innovation and creativity | 68 | 66.5 | -2 | 144,091 |
| q26c | % positive | I believe strongly in the purpose and objectives of the APS | 89 | 87.3 | -2 | 145,330 |
| q26d | % positive | My agency supports and actively promotes an inclusive workplace culture | 84 | 82.2 | -2 | 145,286 |
| q26f | % positive | The culture in my agency supports people to act with integrity | 81 | 79.1 | -2 | 145,305 |
| q26g | % positive | I am supported to use my expertise to provide frank and fearless advice | 70 | 67.9 | -2 | 145,118 |
| q28d | % positive | My agency inspires me to come up with new or better ways of doing things | 59 | 57.1 | -2 | 144,758 |
| q30d | % positive | I receive the respect I deserve from my colleagues at work | 82 | 80.5 | -2 | 144,745 |
| q41 | % positive | During the last 12 months, the formal learning I have accessed has improved my performance | 59 | 56.5 | -2 | 129,258 |
| engagement_index | Index (0-100) | Employee Engagement Index score | 75 | 74.0 | -1 | 145,110 |
| q18d | % positive | I believe strongly in the purpose and objectives of my agency | 88 | 86.5 | -1 | 148,131 |
| q19a | % positive | I suggest ideas to improve our way of doing things | 86 | 86.9 | +1 | 147,511 |
| q19d | % positive | I work beyond what is required in my job to help my agency achieve its objectives | 78 | 76.9 | -1 | 147,480 |
| q19e | % positive | My job gives me opportunities to utilise my skills | 79 | 77.9 | -1 | 147,598 |
| q20a | % positive | The people in my workgroup value others’ individual skills and talents | 83 | 82.4 | -1 | 146,809 |
| q20b | % positive | People in my workgroup are comfortable checking with each other if they have questions about the right way to do something | 89 | 87.8 | -1 | 146,909 |
| q20d | % positive | The people in my workgroup are able to bring up problems and tough issues | 80 | 78.9 | -1 | 146,724 |
| q20e | % positive | The people in my workgroup demonstrate stewardship | 77 | 76.5 | -1 | 146,358 |
| q20g | % positive | My workgroup considers the people and businesses affected by what we do | 85 | 83.6 | -1 | 146,567 |
| q20i | % positive | My workgroup has the appropriate skills, capabilities and knowledge to perform well | 79 | 77.8 | -1 | 146,824 |
| q22a | % positive | My supervisor communicates effectively | 81 | 80.5 | -1 | 146,288 |
| q22d | % positive | My supervisor encourages my team to regularly review and improve our work | 83 | 82.3 | -1 | 146,148 |
| q22e | % positive | My supervisor is invested in my development | 78 | 77.1 | -1 | 146,185 |
| q22f | % positive | My supervisor provides me with helpful feedback to improve my performance | 79 | 78.2 | -1 | 146,156 |
| q22g | % positive | My supervisor actively ensures that everyone can be included in workplace activities | 85 | 84.0 | -1 | 146,099 |
| q22i | % positive | My supervisor invites a range of views, including those different to their own | 83 | 82.2 | -1 | 146,102 |
| q24a | % positive | My SES manager communicates effectively | 71 | 69.7 | -1 | 144,301 |
| q26a | % positive | I feel a strong personal attachment to the APS | 68 | 66.9 | -1 | 145,263 |
| q26h | % positive | I understand how my role contributes to achieving an outcome for the Australian public | 93 | 91.9 | -1 | 145,467 |
| q28c | % positive | People are recognised for coming up with new and innovative ways of working | 64 | 62.8 | -1 | 144,802 |
| q28e | % positive | My agency recognises and supports the notion that failure is a part of innovation | 51 | 50.3 | -1 | 144,473 |
| q30b | % positive | I have a choice in deciding how I do my work | 68 | 66.8 | -1 | 144,647 |
| q30c | % positive | My immediate supervisor encourages me | 78 | 76.9 | -1 | 144,664 |
| q30e | % positive | I am clear what my duties and responsibilities are | 84 | 83.3 | -1 | 144,887 |
| q31 | Headline (combined categories) | Health: Fair + Poor | 16 | 16.7 | +1 | 144,758 |
| q32 | Headline (combined categories) | Emotionally demanding: large + very large extent | 27 | 28.0 | +1 | 144,549 |
| q33 | Headline (combined categories) | Work stressful: Always + Often | 28 | 28.7 | +1 | 144,774 |
| q36 | Headline (combined categories) | Workload: well above capacity | 17 | 17.6 | +1 | 144,798 |
| q43 | Headline (combined categories) | Want to leave within 12 months (ASAP + 12 months) | 29 | 29.6 | +1 | 143,269 |
| q22b | % positive | My supervisor engages with staff on how to respond to future challenges | 80 | 79.5 | +0 | 146,080 |
| q22h | % positive | My supervisor ensures that my workgroup delivers on what we are responsible for | 88 | 87.7 | +0 | 146,173 |
| q24h | % positive | My SES manager routinely promotes the use of data and evidence to deliver outcomes | 69 | 68.5 | +0 | 143,804 |
| q29e | % positive | I believe my immediate supervisor cares about my health and wellbeing | 87 | 86.7 | +0 | 144,980 |
