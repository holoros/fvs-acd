import pandas as pd, numpy as np, os
R=os.path.expanduser('~/restricted/silc_agmbench_gapfill_20261117/results/')
P=pd.read_csv(os.path.expanduser('~/restricted/silc_agmbench_gapfill_20261117/plots.csv'))[['PLOT_ID','Matrix']].set_index('PLOT_ID')
def sm(f):
    d=pd.read_csv(f); d=d[d.year_offset.isin(range(0,101,5))]; d['s']=P.loc[d.plot_id,'Matrix'].to_numpy()
    return d.groupby(['s','year_offset']).ba_ft2ac.mean()
ref=sm(R+'g3dsilc_i0.csv'); rows=[]
for c,n in [('0.30','ne_bam030'),('0.35','ne_bam035'),('0.40','ne_bam040'),('0.45','ne_bam045'),('split','ne_bamsplit')]:
    a=sm(R+f'ne_cal/{n}.csv'); e=(a-ref).dropna()
    for s,g in e.groupby(level=0): rows.append(dict(stratum=s,cap=c,rmse_ft2ac=float(np.sqrt((g**2).mean()))))
pd.DataFrame(rows).round(2).to_csv('out/deck_bamax_rmse_heat.csv',index=False); print(len(rows))
