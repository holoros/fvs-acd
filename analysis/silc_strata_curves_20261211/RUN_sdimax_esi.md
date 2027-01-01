# SDImax and ESI by stratum, SILC, 12 December 2026
Host ifm-kershaw, R 4.5.1 (terra, data.table). Script 01_sdimax_esi_by_strata.R. Plots: the 525 analysis plots in 117 stands (11 plots in plots.csv are outside the analysis set and excluded).
SDImax used in runs: silc_sdib.csv (brms, level L3 x type), trees per ha; per acre = per ha / 2.471054. Seven Islands table SDImax: plots.csv SDImaxMetric.
ESI: point extraction at plot coordinates from 2026-11-03_acadian-esi-v9na-30m_int16x10_DRAFT.tif (EPSG 4326, int16 x10, divided by 10). ASSUMPTION: metres, the same scale as CSI. The DRAFT full-data map is used, not the cross-fitted release map; plot-level values stay in restricted/.../results/ne_cal/silc_plot_sdimax_esi.csv (no coordinates). Only stratum aggregates are in out/.
Seven plots in C4B-N, plus a few in H3C-N and S3B-N, fall on NA cells (n ESI column).
GitHub: scripts to be added to PR 40 branch if Aaron wants. Zenodo: not applicable.
