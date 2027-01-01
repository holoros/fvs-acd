#!/usr/bin/env python3
"""Compare conifer Li taper refits with (a) the later fitted parameter file
SW.Kozak.Parms2.csv and (b) the published LiWeiskittel2012 coefficients.

Inputs (paths as arguments, defaults in the run directory):
  refit fixed effects: li_conifer_fixef_check.csv (11 species minus WP, TA),
                       v_wp_v3/out/WP_fixef.csv, v_ta3/out/TA_fixef.csv
  SW.Kozak.Parms2.csv, LiWeiskittel2012Coefficients.csv
Output: li_conifer_refit_vs_parms2.csv (parameter level) and a printed
median absolute percent difference per species.
"""
import sys, numpy as np, pandas as pd
P = ['alpha0','alpha1','alpha2','beta1','beta2','beta3','beta4','beta5','beta6']
M = dict(zip(P, ['a0','a1','a2','b1','b2','b3','b4','b5','b6']))
p2 = pd.read_csv('SW.Kozak.Parms2.csv').set_index('Spp')
pub = pd.read_csv('LiWeiskittel2012Coefficients.csv').set_index('Species')
rows = []
chk = pd.read_csv('li_conifer_fixef_check.csv')
for s in chk.species.unique():
    d = chk[chk.species == s].set_index('param')
    for p in P: rows.append((s, p, d.loc[p, 'refit']))
for s, f in [('WP', 'v_wp_v3/out/WP_fixef.csv'), ('TA', 'v_ta3/out/TA_fixef.csv')]:
    e = pd.read_csv(f).est.values
    for p, v in zip(P, e[:9]): rows.append((s, p, v))
out = pd.DataFrame(rows, columns=['species', 'param', 'refit'])
out['parms2'] = [p2.loc[s, M[p]] for s, p in zip(out.species, out.param)]
out['published'] = [pub.loc[s, p] for s, p in zip(out.species, out.param)]
pct = lambda a, b: np.where(np.abs(b) > 1e-9, 100 * (a - b) / np.abs(b), np.nan)
out['pct_refit_vs_parms2'] = pct(out.refit, out.parms2)
out['pct_published_vs_parms2'] = pct(out.published, out.parms2)
out['pct_refit_vs_published'] = pct(out.refit, out.published)
out.round(4).to_csv('li_conifer_refit_vs_parms2.csv', index=False)
print(out.groupby('species')[['pct_refit_vs_parms2', 'pct_published_vs_parms2', 'pct_refit_vs_published']]
      .agg(lambda x: np.nanmedian(np.abs(x))).round(1).to_string())
