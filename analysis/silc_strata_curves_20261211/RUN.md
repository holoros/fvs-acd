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
