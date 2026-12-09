"""Tracker 6.1 – 2026 (open dataset, our calculation) vs 2025 (APSC published Highlights Report, APS Overall).

Inputs
  data/reference/aps_2025_overall_highlights.csv  – 2025 figures transcribed from "2025 APS Overall results.pdf"
                                                     (whole-number %, as published; pdf_page = page of that PDF)
  da_project.aps_census_26.silver_responses        – 2026 answers (via the databricks CLI)
Output
  data/gold/comparison_2025_2026.csv and a markdown table on stdout.

Method (2026 side, chosen to match how the 2025 report presents figures)
  * Agree-scale items: % positive = Agree + Strongly agree / everyone who gave a scale answer
    (blanks and "Do not know"/"Not applicable" excluded – silver *_score is NULL for those).
  * Category items (q31–q34, q36, q43): % of people who answered the question.
  * Engagement index: APSC method (Explanatory guide p.14), respondents who answered all 10 items.
  * ASSUMPTION: the 2025 report uses the same denominators. Inferred from its category %s summing to ~100 with no
    blank/"don't know" category; the report does not state it.
  * Change = 2026 rounded to a whole number minus the published 2025 whole number. Because 2025 is rounded,
    changes of +/-1 can be rounding alone. The report itself treats +/-5 points as "worthy of attention" (p.2).
Usage:  python3 analysis/compare_2025.py
"""
import csv, json, subprocess
from decimal import Decimal, ROUND_HALF_UP
from collections import defaultdict

SILVER = 'da_project.aps_census_26.silver_responses'
REF = 'data/reference/aps_2025_overall_highlights.csv'
OUT = 'data/gold/comparison_2025_2026.csv'
CATEGORY_ITEMS = ['q31', 'q32', 'q33', 'q34', 'q36', 'q43']
ENG = ['q18a', 'q18b', 'q18c', 'q18d', 'q18e', 'q18f', 'q19a', 'q19b', 'q19c', 'q19d']
# Headline groupings (2025 value = sum of the published rounded categories, so it can be off by ~1 point)
COMBINED = {
    ('q34', 'Burnout: Agree + Strongly agree'): ['Strongly agree', 'Agree'],
    ('q33', 'Work stressful: Always + Often'): ['Always', 'Often'],
    ('q32', 'Emotionally demanding: large + very large extent'): ['To a very large extent', 'To a large extent'],
    ('q31', 'Health: Fair + Poor'): ['Fair', 'Poor'],
    ('q36', 'Workload: well above capacity'): ['Well above capacity - too much work'],
    ('q43', 'Want to leave within 12 months (ASAP + 12 months)'): [
        'I want to leave my position as soon as possible', 'I want to leave my position within the next 12 months'],
}


def query(sql):
    out = subprocess.run(['databricks', 'experimental', 'aitools', 'tools', 'query', sql, '-o', 'json'],
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out)


def round_half_up(x):  # APSC rounds .5 up; Python's round() rounds .5 to even (86.5 -> 86), which caused 1-pt mismatches
    return int(Decimal(str(x)).quantize(Decimal('1'), rounding=ROUND_HALF_UP))


def norm(s):  # the 2025 PDF uses an en dash where the 2026 data uses a hyphen
    return s.replace('–', '-').strip()


ref = list(csv.DictReader(open(REF, encoding='utf-8')))
agree_items = [r['item'] for r in ref if r['measure'].startswith('% positive')]

# ---- 2026 side -------------------------------------------------------------------------------------------
pos_sql = 'SELECT ' + ', '.join(f'count({c}_score) AS n_{c}, count_if({c}_score >= 75) AS p_{c}' for c in agree_items) \
          + f' FROM {SILVER}'
pos = query(pos_sql)[0]
dist_sql = ' UNION ALL '.join(f"SELECT '{c}' AS item, {c} AS category, count(*) AS n FROM {SILVER} "
                              f"WHERE {c} IS NOT NULL GROUP BY {c}" for c in CATEGORY_ITEMS)
dist = defaultdict(dict)
for r in query(dist_sql):
    dist[r['item']][r['category']] = int(r['n'])
eng_sum = ' + '.join(f'{c}_score' for c in ENG)
eng = query(f'SELECT count(({eng_sum}) / 10.0) AS n, avg(({eng_sum}) / 10.0) AS idx FROM {SILVER}')[0]

rows = []


def add(item, measure, category, wording, v25, n26, k26=None, value26=None):
    v26 = value26 if value26 is not None else 100 * k26 / n26
    change = round_half_up(round(v26, 6)) - v25
    rows.append(dict(item=item, measure=measure, category=category, wording=wording, value_2025=v25,
                     value_2026=round(v26, 1), value_2026_rounded=round_half_up(round(v26, 6)), change_pts=change, n_2026=n26,
                     flag='5+ pts (worth attention)' if abs(change) >= 5 else
                          '2-4 pts' if abs(change) >= 2 else 'within rounding (0-1)'))


for r in ref:
    it, v25 = r['item'], int(r['pct_2025'])
    if r['measure'].startswith('% positive'):
        add(it, '% positive', 'Agree/Strongly agree', r['wording_2025'], v25, int(pos[f'n_{it}']), int(pos[f'p_{it}']))
    elif it == 'engagement_index':
        add(it, 'Index (0-100)', 'Index', r['wording_2025'], v25, int(eng['n']), value26=float(eng['idx']))
    else:
        d = dist[it]
        add(it, '% in category', norm(r['category']), r['wording_2025'], v25, sum(d.values()), d.get(norm(r['category']), 0))

ref_cat = {(r['item'], norm(r['category'])): int(r['pct_2025']) for r in ref}
for (it, label), cats in COMBINED.items():
    d = dist[it]
    add(it, 'Headline (combined categories)', ' + '.join(cats), label, sum(ref_cat[(it, c)] for c in cats),
        sum(d.values()), sum(d[c] for c in cats))

with open(OUT, 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0]))
    w.writeheader()
    w.writerows(rows)

print('| Item | Measure | Wording / category | 2025 | 2026 | Change (pts) | n 2026 |')
print('|---|---|---|---|---|---|---|')
for r in sorted(rows, key=lambda r: (-abs(r['change_pts']), r['item'])):
    if r['measure'] == '% in category':
        continue
    label = r['wording'] if r['measure'] != '% in category' else r['category']
    print(f"| {r['item']} | {r['measure']} | {label} | {r['value_2025']} | {r['value_2026']} | "
          f"{r['change_pts']:+d} | {r['n_2026']:,} |")
