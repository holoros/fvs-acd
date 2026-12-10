# Li taper variance components refit (10 December 2026)

Scripts that refit the Kozak type taper models of Li et al. (2012, conifers) and Weiskittel and Li (2012, hardwoods) from the raw CFRU taper data to recover the residual and random effect variances, which were not saved with the final fits.

Model: KozakExp02 (KozakExp02a with a plantation indicator for BS, WS, RS, NS and JP), nlme, random = a0 + b3 | Loc/TreeID, varPower weights. CAR1 is on only where the original scripts had it on.

Run: `Rscript fit_<SP>.R <SP>` (conifers, input SoftwoodTaper2.csv) or `Rscript hw_<SP>.R <SP>` (hardwoods, input HWdata.csv from CombinedHWData.xlsx sheet data), then `Rscript post.R` and `Rscript post_hw.R`. Input data are not in this repository.

Outputs: `li_taper_variance_components_DRAFT.csv` (25 species). Hardwood refits match the published fixed effects (median difference about 1 percent or less); conifer refits differ by about 4 to 18 percent, so conifer variances are approximate. Eastern white pine (fit_WP_treeonly.R) has random effects at TreeID only because the Loc/TreeID structure would not fit. Tamarack (fit_TA_dob_diag.R) is fitted on outside bark diameter with diagonal random effects, because inside bark diameters are absent from the data available. White ash uses diagonal random effects; northern white-cedar used the published coefficients as starting values and reported false convergence. The *s and *d script variants are those retry fits.
