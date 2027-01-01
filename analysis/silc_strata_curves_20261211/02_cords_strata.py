import numpy as np, pandas as pd
from pathlib import Path
H=Path.home(); R=H/"restricted/silc_agmbench_gapfill_20261117"
PL=pd.read_csv(R/"plots.csv").set_index("PLOT_ID")
P=pd.read_csv(R/"products_dec02/products_by_plot.csv"); print(P.arm_label.unique())
P["stratum"]=PL.loc[P.plot_id,"Matrix"].to_numpy()
P=P.sort_values(["arm_label","plot_id","year_offset"]); P["mai_cd"]=(P.tot_cd-P.groupby(["arm_label","plot_id"]).tot_cd.transform("first"))/P.year_offset.replace(0,np.nan)
g=P.groupby(["arm_label","stratum","year_offset"]).agg(n_plots=("plot_id","nunique"),tot_cd=("tot_cd","mean"),saw_cd=("saw_cd","mean"),mai_cd=("mai_cd","mean"),mai_cd_sd=("mai_cd","std")).reset_index()
g.round(3).to_csv("out/cords_by_strata.csv",index=False)
print(g[(g.stratum=="H3C-N")].pivot(index="arm_label",columns="year_offset",values="mai_cd").round(2).to_string())
