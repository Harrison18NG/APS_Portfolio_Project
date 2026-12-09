# Interview prep – APS Workforce Health Check

*Model answers in my own voice. Every number is from this repo; the file it comes from is noted in brackets.
Practise saying each one in about 60 seconds. Don't memorise the wording: know the **point**, the **number** and the **why**.*

---

### 1. "Walk me through this project."
**Point:** a decision-first analysis of 149,668 survey responses, checked against the official results.
> The Secretary of a department needs to decide where to target wellbeing money. I turned that into four questions: where is
> burnout highest, who is most at risk, what goes with burnout, and how wellbeing varies. I cleaned the 2026 APS Census open data in
> Databricks using raw, clean and summary layers, built five summary tables, tested the differences statistically, compared
> with 2025, and checked my figures against APSC's published 2026 report. All 61 items I compared matched. The answer: about 3 in 10
> staff are burnt out (30.6%), and it is far more strongly linked to workload than to demographics. *(README, docs/01, docs/07)*

### 2. "Why did you measure burnout the way you did?"
**Point:** a direct question, and a denominator chosen on purpose.
> I used the single direct item, "I feel burned out by my work", Agree or Strongly agree. I didn't build it from workload questions,
> because I wanted to test those as *drivers*. Using them to define burnout too would be circular. The denominator is everyone who
> gave a valid answer, *including* neutral. My first attempt excluded neutral, which gave 45.1% instead of 30.6%. Neutral is a real
> opinion, so it belongs in the base. *(docs/01, AI log 2026-12-04)*

### 3. "What data-quality problems did you find?"
**Point:** problems that would silently break the numbers.
> Twelve are logged. The ones that matter most: missing answers stored as a single space, not NULL, in 230 columns, so `COUNT`
> counts blanks. 1,076 completely empty responses. A typo, "Niether", on 42,737 rows that splits the neutral category. And
> "Not applicable" and "Do not know" sitting inside answer scales. I fixed them in the clean layer and reconciled: 149,668 − 1,076 =
> 148,592 rows. *(docs/02, sql/02)*

### 4. "How did you decide who is 'at risk'?"
**Point:** a definition chosen for the decision, with its sensitivity shown.
> At risk means burnt out, *and* doesn't feel their agency cares about their wellbeing, *and* intends to leave within 12 months.
> That's 5.9%, or 8,369 of 142,221. I chose agency care rather than supervisor care because it's what the Secretary can act on.
> I also showed how sensitive it is: requiring both kinds of low care gives 2.0%, and either one gives 6.6%. A definition can
> triple a number, so I state it. *(docs/05, sql/04)*

### 5. "Your sample is huge. Isn't everything significant?"
**Point:** significance vs effect size.
> Yes, with ~145,000 people almost every gap has p < 0.001. So I reported effect sizes. By level, age and gender, Cramér's V is ≤ 0.08
> (negligible) and the largest Cohen's h is 0.34 (small). Workload conditions have h ≈ 1.2–1.3 (large). That contrast is the finding:
> who you are is far less strongly linked to burnout than how much work you have. *(docs/05, analysis/stats_tests.py)*

### 6. "Does workload *cause* burnout?"
**Point:** associations, not causes, and why.
> I can't say that from this data. It's one survey at one point in time, and burnt-out people may also rate their workload worse.
> What I can say is that staff who always or often face unrealistic time pressures report burnout at 68%, vs 10% for those who rarely or never do. That 58-point
> gap is the largest of 27 conditions I tested. It tells the Secretary where to look, not proof of what will work. *(docs/05)*

### 7. "How do you know your numbers are right?"
**Point:** reconcile to known totals and official figures.
> Three ways. Every summary table adds back to a known total. For example, the at-risk breakdowns all sum to 142,221. I rebuilt
> APSC's engagement index from its published method and got 73.95 against the published 74. And I compared 61 items with APSC's
> published 2026 report: 61 of 61 matched. That check also caught two bugs in the AI-written comparison: reading the wrong
> column, and Python rounding .5 to the nearest even number. *(docs/06, data/reference/aps_2026_published_check.csv)*

### 8. "Tell me about a mistake you made."
**Point:** a silent error, and the habit that caught it.
> In my driver query I typed 'Strongly Agree' with a capital A. The data says 'Strongly agree'. SQL raised no error. It just
> matched nothing, and my top driver gap came out as 33.6 points instead of 58.1. I caught it by reconciling to the known total
> of 44,234 burnt-out staff. Now I check every text filter against the actual distinct values. *(AI log 2026-12-06)*

### 9. "How did you use AI, and how do you know you can trust it?"
**Point:** AI built fast; I framed, decided and verified.
> I used Claude Code with the Databricks CLI. It profiled 232 columns, wrote most of the SQL and drafted documents. I decided the
> stakeholder, the burnout measure, the denominator, the at-risk definition and which claims hold up. I don't trust it by default.
> It made mistakes too: it quoted a group as 1 person when it was 167, and it misread a PDF column. Everything was checked
> against totals or official figures, and I logged it all, mistakes included. *(docs/ai_collaboration_log.md)*

### 10. "If managers can build dashboards with AI, why hire an analyst?"
**Point:** building is cheap; framing, defining and verifying aren't.
> In this project, none of the serious mistakes threw an error. Excluding neutral answers gives 45% burnout instead of 31%, and a
> capitalisation slip cuts the top driver gap from 58 to 34 points. A ~10-person "Not stated" group ranked first. Each would have produced a
> clean-looking dashboard with a wrong number. My job is to turn the question into a decision, choose definitions that hold up,
> reconcile to the truth, and say what the data can't support. *(README)*

### 11. "What would you recommend, and what would you do next?"
**Point:** recommendation with trade-offs, plus next steps. *(🧑 finalise after signing off docs/07)*
> My lean is to make workload and priority-setting the main investment, because it has the largest gaps and touches about a quarter of staff.
> I'd add a small targeted program for gender-diverse staff, who have 2–3× the average at-risk rate but are about 1,000 people.
> Next: agency-level data (not in the open file) to show *which* agencies, and a follow-up survey to test whether
> workload changes actually move burnout.

### 12. "What would you do differently?"
> Agree definitions and denominators with the stakeholder in writing before any analysis, and write the reconciliation checks
> first. They caught more errors than anything else. I'd also get agency names under a data-sharing agreement, because "which
> kinds of roles" is less actionable than "which agencies".

---

## Numbers to know cold
| Figure | Value |
|---|---|
| Responses / clean rows | 149,668 / 148,592 |
| Burnout | 30.6% (44,234 of 144,583); 2025: 28% |
| At risk | 5.9% (8,369 of 142,221); range 2.0–6.6% |
| Top gap | Unrealistic time pressures: 68.2% vs 10.1% = 58.1 pts |
| Highest groups | EL 34.1%, under-40 33.3%, non-binary 45.6% |
| Engagement | 74 (2025: 75); burnt out 67.2 vs not 77.0 |
| Validation | 61 of 61 items match APSC's published 2026 report |
