import numpy as np, pandas as pd
from pathlib import Path
H=Path.home(); R=H/"restricted/silc_agmbench_gapfill_20261117"; S=H/"restricted/seven_islands_100yr_20261117"; N=R/"results/ne_cal"
PL=pd.read_csv(R/"plots.csv").set_index("PLOT_ID"); K=pd.read_csv(R/"key_start.csv",dtype={"stand_id":str}).set_index("plot_id")
SB=pd.read_csv(R/"silc_sdib.csv"); SB["plot_id"]=SB.sid.str[1:].astype(int); smx=SB.set_index("plot_id").sdimax/2.471054
LAB={'ne_base':'FVS-NE default','ne_si090':'FVS-NE SI x0.9','ne_si110':'FVS-NE SI x1.1','ne_sdi060':'FVS-NE SDImax x0.6','ne_sdi070':'FVS-NE SDImax x0.7','ne_sdi080':'FVS-NE SDImax x0.8','ne_sdi090':'FVS-NE SDImax x0.9','ne_sdi100':'FVS-NE brms SDImax','ne_sdi120':'FVS-NE SDImax x1.2',
 'ne_sdi100_m15':'FVS-NE brms SDImax + mort x1.5','ne_sdi100_b09':'FVS-NE brms SDImax + BAI x0.9','ne_sdi100_b09_m15':'FVS-NE brms SDImax + BAI x0.9 + mort x1.5','ne_sdi100_m20':'FVS-NE brms SDImax + mort x2','ne_bam030':'FVS-NE BAMAX 0.30 SDImax','ne_bam035':'FVS-NE BAMAX 0.35 SDImax','ne_bam040':'FVS-NE BAMAX 0.40 SDImax','ne_bam045':'FVS-NE BAMAX 0.45 SDImax','ne_bamsplit':'FVS-NE BAMAX hardwood 0.45, other 0.40'}
fr=[]
for k,l in LAB.items():
    f=N/f"{k}.csv"
    if f.exists(): fr.append(pd.read_csv(f).assign(arm=l,key=k))
for l,f in [("FVS-ACD 14.4 + SDImax cap",R/"results/g3dsilc_i0.csv"),("OSM 2.26.1",S/"results/osm.csv"),("FVS-NE (original run)",S/"results/fvs_ne.csv")]:
    x=pd.read_csv(f); x=x[x.year_offset.isin(range(0,101,5))]; fr.append(x[["plot_id","year_offset","ba_ft2ac","tpa","qmd_in","mcuft_ac"]].assign(arm=l,key="ref"))
D=pd.concat(fr,ignore_index=True)
c=D.groupby(["arm","plot_id"]).year_offset.nunique().unstack(0); full=c.index[(c==21).all(axis=1)]; D=D[D.plot_id.isin(full)].copy()
D["stratum"]=PL.loc[D.plot_id,"Matrix"].to_numpy(); D["stand"]=K.loc[D.plot_id,"stand_id"].to_numpy()
D["sdi"]=np.where(D.tpa>0,D.tpa*(D.qmd_in/10)**1.605,0); D["rd"]=D.sdi/smx.loc[D.plot_id].to_numpy()
D=D.sort_values(["arm","plot_id","year_offset"]); D["mai"]=(D.mcuft_ac-D.groupby(["arm","plot_id"]).mcuft_ac.transform("first"))/D.year_offset.replace(0,np.nan)
print("complete plots",len(full))
y=D[D.year_offset==100]
s=y.groupby("arm").agg(ba100=("ba_ft2ac","mean"),tpa100=("tpa","mean"),rd100=("rd","mean"),rd_gt1=("rd",lambda v:100*(v>1).mean()),mcuft100=("mcuft_ac","mean"),mai100=("mai","mean")).round(2)
mx=D.groupby(["arm","plot_id"]).ba_ft2ac.max().groupby("arm").apply(lambda v:100*(v>300).mean()).round(1); s["pct_peak_ba_gt300"]=mx
ref=D[D.arm=="FVS-ACD 14.4 + SDImax cap"].set_index(["stratum","year_offset"]).groupby(level=[0,1]).ba_ft2ac.mean()
osm=D[D.arm=="OSM 2.26.1"].set_index(["stratum","year_offset"]).groupby(level=[0,1]).ba_ft2ac.mean()
def rm(a,r): g=D[D.arm==a].groupby(["stratum","year_offset"]).ba_ft2ac.mean(); return float(np.sqrt(((g-r.reindex(g.index))**2).mean()))
s["rmse_vs_144_strata_traj"]=[round(rm(a,ref),1) for a in s.index]; s["rmse_vs_osm_strata_traj"]=[round(rm(a,osm),1) for a in s.index]
s.to_csv("out/ne_variants_year100_summary.csv"); print(s.sort_values("ba100").to_string())
b=y[y.arm=="FVS-NE default"].set_index("plot_id").ba_ft2ac
d=[]
for a,g in y.groupby("arm"):
    g=g.set_index("plot_id"); d.append(dict(arm=a,d_ba100=(g.ba_ft2ac-b.reindex(g.index)).mean()))
pd.DataFrame(d).round(1).to_csv("out/ne_variants_delta_vs_default.csv",index=False)
# strata curves for the figure
rows=[]
for (arm,st,yr),g in D.groupby(["arm","stratum","year_offset"]):
    rows.append(dict(arm=arm,stratum=st,year=int(yr),n_plots=len(g),ba=g.ba_ft2ac.mean(),p10=g.ba_ft2ac.quantile(.1),p90=g.ba_ft2ac.quantile(.9),mcuft=g.mcuft_ac.mean(),mai=g.mai.mean(),rd=g.rd.mean()))
pd.DataFrame(rows).round(3).to_csv("out/ne_variants_strata_curves.csv",index=False)
