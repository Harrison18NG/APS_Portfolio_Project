# Licence, attribution and privacy

*Tracker task 2.3*

## Source
**2026 APS Employee Census** – respondent-level open dataset published by the Australian Public Service Commission (APSC).
149,668 respondents (80% response rate); survey open 4 May – 5 June 2026.
Dataset page: https://data.gov.au/data/dataset/967da988-f633-492f-b367-34094b68a957

## Licence and attribution
Licensed under **Creative Commons Attribution 3.0 Australia (CC BY 3.0 AU)**
(https://creativecommons.org/licenses/by/3.0/au/).

> Source: *2026 APS Employee Census*, Australian Public Service Commission, licensed under CC BY 3.0 AU.
> This project's analysis, derived tables and conclusions are the author's own and are not endorsed by the APSC.

The data dictionary and questionnaire in this repository are APSC documents, included unchanged for reproducibility.

## Privacy rules applied
1. **n<10 suppression:** no figure is shown for any group with fewer than 10 respondents (APSC reporting rule).
2. **No re-identification:** no attempt to identify individuals; no other data is joined to the census.
   **Known, accepted residual risk – differencing:** because the gold tables publish both totals and sub-groups, a suppressed
   cell can be worked out by subtraction (parent total − visible sibling rows). Checked 2026-12-09: in the burnout, at-risk,
   wellbeing and engagement tables all 16 suppressed cells are recoverable this way (e.g. SES total minus the stated SES gender
   rows reveals the single SES non-binary respondent's burnout answer). It involves about 19 people, 10 of them the same
   "age and classification not stated" group. Accepted because the source is APSC's public, de-identified respondent-level file
   (the Explanatory guide states de-identified datasets are uploaded to data.gov.au), so these values can already be computed
   from the public data and the tables reveal nothing new; no agency is identifiable. Secondary suppression or rounding were
   rejected: they would hide large groups or break reconciliation to known totals (44,234 burnt out; 8,369 at risk).
3. **Sensitive sections** (discrimination, bullying/harassment, corruption) are out of scope except as aggregate context.
4. Only the published open data is used; no other data is joined to it.
