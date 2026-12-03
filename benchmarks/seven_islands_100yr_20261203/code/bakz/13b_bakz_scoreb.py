"""Overall Bakuzis score (Aaron, 20 Nov 2026: the sum of the check pass rates).
Reads bakz_out/relations_by_arm.csv, writes bakz_out/bakuzis_score.csv. Eight checks, each a percent of stands or
trajectories that pass (0 to 100); the score is their sum (0 to 800). Two checks are stated as failures in the source
table, so they enter as 100 minus the failure rate. Usage: 13b_bakz_score.py"""
import pandas as pd
from pathlib import Path
O = Path.home() / "jobs/silc_agmbench_100yr_20261117/dec02/bakz"
R = pd.read_csv(O / "relations_by_arm.csv")
checks = {
    "height_monotone": R.ht_monotone_pct,
    "height_site_order": R.ht_site_order_all_pct,
    "volume_site_order": R.vol_site_order_all_pct,
    "sukachev": R.sukachev_50_pct,
    "reineke_in_band": R.reineke_in_band_pct,
    "eichhorn": R.eichhorn_pass_pct,
    "rd_at_or_below_1": 100 - R.stands_rd_brms_gt1_pct,
    "no_late_volume_decline": 100 - R.vol_late_decline_pct,
}
S = pd.DataFrame({"arm": R.arm, **checks})
S["score_sum_of_8"] = S[list(checks)].sum(axis=1, min_count=len(checks))   # NA if any check is missing
S["rank"] = S.score_sum_of_8.rank(ascending=False, method="min")
S.sort_values("score_sum_of_8", ascending=False).round(1).to_csv(O / "bakuzis_score.csv", index=False)
print(S.sort_values("score_sum_of_8", ascending=False).round(1).to_string(index=False))
