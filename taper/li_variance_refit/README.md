# Li taper variance components refit (10 December 2026)

Scripts that refit the Kozak type taper models of Li et al. (2012, conifers) and Weiskittel and Li (2012, hardwoods) from the raw CFRU taper data to recover the residual and random effect variances, which were not saved with the final fits.

Model: KozakExp02 (KozakExp02a with a plantation indicator for BS, WS, RS, NS and JP), nlme, random = a0 + b3 | Loc/TreeID, varPower weights. CAR1 is on only where the original scripts had it on.

Run: `Rscript fit_<SP>.R <SP>` (conifers, input SoftwoodTaper2.csv) or `Rscript hw_<SP>.R <SP>` (hardwoods, input HWdata.csv from CombinedHWData.xlsx sheet data), then `Rscript post.R` and `Rscript post_hw.R`. Input data are not in this repository.

Outputs: `li_taper_variance_components_DRAFT.csv` (25 species). Hardwood refits match the published fixed effects (median difference about 1 percent or less); conifer refits differ by about 4 to 18 percent, so conifer variances are approximate. Eastern white pine (fit_WP_treeonly.R) has random effects at TreeID only because the Loc/TreeID structure would not fit. Tamarack (fit_TA_dob_diag.R) is fitted on outside bark diameter with diagonal random effects, because inside bark diameters are absent from the data available. White ash uses diagonal random effects; northern white-cedar used the published coefficients as starting values and reported false convergence. The *s and *d script variants are those retry fits.

## Comparison with the later fitted parameter file (11 December 2026)

`SW.Kozak.Parms2.csv`, a later set of fitted conifer parameters from the taper analysis folder, matches these refits for balsam fir, black spruce, eastern hemlock, jack pine, Norway spruce and red pine (median absolute difference 0.3 percent or less), and for eastern white pine (0.9 percent). White spruce, northern white-cedar and tamarack are within 2.6 to 3.7 percent, and red spruce differs by 6.6 percent. The published 2012 coefficients differ from that file by 4 to 17 percent, so the published table appears to come from an earlier fit; which data version or script produced it is not established. `SoftwoodTaper2.csv` and `SoftwoodTaper3.csv` are numerically identical in DHT, dob and dib apart from one row, so the data version is not the cause. `compare_refit_to_parms2.py` writes `li_conifer_refit_vs_parms2.csv` (parameter level). A later experimental script in the same folder multiplies the Kozak expression by (DHT - 1.3) / (HT - 1.3), a different model form that these refits do not use.

Stress tests. Refitting red spruce and white spruce with a CAR1 start of 0.2 (`fit_RS_c02.R`, `fit_WS_c02.R`) returned the same fixed effects and a CAR1 phi of 0, so those solutions do not depend on the start. Refitting balsam fir with another jitter seed (`fit_BF_seed3.R`) kept the random effect variances and moved the residual variance from 1.51 to 1.37 and phi from 0.21 to 0.10 (fixed effects median difference 1.4 percent); a second seed failed with NaN. Residual variance and CAR1 phi are therefore sensitive to the jitter draw at roughly the 10 percent level. Loc level correlations at or near plus or minus 1 (for example black spruce, red spruce, jack pine and several hardwoods) sit on the boundary, with only 7 to 17 Loc groups, and should not be interpreted.


## Fixed effect variance-covariance matrices

`li_taper_fixef_vcov_DRAFT.csv` holds the estimated variance-covariance matrix of the fixed effects for each of the 25 refits (long format: species, parameter pair, covariance, estimate), written by `extract_fixef_vcov.R` from the saved nlme fits. Every matrix is symmetric with a positive diagonal. The variance components table gains two columns, `cov_a0_b3_Loc` and `cov_a0_b3_Tree`, computed from the reported correlations and variances. Values inherit the caveats above: conifer fixed effects differ from the published 2012 set, and tamarack is fitted on outside bark diameter.
