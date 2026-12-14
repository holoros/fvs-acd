import pandas as pd, numpy as np, os
R=os.path.expanduser('~/restricted/silc_agmbench_gapfill_20261117'); res=R+'/results/'; S=os.path.expanduser('~/restricted/seven_islands_100yr_20261117/results/')
P=pd.read_csv(R+'/plots.csv')[['PLOT_ID','Matrix','Stand']].set_index('PLOT_ID')
ARMS={'OSM 2.26.1':S+'osm.csv','AGM 8.42':res+'agm_v842.csv','FVS-NE default':res+'ne_cal/ne_base.csv','FVS-NE calibrated (BAMAX split)':res+'ne_cal/ne_bamsplit.csv','FVS-ACD 12.5.2':res+'prod_fix_ing1.csv','FVS-ACD 14.4':res+'g3dsilc_i0.csv'}
def GRP(c):
    return 'Hardwood (H)' if c.startswith('H') else 'Spruce-hardwood (SH)' if c.startswith('SH') else 'Spruce (S)' if c.startswith('S') else 'Cedar and OS (C, OS)'
rng=np.random.default_rng(20261212); rows=[]
ids=pd.read_csv(res+'g3dsilc_i0.csv',usecols=['plot_id']).plot_id.unique()
def load(f):
    d=pd.read_csv(f); d=d[d.year_offset.isin(range(0,101,5))&d.plot_id.isin(ids)].sort_values(['plot_id','year_offset']); return d
for arm,f in ARMS.items():
    if f is None or not os.path.exists(f): print('skip',arm); continue
    d=load(f); d['stratum']=P.loc[d.plot_id,'Matrix'].to_numpy(); d['stand']=P.loc[d.plot_id,'Stand'].to_numpy()
    for v in ['ba_ft2ac','mcuft_ac']:
        if v not in d: continue
        w=d.pivot(index='plot_id',columns='year_offset',values=v)
        mai=w.sub(w[0],axis=0).div(w.columns.where(w.columns>0,np.nan),axis=1)
        pai=w.diff(axis=1).div(5)
        for kind,m in [('val',w),('mai',mai),('pai',pai)]:
            m=m.copy(); m['stratum']=P.loc[m.index,'Matrix'].to_numpy(); m['stand']=P.loc[m.index,'Stand'].to_numpy()
            for s,g in pd.concat([m.assign(stratum=m.stratum.map(GRP)),m.assign(stratum='All')]).groupby('stratum'):
                for t in [c for c in w.columns]:
                    x=g[t]; 
                    if x.isna().all(): continue
                    st=g.groupby('stand')[t].agg(['sum','count']).dropna(); 
                    bs=[]
                    sv,cv=st['sum'].to_numpy(),st['count'].to_numpy()
                    for _ in range(400):
                        ix=rng.integers(0,len(sv),len(sv)); bs.append(sv[ix].sum()/cv[ix].sum())
                    rows.append(dict(arm=arm,stratum=s,var=v,kind=kind,year=t,n_plots=int(x.notna().sum()),n_stands=len(sv),mean=float(x.mean()),lo95=float(np.percentile(bs,2.5)),hi95=float(np.percentile(bs,97.5)),p10=float(x.quantile(.1)),p90=float(x.quantile(.9))))
O=pd.DataFrame(rows); os.makedirs('out',exist_ok=True); O.round(3).to_csv('out/deck_curves_group.csv',index=False); print(O.shape, O.arm.unique())
