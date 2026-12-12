import numpy as np, pandas as pd
from pathlib import Path
R=Path.home()/"restricted/silc_agmbench_gapfill_20261117"; O=Path("out")
PL=pd.read_csv(R/"plots.csv").set_index("PLOT_ID")
SB=pd.read_csv(R/"silc_sdib.csv"); SB["plot_id"]=SB.sid.str[1:].astype(int); smx=SB.set_index("plot_id").sdimax/2.471054
LAB={"g3dsilc_i0":"14.4 reference","sens_sdi085":"14.4 SDImax x0.85","sens_sdi115":"14.4 SDImax x1.15","sens_csi090":"14.4 CSI x0.9","sens_csi110":"14.4 CSI x1.1"}
fr=[]
for k,l in LAB.items():
    x=pd.read_csv(R/f"results/{k}.csv"); x=x[x.year_offset.isin(range(0,101,5))]; fr.append(x[["plot_id","year_offset","ba_ft2ac","tpa","qmd_in","mcuft_ac"]].assign(arm=l))
D=pd.concat(fr); c=D.groupby(["arm","plot_id"]).year_offset.nunique().unstack(0); full=c.index[(c==21).all(axis=1)]; D=D[D.plot_id.isin(full)].copy()
D["stratum"]=PL.loc[D.plot_id,"Matrix"].to_numpy(); D["rd"]=np.where(D.tpa>0,D.tpa*(D.qmd_in/10)**1.605,0)/smx.loc[D.plot_id].to_numpy()
y=D[D.year_offset==100]
ref=y[y.arm=="14.4 reference"].set_index("plot_id")
out=[]
for a,g in y.groupby("arm"):
    g=g.set_index("plot_id"); r=ref.loc[g.index]
    out.append(dict(arm=a,n=len(g),ba100=g.ba_ft2ac.mean(),d_ba100=(g.ba_ft2ac-r.ba_ft2ac).mean(),mcuft100=g.mcuft_ac.mean(),d_mcuft100=(g.mcuft_ac-r.mcuft_ac).mean(),rd_gt1=100*(g.rd>1).mean(),tpa100=g.tpa.mean()))
pd.DataFrame(out).round(2).to_csv(O/"sens144_year100_summary.csv",index=False)
s=y.groupby(["arm","stratum"]).agg(n=("ba_ft2ac","size"),ba100=("ba_ft2ac","mean"),mcuft100=("mcuft_ac","mean")).reset_index()
rr=s[s.arm=="14.4 reference"].set_index("stratum")
s["d_ba100"]=s.ba100-rr.ba100.reindex(s.stratum).to_numpy(); s["d_mcuft100"]=s.mcuft100-rr.mcuft100.reindex(s.stratum).to_numpy()
s.round(2).to_csv(O/"sens144_year100_by_strata.csv",index=False)
tr=D.groupby(["arm","stratum","year_offset"]).agg(ba=("ba_ft2ac","mean"),mcuft=("mcuft_ac","mean")).reset_index(); tr.round(2).to_csv(O/"sens144_strata_curves.csv",index=False)
print(pd.DataFrame(out).round(1).to_string())
