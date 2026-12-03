"""Biological realism checks (Aaron, 20 Nov 2026): overprediction is penalized, so each check is one-sided.
Envelope = 95th percentile (primary) and 99th percentile (sensitivity) of current US Forest Service FIA Maine plots:
latest measurement per plot, every condition forested and untreated, live trees DIA >= 1 in. Plot values: basal area,
QMD, gross merchantable volume (VOLCFGRS, trees >= 5 in), aboveground live carbon (CARBON_AG). No coordinates are read.
Score per check = percent of the 75 Bakuzis runs per arm whose year-100 value is at or below the envelope.
Carbon is not in the Bakuzis trajectories; it is scored only where traj files carry it (none at present) and reported NA.
Adds BA, QMD and volume checks to the 8-check Bakuzis sum (max 1,100). Writes bakz_out/realism_*.csv."""
import pandas as pd, numpy as np, glob, json
from pathlib import Path
H = Path.home(); FIA = H / "jobs/rd_subplot_20261101/fia"; O = H / "jobs/silc_agmbench_100yr_20261117/dec02/bakz"
P = pd.read_csv(FIA / "ME_PLOT.csv", usecols=["CN", "COUNTYCD", "PLOT", "PLOT_STATUS_CD", "MEASYEAR", "INVYR"])
P = P[(P.INVYR >= 2014) & (P.INVYR < 9999)].sort_values("MEASYEAR").groupby(["COUNTYCD", "PLOT"]).tail(1)
C = pd.read_csv(FIA / "ME_COND.csv", usecols=["PLT_CN", "COND_STATUS_CD", "TRTCD1", "TRTCD2", "TRTCD3", "STDAGE"])
AGE = 80   # old unmanaged: every forested condition at least this stand age
C["bad"] = (C.COND_STATUS_CD != 1) | (C[["TRTCD1", "TRTCD2", "TRTCD3"]].fillna(0) > 0).any(axis=1) | ~(C.STDAGE >= AGE)
ok = set(C.groupby("PLT_CN").bad.sum().loc[lambda s: s == 0].index) & set(P.CN)
T = pd.read_csv(FIA / "ME_TREE.csv", usecols=["PLT_CN", "STATUSCD", "DIA", "TPA_UNADJ", "VOLCFGRS", "CARBON_AG"])
T = T[T.PLT_CN.isin(ok) & (T.STATUSCD == 1) & (T.DIA >= 1) & T.TPA_UNADJ.notna()]
T["ba"] = T.TPA_UNADJ * 0.005454154 * T.DIA ** 2; T["n"] = T.TPA_UNADJ
T["v"] = np.where(T.DIA >= 5, T.TPA_UNADJ * T.VOLCFGRS.fillna(0), 0); T["c"] = T.TPA_UNADJ * T.CARBON_AG.fillna(0)
badv = set(T.loc[(T.DIA >= 5) & T.VOLCFGRS.isna(), "PLT_CN"]); T = T[~T.PLT_CN.isin(badv)]
G = T.groupby("PLT_CN")[["ba", "n", "v", "c"]].sum()
G = G[G.n > 0]
F = pd.DataFrame({"BAPH": G.ba * 0.2295684, "QMD": np.sqrt(G.ba / G.n / 0.005454154) * 2.54,
                  "VOL": G.v * 0.06997, "CARB_Mg": G.c * 1.12085 / 1000})   # ft2/ac->m2/ha; ft3/ac->m3/ha; lb/ac->Mg/ha
env = pd.DataFrame({"p95": F.quantile(.95), "p99": F.quantile(.99), "median": F.median()}); env["fia_plots"] = len(F); env["min_stdage"] = AGE
env.round(2).to_csv(O / "realism_envelope.csv"); print(env.round(1))
rows = []
for f in sorted(glob.glob(str(O / "traj_*.csv"))):
    arm = Path(f).stem[5:]; D = pd.read_csv(f); y = D[D.year == 100]
    r = {"arm_key": arm, "runs": len(y)}
    for v in ["BAPH", "QMD", "VOL"]:
        for q in ["p95", "p99"]: r[f"{v}_le_{q}_pct"] = 100 * float((y[v] <= env.loc[v, q]).mean())
        r[f"{v}_y100_mean"] = float(y[v].mean()); r[f"{v}_y100_max"] = float(y[v].max())
    rows.append(r)
R = pd.DataFrame(rows); R.round(2).to_csv(O / "realism_by_arm.csv", index=False)
S = pd.read_csv(O / "bakuzis_score.csv")
key = {"OSM 2.26.1": "osm", "FVS-NE": "fvs_ne", "ACD 12.5.2 production": "prod", "ACD 14.2 brms SDImax": "x142",
       "ACD 14.3 hazard L0": "l0", "ACD 14.3 hazard L0 + cap": "l0m2", "ACD 14.3 hazard ln5": "l5", "ACD 14.3 hazard ln5 + cap": "l5m2", "ACD 14.3 shipped (dyne) + cap": "x143e"}
S["arm_key"] = S.arm.map(key); assert S.arm_key.notna().all(), S.arm[S.arm_key.isna()].tolist()
S = S.merge(R[["arm_key"] + [f"{v}_le_p95_pct" for v in ["BAPH", "QMD", "VOL"]] + [f"{v}_le_p99_pct" for v in ["BAPH", "QMD", "VOL"]]], on="arm_key")
S["realism_sum_p95"] = S[[f"{v}_le_p95_pct" for v in ["BAPH", "QMD", "VOL"]]].sum(axis=1)
S["realism_sum_p99"] = S[[f"{v}_le_p99_pct" for v in ["BAPH", "QMD", "VOL"]]].sum(axis=1)
S["total_1100_p95"] = S.score_sum_of_8 + S.realism_sum_p95; S["total_1100_p99"] = S.score_sum_of_8 + S.realism_sum_p99
S["rank_p95"] = S.total_1100_p95.rank(ascending=False, method="min")
S = S.sort_values("total_1100_p95", ascending=False); S.round(1).to_csv(O / "bakuzis_realism_score.csv", index=False)
pd.set_option("display.width", 250)
print(S[["arm", "score_sum_of_8", "BAPH_le_p95_pct", "QMD_le_p95_pct", "VOL_le_p95_pct", "realism_sum_p95", "total_1100_p95", "total_1100_p99", "rank_p95"]].round(1).to_string(index=False))
print(R[["arm_key", "BAPH_y100_mean", "BAPH_y100_max", "QMD_y100_mean", "VOL_y100_mean", "VOL_y100_max"]].round(1).to_string(index=False))
