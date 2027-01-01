import pandas as pd, numpy as np, os
R=os.path.expanduser('~/restricted/silc_agmbench_gapfill_20261117'); res=R+'/results/'
P=pd.read_csv(R+'/plots.csv',usecols=['PLOT_ID','Matrix','Stand','INV_YEAR']).set_index('PLOT_ID')
d=pd.read_csv(res+'g3dsilc_i0.csv'); d=d[d.year_offset==0].set_index('plot_id')
print(sorted(d.columns))
d=d.join(P,how='inner'); FA,FV,FT=0.229568,0.069972,1/0.404686
d['ba']=d.ba_ft2ac*FA; d['vol']=d.mcuft_ac*FV; d['tpa_ha']=d.tpa*FT; d['qmd_cm']=d.qmd_in*2.54; d['topht_m']=d.topht_ft*0.3048
rows=[]
for s,g in list(d.groupby('Matrix'))+[('All',d)]:
    rows.append(dict(stratum=s,plots=len(g),stands=g.Stand.nunique(),meas_yr_min=int(g.INV_YEAR.min()),meas_yr_median=int(g.INV_YEAR.median()),meas_yr_max=int(g.INV_YEAR.max()),
      ba_m2ha=g.ba.mean(),ba_sd=g.ba.std(),stems_ha=g.tpa_ha.mean(),stems_sd=g.tpa_ha.std(),qmd_cm=g.qmd_cm.mean(),qmd_sd=g.qmd_cm.std(),topht_m=g.topht_m.mean(),topht_sd=g.topht_m.std(),vol_m3ha=g.vol.mean(),vol_sd=g.vol.std()))
O=pd.DataFrame(rows).round(2); O.to_csv('out/last_remeasurement_by_strata.csv',index=False); print(O.to_string())
