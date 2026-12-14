# SILC strata curves and FVS-NE sensitivity, 11 December 2026
Host ifm-kershaw (firebreather), R 4.5.1, Python 3 with pandas; seeds 20261211 (bootstrap). Jobs run through ~/bin/fbq (-t 8).
Inputs: plots.csv, key_start.csv, silc_sdib.csv, per-plot arm outputs under ~/restricted/silc_agmbench_gapfill_20261117 and ~/restricted/seven_islands_100yr_20261117; CFI pair tree lists (73) from the SevenIslands data folder.
Scripts: 01_strata_curves.py, 02_cords_strata.py, 03_figs.R, fvsne_lib.py, 05_cfi_grid.py, 05b_cfi_bamax.py, 06_ne525.py, 07_ne_assess.py, 08_ne_figs.R, sens144.sh, run144_sens.sh, 09_sens144_assess.py, 10_sens144_fig.R, finish144.sh.
Only stratum-level aggregates are in out/. Plot-level FVS-NE variant runs stay in restricted/.../results/ne_cal.
MAI is net gain since inventory (V_t - V_0)/t because the plot files carry no stand age; PAI is the 5-year increment of the mean.
FVS-NE default replicates the original run within 0.4% of year-100 basal area (211.0 vs 211.9 ft2 ac-1).
CFI pairs run with site index 42 ft (as in earlier CFI benchmarks), annual cycles; FVS keywords BAIMULT, MORTMULT, SDIMAX (brms per acre = sdimax / 2.471054).
FVS-NE finding: SDIMAX mortality onset fields 3 and 4 have no effect in the NE variant; BAMAX (hard cap, plot BAMAX = c x brms SDImax per acre) is the working lever. BAMAX arms 0.30 to 0.45 are calibrated to 14.4 and OSM strata trajectories, which is calibration to model output, not to data. Flat BAMAX on the 73 CFI pairs changes BA bias by under 0.2 points (default -6.09%).
14.4 sensitivity (SDImax x0.85, x1.15; CSI x0.9, x1.1) on 525 plots via run144_sens.sh and the bridge harness; smoke test reproduced the G3 reference (170.2 and 169.0 ft2 ac-1 at year 100). All four arms completed 525 plots with no errors. Year-100 mean BA change vs 14.4 reference (155.8 ft2 ac-1): SDImax x0.85 -5.3, x1.15 +5.0; CSI x0.9 -2.1, x1.1 +1.8. Plots above RD 1.0: 1.3% and 17.3% (SDImax x0.85, x1.15), 13.0% (both CSI arms) vs 12.8%.
ESI rasters were not extracted; SI in the FVS-NE arms scales the CSI-derived site index. ESI versus CSI comparison is with Ryan Smith's FIA function (next week).
GitHub: scripts and RUN.md only, repo holoros/fvs-acd. Zenodo: not applicable, exploratory sensitivity runs.

## Red team and stress test, 12 December 2026
Independent recomputation (pandas, different code path from the assessment scripts) reproduced year-100 mean BA for the 14.4 reference (155.81), the four sensitivity arms (150.49, 160.85, 153.74, 157.57), ne_bam040 (146.24), ne_bam045 (162.09) and default FVS-NE (211.05). Row-shuffle test: stratum means unchanged (max difference 0). All four sensitivity arms have 525 plots, 21 rows per plot, no NaN and no negative BA.
Corrections to earlier statements: default FVS-NE mean peak BA is 301 (S2A-N), 260 (S3B-N) and 254 (S3D-P) ft2 ac-1, not 288 to 302 for all three; the 14.4 mean change in BA over the first 5 years is -36.2 (S2A-N), -17.2 (S3B-N) and -4.6 (S3D-P), not 35 to 40 in all three.
BAMAX is a hand-set cap (F16 harness) tuned toward 14.4 and OSM output, so RMSE against 14.4 is in-sample. Best factor by stratum: 0.45 in most hardwood strata, 0.35 to 0.40 in spruce strata (vs 14.4); pooled RMSE vs 14.4 is 40.7, 26.7, 17.5, 19.5 for c = 0.30, 0.35, 0.40, 0.45, and vs OSM 49.1, 35.4, 25.2, 22.3. Leave-one-stratum-out RMSE: 17.5 (vs 14.4) and 26.8 (vs OSM). A type-specific factor (hardwood 0.45, softwood 0.40) would lower RMSE vs 14.4 to about 10 in-sample but is not validated. BAMAX allows up to 1.5% overshoot within a cycle, and 155 of 525 plots (c = 0.40) start above the cap, so a first-cycle drop is built in.
ESI extraction stress test: nearest cell, bilinear, 3x3 and 5x5 focal means and NA-filled values give stratum means within 0.1 m except C4B-N (0.5 m, n = 8) and SH3B-N-H (0.3 m). 7 plots on NA cells; 6 recovered by a 3x3 fill, 1 (H3C-N) remains NA.

## 2026-12-12 round 3: BAMAX hardwood/softwood split and deck figures

06_ne525.py gains the arm ne_bamsplit (BAMAX 0.45 x stratum SDImax per acre for strata codes starting with H, 0.40 for all others); 07_ne_assess.py labels it. Year-100 mean basal area 155.65 ft2 ac-1; strata trajectory RMSE 15.6 vs FVS-ACD 14.4 and 24.7 vs OSM (single caps: 0.40 gives 17.5 and 25.2, 0.45 gives 19.5 and 22.3). The split is tuned toward 14.4 and OSM model output (F16 harness), so fits are in-sample; the 73 CFI pairs cannot separate the arms. C4B-N (8 plots) remains the worst stratum for every cap.
15_deck_data.py builds stratum curves with 95% stand-cluster bootstrap intervals (400 resamples, seed 20261212) for OSM, AGM, FVS-NE default, FVS-NE split, 12.5.2 and 14.4. 16_heat_data.py builds the BAMAX by stratum RMSE table. 17_deck_figs.R renders deck figures D1 to D8 (house register, m2 ha-1 and m3 ha-1).
Outputs stay on firebreather or in the local deliverables folder; no data are in this repository. Zenodo: not applicable, exploratory. ESI units confirmed as metres (Aaron, 12 Dec 2026).

## Round 4 (12 Dec 2026): OSM and AGM in deck figures, gate fixes

- `17_deck_figs.R` (server name `22_deck_figs.R`, md5 b4d978cb9ce2bab3fe78216714c11ca6) now draws OSM 2.26.1 and AGM 8.42 in D1 (basal area), D4 (year-100 spread) and D5 (reference bars, RMSE vs 14.4 of 3.7 and 12.9 m² ha⁻¹), and adds D9 (basal area periodic annual increment, five arms). OSM and AGM report no volume, so D2 and D3 stay FVS only.
- Year-100 plot-mean basal area (ft² ac⁻¹, 525 plots): OSM 153.71, AGM 202.66, FVS-NE default 211.05, FVS-NE split 155.65, FVS-ACD 12.5.2 152.48, FVS-ACD 14.4 155.81. Stratum-trajectory RMSE (ft² ac⁻¹, 13 strata × 21 steps): OSM vs 14.4 15.95, AGM vs 14.4 56.4, AGM vs OSM 46.5. Recomputed from `out/deck_curves.csv`.
- Exports at 300 dpi; D2, D5 and D7 are exported at the 9.43 × 5.3 in split-slide size so type holds the 9 pt floor when placed.
- Wall time about 50 s per render through fbq, 1 thread.
- Zenodo: not applicable, exploratory deck figures.

## Round 5 (13 and 14 Dec 2026): forest-type figures for the deck rebuild and last-remeasurement table

- `18_group_data.py` (server `23_group_data.py`) repeats the stand-cluster bootstrap (400 resamples, seed 20261212) after grouping the 13 strata into forest types: Hardwood (H) 344 plots, Spruce (S) 136, Spruce-hardwood (SH) 30, Cedar and OS (C, OS) 15, plus All (525 plots, 117 stands). Output `out/deck_curves_group.csv`.
- `19_deck_figs_v2.R` (server `24_deck_figs_v2.R`) renders the 4-panel main-slide figures, cover and closer curves, setup, tradeoff, hand-off, calibration, SDImax and ESI, and sensitivity figures at placed size with 16 to 18 pt type. Year-100 plot-mean basal area for all 525 plots: OSM 35.29, AGM 46.52, FVS-NE default 48.45, FVS-NE calibrated 35.73, FVS-ACD 14.4 35.77 m² ha⁻¹. Calibration lever and tradeoff RMSE values reuse `07_ne_assess.py` results, in-sample.
- `17_deck_figs.R` axis label for maximum SDI changed from trees ha⁻¹ to stems ha⁻¹.
- `20_last_remeas.py` writes stratum means and SDs of the 14.4 year 0 state (basal area, stems, QMD, top height, volume) and the range of measurement years, aggregates only, for a request from Bruce Carroll (14 Dec 2026). The all-plots basal area mean is 29.10 m² ha⁻¹. Output md5 of the csv 2d69aee2d14cdd7759d13fc9c1e90119.
- Host ifm-kershaw, R 4.5.1, Python 3, through fbq with 1 thread, about 50 s per figure render. Plot-level data stay in ~/restricted. Zenodo: not applicable, exploratory.
