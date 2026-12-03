# Seven Islands 100-year growth model benchmark (aggregate results and code)

Center for Research on Sustainable Forests, University of Maine. Prepared 3 December 2026.

This record holds the aggregate results, figures, report and scripts for a 100-year, no-harvest projection of 525 Seven Islands SILC inventory plots (117 stands, 13 strata) with six growth models and 14 configurations: FVS-ACD 14.3 as shipped on 1 December 2026 with a brms SDImax cap, earlier FVS-ACD builds, OSM 2.26.1, FVS-NE, and AGM 8.42 (run by plot by Bruce Carroll, FORSight Resources). It was released with the agreement of Seven Islands and FORSight Resources.

## Headline results (year 100, means across plots; 95% stand cluster bootstrap intervals)

Basal area (ft2 ac-1): FVS-ACD 14.3 + SDImax cap 155.8 (152.5 to 159.1), OSM 2.26.1 153.7 (149.8 to 157.9), AGM 8.42 202.7 (194.7 to 210.9), FVS-NE 211.9 (200.9 to 222.8). Paired differences from OSM: 14.3 +2.08 (-2.15 to 6.16), AGM +49.0 (41.5 to 56.0), FVS-NE +58.2 (47.4 to 68.7).

Merchantable volume (cords ac-1) and stumpage value ($ ac-1, 2024 Aroostook prices): 14.3 + cap 47.5 and $1,559; OSM 37.5 and $1,336; AGM 51.6 and $1,829; FVS-NE 66.0 and $2,322.

## Contents

00_silc-100yr_graphical_abstract.png: lead figure. 2026-12-02_silc-100yr-report_DRAFT.pdf: the report. figures/: six figures. data/: aggregate tables (strata, trajectories, year 100 summaries, paired differences, products, Bakuzis and realism scores) and check files; data/products/aroostook_stumpage_2024.csv is a compiled reference price table. code/: the scripts that produce the tables and figures.

## Not deposited

Per-plot, per-stand and per-tree files (inventory plots, AGM by-plot output, tree lists, stand-level trajectories) are withheld. The scripts name their input paths so the workflow is auditable; those inputs are not public. FIA public database tables used for the realism envelope (Maine ME_PLOT, ME_COND, ME_TREE) are not redistributed and contain no true plot coordinates.

## Method summary

Each plot ran 100 years in 5-year steps without harvest under constant climate. Differences from OSM are paired by plot. Intervals are 2,000 stand cluster bootstrap draws (seed 20261117). Merchandizing uses Kozak taper and a 79 ft3 cord; sawlog volume is International 1/4 inch MBF; value uses Aroostook 2024 stumpage; carbon uses NSVB. Results are projections from growth models and are not validated against remeasurement beyond the checks in the report.

## Citation

Weiskittel, A.R. (2026). Seven Islands 100-year growth model benchmark. Zenodo. Cite the concept DOI shown on the record.
