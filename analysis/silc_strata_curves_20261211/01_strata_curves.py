#!/usr/bin/env python3
"""SILC strata curves (11 Dec 2026): yield, MAI, PAI and within-strata plot spread by arm. Aggregates only; plot-level rows never leave the server.
MAI is net gain since inventory over elapsed years, (V_t - V_0)/t, because the plot files carry no stand age. PAI is (V_t - V_{t-5})/5.
Stratum = plots.csv Matrix. Bootstrap = stand clusters within stratum, 1000 draws, seed 20261211."""
import numpy as np, pandas as pd
from pathlib import Path
H=Path.home(); R=H/"restricted/silc_agmbench_gapfill_20261117"; S=H/"restricted/seven_islands_100yr_20261117"; O=Path("out")
PL=pd.read_csv(R/"plots.csv").set_index("PLOT_ID"); K=pd.read_csv(R/"key_start.csv",dtype={"stand_id":str}).set_index("plot_id")
ARMS=[("OSM 2.26.1",S/"results/osm.csv"),("FVS-NE",S/"results/fvs_ne.csv"),("AGM 8.42",R/"results/agm_v842.csv"),
 ("FVS-ACD 12.5.2 production",R/"results/prod_fix_ing1.csv"),("FVS-ACD 14.3 + SDImax cap",R/"results/x143e_cap_ingT0.csv"),
 ("FVS-ACD 14.4 + SDImax cap",R/"results/g3dsilc_i0.csv")]
fr=[]
for lab,f in ARMS:
    x=pd.read_csv(f); x=x[x.year_offset.isin(range(0,101,5))]
    for c in ("mcuft_ac","tcuft_ac"):
        if c not in x: x[c]=np.nan
    fr.append(x[["plot_id","year_offset","ba_ft2ac","tpa","qmd_in","mcuft_ac"]].assign(arm=lab))
D=pd.concat(fr,ignore_index=True)
c=D.groupby(["arm","plot_id"]).year_offset.nunique().unstack(0); full=c.index[(c==21).all(axis=1)]
D=D[D.plot_id.isin(full)].copy(); D["stratum"]=PL.loc[D.plot_id,"Matrix"].to_numpy(); D["stand"]=K.loc[D.plot_id,"stand_id"].to_numpy()
print("plots",len(full),"stands",D.stand.nunique())
D=D.sort_values(["arm","plot_id","year_offset"])
for v in ("ba_ft2ac","mcuft_ac"):
    g=D.groupby(["arm","plot_id"])[v]
    D["pai_"+v]=(D[v]-g.shift(1))/5
    D["mai_"+v]=(D[v]-g.transform("first"))/D.year_offset.replace(0,np.nan)
rng=np.random.default_rng(20261211); rows=[]
for (arm,st,yr),g in D.groupby(["arm","stratum","year_offset"]):
    r=dict(arm=arm,stratum=st,year=int(yr),n_plots=len(g),n_stands=g.stand.nunique(),tpa=g.tpa.mean(),qmd_in=np.sqrt(g.ba_ft2ac.mean()/g.tpa.mean()/0.005454154))
    for v in ("ba_ft2ac","mcuft_ac","pai_ba_ft2ac","mai_ba_ft2ac","pai_mcuft_ac","mai_mcuft_ac"):
        x=g[v].dropna()
        if len(x)==0: continue
        r[v]=x.mean(); q=x.quantile([.1,.25,.5,.75,.9]).to_numpy(); r[v+"_p10"],r[v+"_p25"],r[v+"_p50"],r[v+"_p75"],r[v+"_p90"]=q; r[v+"_sd"]=x.std()
        r[v+"_cv"]=x.std()/x.mean() if x.mean()!=0 else np.nan
        sg=g.loc[x.index].groupby("stand")[v]; sm=sg.sum().to_numpy(); n=sg.size().to_numpy()
        ix=rng.integers(0,len(sm),(1000,len(sm))); b=sm[ix].sum(1)/n[ix].sum(1); r[v+"_lo95"],r[v+"_hi95"]=np.percentile(b,[2.5,97.5])
    rows.append(r)
A=pd.DataFrame(rows); A.round(4).to_csv(O/"strata_curves.csv",index=False)
# culmination age of mean-volume MAI by arm x stratum
cu=[]
for (arm,st),g in A.dropna(subset=["mai_mcuft_ac"]).groupby(["arm","stratum"]):
    g=g[g.year>0]; j=g.mai_mcuft_ac.idxmax(); cu.append(dict(arm=arm,stratum=st,n_plots=int(g.n_plots.iloc[0]),mai_peak_year=int(g.loc[j,"year"]),mai_peak=g.loc[j,"mai_mcuft_ac"],y100_mcuft=g[g.year==100].mcuft_ac.iloc[0],mai100=g[g.year==100].mai_mcuft_ac.iloc[0]))
pd.DataFrame(cu).round(2).to_csv(O/"mai_culmination.csv",index=False)
# plot-level year-100 spread within stratum (quantiles only)
z=D[D.year_offset==100].groupby(["arm","stratum"]).ba_ft2ac.describe(percentiles=[.1,.5,.9]).round(1); z.to_csv(O/"y100_ba_spread.csv")
print(A.groupby("arm").size()); print(pd.DataFrame(cu).round(1).pivot(index="stratum",columns="arm",values="mai_peak_year").to_string())
