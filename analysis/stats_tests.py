"""Tracker 4.3 – does burnout differ by group, and by how much?

Reads group counts from gold_burnout_by_group via the Databricks CLI and runs, for each one-way breakdown:
  * chi-square test of independence (burnt out yes/no x group)   -> is there a difference?
  * Cramer's V                                                     -> how big is it? (effect size)
and, for the largest pairwise gap in each breakdown:
  * risk difference with a 95% confidence interval, and Cohen's h.
Only groups with a stated value and n >= 10 are tested.
Usage:  python3 analysis/stats_tests.py   (needs the databricks CLI on PATH and a configured profile)
"""
import json, math, subprocess, itertools
from scipy.stats import chi2_contingency

SQL = """SELECT breakdown, agency_size, classification, age_band, gender, n_valid, n_burnt
FROM da_project.aps_census_26.gold_burnout_by_group
WHERE breakdown IN ('Agency size','Classification','Age','Gender') AND NOT suppressed"""
DIM = {'Agency size': 'agency_size', 'Classification': 'classification', 'Age': 'age_band', 'Gender': 'gender'}
EXCLUDE = {'Not stated', 'Prefer not to say'}

rows = json.loads(subprocess.run(['databricks', 'experimental', 'aitools', 'tools', 'query', SQL, '-o', 'json'],
                                 capture_output=True, text=True, check=True).stdout)


def label_v(v):  # conventional thresholds for Cramer's V with 1 degree of freedom per row
    return 'negligible' if v < 0.1 else 'small' if v < 0.3 else 'medium' if v < 0.5 else 'large'


def label_h(h):
    h = abs(h)
    return 'negligible' if h < 0.2 else 'small' if h < 0.5 else 'medium' if h < 0.8 else 'large'


print('| Breakdown | Groups | n | Chi-square (df) | p-value | Cramér\'s V | Largest gap | Risk difference (95% CI) | Cohen\'s h |')
print('|---|---|---|---|---|---|---|---|---|')
for bd, col in DIM.items():
    g = [(r[col], int(r['n_valid']), int(r['n_burnt'])) for r in rows if r['breakdown'] == bd and r[col] not in EXCLUDE]
    table = [[b, n - b] for _, n, b in g]
    chi2, p, dof, _ = chi2_contingency(table, correction=False)
    n_tot = sum(n for _, n, _ in g)
    v = math.sqrt(chi2 / n_tot)  # 2 columns -> min(r-1, c-1) = 1
    (a, na, ba), (c, nc, bc) = max(itertools.combinations(g, 2), key=lambda x: abs(x[0][2] / x[0][1] - x[1][2] / x[1][1]))
    if ba / na < bc / nc:
        (a, na, ba), (c, nc, bc) = (c, nc, bc), (a, na, ba)
    p1, p2 = ba / na, bc / nc
    rd = p1 - p2
    se = math.sqrt(p1 * (1 - p1) / na + p2 * (1 - p2) / nc)
    h = 2 * math.asin(math.sqrt(p1)) - 2 * math.asin(math.sqrt(p2))
    p_txt = '< 0.001' if p < 0.001 else f'{p:.3f}'
    print(f"| {bd} | {len(g)} | {n_tot:,} | {chi2:,.1f} ({dof}) | {p_txt} | {v:.3f} ({label_v(v)}) | "
          f"{a} {100*p1:.1f}% vs {c} {100*p2:.1f}% | {100*rd:+.1f} pts ({100*(rd-1.96*se):+.1f} to {100*(rd+1.96*se):+.1f}) | "
          f"{h:.2f} ({label_h(h)}) |")
