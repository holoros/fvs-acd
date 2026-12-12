import pandas as pd, numpy as np, os
R=os.path.expanduser('~/restricted/silc_agmbench_gapfill_20261117'); res=R+'/results/'
P=pd.read_csv(R+'/plots.csv')[['PLOT_ID','Matrix']].set_index('PLOT_ID')
def traj(f):
    d=pd.read_csv(f); d=d[d.year_offset.isin(range(0,101,5))]; d['s']=P.loc[d.plot_id,'Matrix'].to_numpy(); return d.groupby(['s','year_offset']).ba_ft2ac.mean().unstack()
refs={'14.4':traj(res+'g3dsilc_i0.csv'),'OSM':traj('/home/aaron/restricted/seven_islands_100yr_20261117/results/osm.csv')}
arms={c:traj(res+f'ne_cal/ne_bam{int(c*100):03d}.csv') for c in (.30,.35,.40,.45)}
rows=[]
for rn,rf in refs.items():
    common=rf.index.intersection(arms[.4].index)
    E=pd.DataFrame({c:((a.loc[common]-rf.loc[common])**2).mean(axis=1)**.5 for c,a in arms.items()})
    best=E.idxmin(axis=1)
    # leave-one-stratum-out: pick c minimizing pooled MSE on the other strata, score on held-out stratum
    cv=[]
    for s in common:
        tr=[c for c in arms]; m={c:((E.drop(s)[c]**2).mean()) for c in tr}; cs=min(m,key=m.get); cv.append(E.loc[s,cs])
    print(rn,'best c by stratum:',best.to_dict()); print(rn,'pooled RMSE by c',{c:round(float((E[c]**2).mean()**.5),1) for c in arms}, 'LOSO RMSE',round(float(np.mean(np.square(cv))**.5),1))
    # tuned-on-stratum floor
    print(rn,'per-stratum best RMSE mean',round(float(np.sqrt((E.min(axis=1)**2).mean())),1))
