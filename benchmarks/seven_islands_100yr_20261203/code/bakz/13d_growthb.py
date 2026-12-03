"""Growth-curve realism and 0-100 scaling (Aaron, 20 Nov 2026).
Observed: remeasured US Forest Service FIA Maine plots (t2 INVYR >= 2014, prior visit present, every condition forested
at both visits, no treatment recorded at t2). Plot net annual change in basal area (m2 ha-1 yr-1) and gross merchantable
volume (m3 ha-1 yr-1) over REMPER, binned by t1 basal area (10 m2 ha-1 classes, top class 50+). Band = 25th to 75th (interquartile; the 5th to 95th band passed nearly every step and did not discriminate)
percentile per bin (two-sided: too fast early or too flat/declining late both fail). No coordinates are read.
Projected: each 5-year step of the 75 Bakuzis runs per arm, binned by BA at the start of the step. Four checks: BA and
volume growth in years 0-25 (short term) and in years 50-100 (long term), each = percent of steps inside the band.
Scaling: every check is a 0-100 pass rate; subscores and the overall score are the mean of their checks (0-100).
Writes bakz_out/growth_band.csv, growth_by_arm.csv, model_scores_scaled.csv."""
import pandas as pd, numpy as np, glob
from pathlib import Path
H = Path.home(); FIA = H / "jobs/rd_subplot_20261101/fia"; O = H / "jobs/silc_agmbench_100yr_20261117/dec02/bakz"
P = pd.read_csv(FIA / "ME_PLOT.csv", usecols=["CN", "PREV_PLT_CN", "REMPER", "INVYR"])
P2 = P[(P.INVYR >= 2014) & (P.INVYR < 9999) & P.PREV_PLT_CN.notna() & (P.REMPER >= 3)].copy()
P2["PREV_PLT_CN"] = P2.PREV_PLT_CN.astype("int64")
C = pd.read_csv(FIA / "ME_COND.csv", usecols=["PLT_CN", "COND_STATUS_CD", "TRTCD1", "TRTCD2", "TRTCD3"])
C["bad"] = (C.COND_STATUS_CD != 1) | (C[["TRTCD1", "TRTCD2", "TRTCD3"]].fillna(0) > 0).any(axis=1)
bad_plt = set(C.loc[C.bad, "PLT_CN"]); allc = set(C.PLT_CN)
P2 = P2[P2.CN.isin(allc) & P2.PREV_PLT_CN.isin(allc) & ~P2.CN.isin(bad_plt) & ~P2.PREV_PLT_CN.isin(bad_plt)]
T = pd.read_csv(FIA / "ME_TREE.csv", usecols=["PLT_CN", "STATUSCD", "DIA", "TPA_UNADJ", "VOLCFGRS"])
T = T[T.PLT_CN.isin(set(P2.CN) | set(P2.PREV_PLT_CN)) & (T.STATUSCD == 1) & (T.DIA >= 1) & T.TPA_UNADJ.notna()]
badv = set(T.loc[(T.DIA >= 5) & T.VOLCFGRS.isna(), "PLT_CN"]); T = T[~T.PLT_CN.isin(badv)]
T["ba"] = T.TPA_UNADJ * 0.005454154 * T.DIA ** 2; T["v"] = np.where(T.DIA >= 5, T.TPA_UNADJ * T.VOLCFGRS, 0)
G = T.groupby("PLT_CN")[["ba", "v"]].sum(); G["BA"] = G.ba * 0.2295684; G["VOL"] = G.v * 0.06997
P2 = P2[P2.CN.isin(G.index) & P2.PREV_PLT_CN.isin(G.index)]
X = pd.DataFrame({"BA1": G.BA.reindex(P2.PREV_PLT_CN).values, "dBA": (G.BA.reindex(P2.CN).values - G.BA.reindex(P2.PREV_PLT_CN).values) / P2.REMPER.values,
                  "dVOL": (G.VOL.reindex(P2.CN).values - G.VOL.reindex(P2.PREV_PLT_CN).values) / P2.REMPER.values})
EDGES = [0, 10, 20, 30, 40, 50, np.inf]; LAB = ["0-10", "10-20", "20-30", "30-40", "40-50", "50+"]
X["bin"] = pd.cut(X.BA1, EDGES, labels=LAB, right=False)
B = X.groupby("bin", observed=False).agg(plots=("dBA", "size"), dBA_p25=("dBA", lambda s: s.quantile(.25)), dBA_med=("dBA", "median"),
        dBA_p75=("dBA", lambda s: s.quantile(.75)), dVOL_p25=("dVOL", lambda s: s.quantile(.25)), dVOL_med=("dVOL", "median"),
        dVOL_p75=("dVOL", lambda s: s.quantile(.75)))
B.round(3).to_csv(O / "growth_band.csv"); print(B.round(2)); print("remeasured plots:", len(X))
rows = []
for f in sorted(glob.glob(str(O / "traj_*.csv"))):
    arm = Path(f).stem[5:]; D = pd.read_csv(f).sort_values(["label", "site", "year"])
    D["dBA"] = D.groupby(["label", "site"]).BAPH.shift(-1).sub(D.BAPH) / 5; D["dVOL"] = D.groupby(["label", "site"]).VOL.shift(-1).sub(D.VOL) / 5
    D = D[D.dBA.notna()].copy(); D["bin"] = pd.cut(D.BAPH, EDGES, labels=LAB, right=False)
    D = D.join(B, on="bin")
    D["inBA"] = (D.dBA >= D.dBA_p25) & (D.dBA <= D.dBA_p75); D["inVOL"] = (D.dVOL >= D.dVOL_p25) & (D.dVOL <= D.dVOL_p75)
    s, l = D[D.year < 25], D[D.year >= 50]
    rows.append({"arm_key": arm, "ba_growth_short": 100 * s.inBA.mean(), "ba_growth_long": 100 * l.inBA.mean(),
                 "vol_growth_short": 100 * s.inVOL.mean(), "vol_growth_long": 100 * l.inVOL.mean(),
                 "dBA_short_mean": s.dBA.mean(), "dBA_long_mean": l.dBA.mean(), "dVOL_short_mean": s.dVOL.mean(), "dVOL_long_mean": l.dVOL.mean(),
                 "pct_above_short_BA": 100 * (s.dBA > s.dBA_p75).mean(), "pct_above_long_BA": 100 * (l.dBA > l.dBA_p75).mean(),
                 "pct_below_long_BA": 100 * (l.dBA < l.dBA_p25).mean()})
R = pd.DataFrame(rows); R.round(2).to_csv(O / "growth_by_arm.csv", index=False)
S = pd.read_csv(O / "bakuzis_realism_score.csv").merge(R, on="arm_key")
bk = ["height_monotone", "height_site_order", "volume_site_order", "sukachev", "reineke_in_band", "eichhorn", "rd_at_or_below_1", "no_late_volume_decline"]
rl = ["BAPH_le_p95_pct", "QMD_le_p95_pct", "VOL_le_p95_pct"]; gr = ["ba_growth_short", "ba_growth_long", "vol_growth_short", "vol_growth_long"]
S["bakuzis_100"] = S[bk].mean(axis=1); S["realism_100"] = S[rl].mean(axis=1); S["growth_100"] = S[gr].mean(axis=1)
S["overall_100"] = S[bk + rl + gr].mean(axis=1); S["rank"] = S.overall_100.rank(ascending=False, method="min")
S = S.sort_values("overall_100", ascending=False); S.round(1).to_csv(O / "model_scores_scaled.csv", index=False)
pd.set_option("display.width", 250)
print(S[["arm", "bakuzis_100", "realism_100", "growth_100", "overall_100", "rank"]].round(1).to_string(index=False))
print(R.round(2).to_string(index=False))
