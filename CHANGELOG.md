# Changelog

> **Superseded** by 14.4 on the [CandidateModel branch](https://github.com/holoros/fvs-acd/tree/CandidateModel). On December 31, 2026 two errors were fixed in the model file here: fast height growth of trees below 5 m, and hardwood basal area passed as a proportion to the maximum SDI equation. Results below were run before the fixes.

## Production releases

| Version | Date | Changes | md5 of `AcadianGY.R` |
|:--|:--|:--|:--|
| 12.5.1 | October 24, 2026, revised November 21, 2026 | November 21 revision by Ben Rice ([Midgard commit f53216b3](https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/commit/f53216b3aeec6f699b2a7896e424e88536f776d6)): stand and run options passed to the growth, mortality and ingrowth functions as arguments; ingrowth tree ID assignment updated. In `production/`. | fc236237e6c6b7ec55caed6b749f654c |
| 12.5.1 | October 24, 2026, revised November 20, 2026 | November 20 revision by Ben Rice (Midgard commit a8036ef3): diameter growth passed to FVS inside bark using FVS-NE bark ratios; taper and dib fixes; ingrowth tree IDs no longer collide with FVS tree IDs; runner calls fvsGetTreeAttrs() at the correct step. | 285ae5fd2cca0314efbf6f996c70f0e0 |
| 12.5.1 | October 24, 2026, revised November 3, 2026 | 17 further FVS-NE species codes mapped to the other hardwood (OH) or other softwood (OS) attributes; duplicate pin cherry row removed (PC, kept as PR); thinning modifiers take basal area removed in percent, which is what the runner passes; summary values guarded against missing values; species calibration multipliers joined into the tree list. | acdcb964b2bf75da965b39ec212423f7 |
| 12.5.0 | June 6, 2026 | Rewrite of 12.3.5 with standardized names, one calculation function per model component, and no plyr dependency. The version in the official USDA build of FVS. | 3489f6b8cb68507c1530bce429683b55 |

Ben Rice's notes at the top of `production/AcadianGY.R` list the changes back to 12.3.0.

## 14.3 (development; all new components off by default), November 30, 2026

Base: Midgard `main` commit [f53216b](https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/commit/f53216b3aeec6f699b2a7896e424e88536f776d6) (12.5.1, November 21 revision), files in [`fvsOL/inst/extdata/`](https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/tree/main/fvsOL/inst/extdata). Two commits: equations and switches, then coefficient tables.

**What changed.** Three components in `AcadianGY.R`, each behind an `ops` switch that defaults to FALSE.
- `use.treemort.v143`: annual tree mortality hazard (complementary log-log), `tree_hazard_v143()`, in place of the stand mortality event and its DBH allocation. ln h = species intercept + ln D and D slopes by species group (spruce-fir, other softwood, intolerant hardwood, other hardwood) + a spruce-fir restricted cubic spline in D (knots 9.8, 13.6, 22.2 cm) + b BAL / ln(D + 1) + CEC Level 3 ecoregion offset + interval term (ln interval length, `treemort.v143.lref`, default ln 5). D is DBH in cm with a floor of 9.1; BAL is basal area in larger trees (m2/ha). `mort.mult` is not applied under the hazard. A years-since-cut term, exp(-ln 2 / 5 x years since `thin.year`), sits behind `use.treemort.v143.cut` (default FALSE).
- `use.dg.v143`: diameter increment `ddbh_v143()` from species, DBH, crown ratio, softwood and hardwood BAL, ln ESI by species group, relative density (production `rd.mod`) and relative density x ln ESI, plus jurisdiction intercepts (province or state: NB New Brunswick, PE Prince Edward Island, NS Nova Scotia, QC Quebec; ME Maine is the reference) and crown ratio slope shifts for NB and PE. ESI is the environmental site index (m), read from the keyword file site index. The existing modifiers and size constraints still apply.
- `use.dht.v143`: height increment `dht_v143()` from species, height, crown ratio, BAL and ln ESI by species group (slopes at or above 0).
- `calc_sdi_max()` takes an optional stand maximum SDI that replaces the Weiskittel and Kuehne (2019) value.
- runOps fields read by `customRun_fvsRunAcadian.R`: switches `uiAcadianTreeMort143`, `uiAcadianTreeMortLref`, `uiAcadianTreeMortCut`, `uiAcadianDG143`, `uiAcadianDHT143`; per-stand inputs `uiAcadianSDIMAX`, `uiAcadianECO` and `uiAcadianJURIS` (one value, or values named by stand id; a missing or unlisted jurisdiction takes ME).

**Why.** The 12.5.1 stand mortality event fires only above a set probability and allocates loss by DBH alone, so held-out stands lost too little basal area as they closed (basal area mortality expected over observed 0.76, 0.88, 0.62 and 0.26 on the four held-out sets below; 14.3 gives 0.84, 0.95, 1.13 and 0.95). Diameter and height increment were refitted on the expanded regional remeasurement database (GYDB2) with site (ESI) and density terms, using the crown ratio each tree carries at the start of each annual step, which is what the model sees in projection.

**Tried since 12.5.1.** Mortality was built up in steps (group size terms; interval length and ecoregion terms; species intercepts; size slopes by species group; then the spruce-fir spline and the years-since-cut term, kept). A stand SDImax ceiling, and a variant with separate balsam fir and spruce size curves plus a relative density term, were dropped: the first never reduced self-thinning failures and raised error, the second steepened the spruce-fir self-thinning slope. Diameter increment was fitted to one form four ways: on static crown ratio, on crown ratio rebuilt from predicted height, on the year-start crown ratio, and the last with jurisdiction terms (kept); the earlier fits left a basal area gap on the long-interval Acadian set traced to New Brunswick and Prince Edward Island plots. Height forms with a hump in ESI were rejected for site-order inversions; the monotone ln ESI form was kept and refitted on the year-start crown ratio. A height variant with jurisdiction intercepts (NB +0.529, PE +0.629, QC -0.172 on the log scale) brought every out-of-fold jurisdiction bias within 0.007 m/yr and made Seven Islands height trajectories monotone (100% against 88%), but it raised stand basal area RMSE against the adopted form on gy2 (paired 95% CI [+0.0019, +0.0057]) and gy2L ([+0.0106, +0.0173]), so the height form without jurisdiction terms is kept. A switch that rebuilds dubbed crown ratio from AcadianGY height was tested; f53216b made the same change in production, so it is not carried. The 14.2 diameter growth and survival multipliers are not carried: the diameter multiplier was off in the validated runs and the survival multiplier has no effect under the tree hazard.

**Validation.**
- Fits: nested 5-fold cross-validation by location, one-SE rule on paired differences, row-shuffle refits agree to 1e-11 or better. Out-of-fold mean error (predicted minus observed), limit 0.02 per year: diameter (cm) pooled +0.0001, ME +0.0016, QC +0.0012, NS +0.0002, NB -0.0065, PE -0.0223; height (m) pooled +0.0005, ME +0.0027, QC +0.0303, NB -0.0781, PE -0.1241. Mortality out-of-fold AUC 0.7179, expected over observed deaths 1.0005; an independent second fitting path matched 49 of 49 terms (largest difference 1.1e-9).
- Held-out projections through `customRun_fvsRunAcadian.R` inside FVS, ingrowth off, scored on the trees present at the first measurement. Sets not used in fitting ([definitions](https://github.com/holoros/fvs-acd/blob/main/evaluation/2026-11-regional/PREREG_GY2.md)): gy2 (1,669 scored Acadian plots, 5 to 15 year intervals), gy2L (599, 20 years or more), gy3 (766, New York, New Hampshire and Massachusetts), gy3L (578, the same programs, long intervals). Stand basal area change RMSE (m2/ha/yr), 14.3 against 12.5.1 with paired 95% bootstrap CI of the difference: gy2 0.8037 vs 0.8774 [-0.0936, -0.0521]; gy2L 0.4659 vs 0.4939 [-0.0530, -0.0031]; gy3 0.4305 vs 0.4881 [-0.1009, -0.0234]; gy3L 0.2574 vs 0.3376 [-0.1055, -0.0569]. QMD RMSE at the second measurement (cm): 1.7200, 3.0624, 1.7758, 4.0700 against 1.9399, 3.3391, 2.0181, 5.1315, lower on every set. Survivor height RMSE against the mortality-only configuration (12.5.1 with the 14.3 mortality hazard and per-stand SDImax, the reference for the growth refits): lower on gy2 [-0.8946, -0.7170] and gy2L [-2.0640, -1.5429] m; CIs include 0 on gy3 and gy3L.
- Long projections (Bakuzis checks: whether 100 year and longer projections keep the expected stand relationships; site index 10 to 18 m): no height or volume site-order inversions (an age where a poorer site has more height or volume than a better one) from the fir, spruce or mixed starts (the mortality-only configuration: 2 of 11 mixedwood and 1 of 11 spruce-fir ages, 1 of 11 from the spruce start); spruce-fir self-thinning slope (ln trees per ha on ln QMD) from the mixed start -2.17 to -2.08, inside the -2.2 to -1.2 band.
- Identity: through `customRun_fvsRunAcadian.R` inside FVS, on 20 long-interval northeastern stands and 32 long-interval Acadian stands (12 Prince Edward Island, 12 New Brunswick, 8 Maine): with the switches off, every FVS output table equals f53216b, also with the equations commit alone; with the switches on and the per-stand inputs passed through runOps, every table equals the validation runs.

**Named failures (accepted by decision).**
- Against the mortality-only configuration, basal area RMSE ties on gy2L [-0.0201, +0.0171] and gy3 [-0.0098, +0.0030] (the gate needed an upper limit at or below 0 on every set).
- Diameter out-of-fold error in PE -0.0223 cm/yr, beyond the 0.02 limit.
- Spruce-fir self-thinning slope from the balsam fir start -3.02 to -2.70 (spruce start -2.86 to -2.67), outside the band.
- Survivor DBH increment overpredicted: pooled observed over predicted 0.90 (0.89, 0.77, 1.04, 0.95 by set); the mortality-only configuration was 0.96.
- Height out-of-fold mean error beyond the 0.02 m/yr limit: QC +0.030, NB -0.078, PE -0.124. The error grows with tree height (observed over predicted, trees under 5 m to 20 m and taller: NB 0.84 to 1.80, QC 0.62 to 1.02), so it is not a level shift.
- Also on record: mortality expected over observed in NS (ln -0.107) beyond 0.10, NB and PE limited by plot protocol.

**Notes.**
- Nova Scotia stands take the Maine height terms: the height fitting data hold no Nova Scotia trees (the Nova Scotia permanent plots record heights carried forward or rounded and serve only as a check set, mean error +0.072 m/yr). The diameter increment has its own Nova Scotia intercept.
- Small-tree height growth: out of fold, the height increment of trees under 5 m tall is overpredicted (ME +0.046, NB +0.070, QC +0.105 m/yr on 67, 375 and 167 trees), as is QC at 5 to 10 m (+0.076 on 33,755 trees). In the long projections no poorer site overtakes a better one in height, but mean stand height is not monotone at site index 16 and 18 m from the balsam fir start and at 10 and 12 m from the mixed start. Use with care for young stands and for ingrowth (14.4).

**Left.**
- Review the measurement protocol of the New Brunswick (UNB PSP) and Prince Edward Island permanent plots: under the fit without jurisdiction terms, New Brunswick plots measured only at intervals of 4 years or more grew 1.48 times the predicted diameter increment, against 1.01 where shorter intervals exist, and the fitting data hold no field that separates the plot series.
- Ingrowth (14.4).
- Version tag, header notes and FVS interface widgets for the new runOps fields.

## Research versions

These ran in R outside FVS and are not production code. Retrieve a file with `git show <tag>:<path>`.

| Version | Date | Changes | Tag and path | md5 |
|:--|:--|:--|:--|:--|
| 14.1 | September 24, 2026 | Two optional diameter increment multipliers on 14.0.4, one for stems above 12.7 cm in every stand and one for release after commercial thinning. | `research-14.1`, `engine/AcadianGY_14.1.r` | 0bf27dde81240e6bdf59c9a90f0051bd |
| 14.0.4 | September 17, 2026 | Optional mortality in three linked steps (whether a plot loses trees, how much basal area it loses, and which trees die) and a refitted stand basal area growth limit. | `research-14.1`, `engine/AcadianGY_14.0.4.r` | 61f95d99f896e8e513930d6e33a7391a |
| 13.1 | August 13, 2026 | Hierarchical (mixed model) refit. The base file that 14.0.4 and 14.1 load. | `research-14.1`, `engine/AcadianGY_13.1.r` | 5894df6013c701d09e7ba67ba6c2f090 |
| 12.11.1 | September 8, 2026 | Repairs to 12.11 for cases where mortality stopped and projections became growth only; no fitted coefficient changed. | `archive-2026-11-02`, `scripts/AcadianGY_12.11_hardwood-branch-20260908.r` | 127cffc33ec35607e3b138a7acf12384 |
| 12.11 | July 22, 2026 | Hardwood form and risk update. | `archive-2026-11-02`, `scripts/AcadianGY_12.11.r` | 6b4e0b37285d581b2a861c64c99d47d0 |

In a benchmark of October 16, 2026 across 19 sets of remeasured plots, 14.1 had the smallest ten year error of the versions compared, a median absolute biomass bias of 3.8% against 9.6% for a 13.1 configuration. It also overpredicted growth after heavy harvests and lost biomass in most unmanaged stands over 200 year projections, so none of it has moved into production. Studies after 14.1 tested changes to height growth in Quebec, ingrowth, survival in Nova Scotia, and the thinning response, and none was adopted. The reports are in Zenodo version 1.10.0 (https://doi.org/10.5281/zenodo.23670727).

## Repository changes

November 3, 2026. `main` now holds only the production model, its documentation, and these notes. The 14.1 research files moved to tag `research-14.1`. `CLAUDE.md` collects Ben Rice's rules for AI assistants.

November 2, 2026. `main` was reduced from 3,681 files to the 14.1 release. Everything removed is at tag `archive-2026-11-02`, and the 18 former branches are tags under `branch/`.
