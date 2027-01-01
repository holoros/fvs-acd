# FVS-ACD 14.4 candidate: version notes

This branch holds only the two model files for review, in `production/`, and these notes. 14.4 adds new mortality, diameter increment and height increment equations to production 12.5.1 (December 11, 2026, https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/commit/4ab4d53a9e37f2785110294c9547dcbe7b588888).

All code changes from that version: https://github.com/holoros/fvs-acd/compare/d5f6ac4b44e2df53c403a4631f1be9604904a4de...CandidateModel

## Running it

Copy both files over the ones in the `extdata` folder of the `fvsOL` package. **The new mortality equation is on. The new diameter and height equations are off**, because production growth did better on measured trees (see the FIA check below). Turn them on with the settings in the table, in `runOps` or in the FVS interface. Setting all three to "No" gives production plus the hardwood percentage and species multiplier fixes.

**Set `uiAcadianECO` and `uiAcadianSDIMAX` for each stand.** With both left blank, the new mortality equation does no better than production. Names containing v143 or v144 mark code added for this candidate.

| Setting in `runOps` | Use for 14.4 | If not set | What it does |
|:--|:--|:--|:--|
| `uiAcadianTreeMort143` | "Yes" | "Yes" | annual mortality equation for each tree, in place of the stand mortality event |
| `uiAcadianDG143` | "No" | "No" | diameter increment equation |
| `uiAcadianDHT143` | "No" | "No" | height increment equation |
| `uiAcadianMortHarvestV144` | "Yes" | "Yes" | mortality multiplier for years since harvest |
| `uiAcadianMortHwclassV144` | "Yes" | "Yes" | mortality multiplier for hardwood form and risk class |
| `uiAcadianMortBeechV144` | "Yes" | "Yes" | mortality multiplier for beech by DBH |
| `uiAcadianSDIMAX` | stand maximum SDI, trees per ha at 25.4 cm | blank | replaces the Weiskittel and Kuehne (2019) equation; blank or an invalid value uses that equation |
| `uiAcadianECO` | CEC Level 3 ecoregion code, such as "8.1.8" | blank | regional adjustment to mortality; blank or an unknown code applies none |
| `uiAcadianJURIS` | "ME", "NB", "NS", "PE" or "QC" | blank | regional adjustment to diameter increment and the multipliers; blank or an unknown code uses Maine |

The multipliers act only with the new mortality equation. The diameter and height equations use the stand site index in the FVS input, so no outside data are needed. They were fit to environmental site index (ESI), not climate site index (CSI). On 525 Seven Islands plots, running with ESI in place of CSI changed basal area at year 100 by 0.04 m² ha⁻¹ (95% bootstrap interval -0.09 to 0.15).

## Equations

Coefficients have the same names here and in `AcadianGY.R`. Those ending in .spp vary by species, .sg by species group, .jur by jurisdiction, and .eco by ecoregion. DBH and D are in cm, height in m, basal area in larger trees (BAL) in m² per ha, crown ratio (CR) is a proportion, SI is site index in m, and RD is plot relative density.

**Mortality**, `tree_hazard_v143()`. Annual survival is exp(-h), multiplied by the production thinning, budworm and hardwood modifiers, where

ln(h) = b0.spp + b1.sg ln(D) + b2.sg D + b3 BAL / ln(D + 1) + b4.sg Q(D) + b.eco + b5 ln(5)

The species groups are spruce and fir, other softwoods, intolerant hardwoods, and other hardwoods. Q(D) is a curve in DBH for spruce and fir only. D is at least 9.1. The last term sets the remeasurement interval to 5 years. The three multipliers apply to h. The FVS species mortality multiplier (`mort.mult`) applies as in production. The hardwood class multiplier reads form and risk from the FVS special tree status code (10 times form, plus risk), so it acts only on hardwoods that have one.

**Diameter increment**, `ddbh_v143()`

ln(dDBH) = b0.spp + b1 ln(D) + b2.spp D + (b3 + b3.jur) ln(CR) + b4 ln(softwood BAL + 0.1) + b5 hardwood BAL + (b6.sg + b7 RD) ln(SI) + b8 RD + b0.jur

The production modifiers and plot basal area limit still apply.

**Height increment**, `dht_v143()`, for trees 5 m and taller

ln(dHT) = b0.spp + b1 ln(height) + b2.spp height + b3 CR + b4 BAL + b5.sg ln(SI)

Trees below 5 m use the production equation. Neither increment equation has a realistic upper limit: the code stops only at about 20 m and 20 cm per year. In the test runs height increment reached 1.5 m per year at most, but the equation gives 3.1 m for a balsam fir 5 m tall with a crown ratio of 0.2, BAL 20 m² ha⁻¹ and site index 15 m.

**Maximum SDI.** `sdi_max_weiskittel()` now uses hardwood basal area in percent (0-100), as the publication intended.

**Species multipliers.** `BAIMULT`, `HTGMULT` and `MORTMULT` had no effect in production. `fvsRunAcadian()` stored the current values in the global environment but built the tree list from a local copy made before FVS processed the keywords. The tree list now uses the current values. Runs without these keywords do not change.

Ingrowth equations are unchanged.

## Accuracy on remeasured plots

The plots were not used in fitting. Runs went through `customRun_fvsRunAcadian.R` in FVS with ingrowth off. RMSE is for annual change in stand basal area (m² ha⁻¹ yr⁻¹), and the interval is the paired 95% bootstrap interval of the difference. The new equations were run without the three multipliers.

| Plots | Number | RMSE, new equations | RMSE, production | Interval of the difference |
|:--|--:|--:|--:|:--|
| Acadian region, 5 to 15 years | 1,669 | 0.8037 | 0.8774 | -0.0936 to -0.0521 |
| Acadian region, 20 years or more | 599 | 0.4659 | 0.4939 | -0.0530 to -0.0031 |
| NY, NH and MA, 5 to 15 years | 766 | 0.4305 | 0.4881 | -0.1009 to -0.0234 |
| NY, NH and MA, 20 years or more | 578 | 0.2574 | 0.3376 | -0.1055 to -0.0569 |

Adding the multipliers raised RMSE on the 599 long interval Acadian plots from 0.4659 to 0.4677 (interval 0.0010 to 0.0028). The beech multiplier in New Brunswick and Prince Edward Island caused the increase. The hardwood class multiplier had no effect in those runs because of an error, now fixed (see the checks below).

These results are from https://github.com/holoros/fvs-acd/blob/production/14.4/CHANGELOG.md. They were run before four changes now in the files: the December 11 production fixes, the hardwood percentage, the use of the production height equation below 5 m, and the hardwood class fix. They have not been rerun, and the regional FIA check below did not find the same gain for the three equations together.

## Check against US Forest Service FIA remeasurements in the region

January 1, 2027, on the current files. The data are FIA tree remeasurements from northern Maine, New Hampshire, Vermont and New York, 1999 to 2020, in https://github.com/nealmaker/fia-data-nf (`rda/nf-fia.rda`, commit 2c7bf8a). The sample is one uncut interval of 3 to 8 years at each of 790 plot locations (400 in Maine, 130 in each other state), with 35,567 trees and 3,150 deaths. Each plot ran through `customRun_fvsRunAcadian.R` with ingrowth off.

Inputs that had to be assumed: site index of 50 ft for every plot, all spruce as red spruce, and, where stated, a maximum SDI of 950 stems per ha and ecoregion 8.1.8 for every plot. The new equations were fit partly to FIA plots in these states, so this is not an independent test and it favors them.

Basal area change of the starting trees, m² ha⁻¹ yr⁻¹. The observed mean is 0.43. The last column is a 95% bootstrap interval.

| Equations | Maximum SDI and ecoregion | Predicted mean | RMSE | RMSE minus production |
|:--|:--|--:|--:|:--|
| Production | blank | 0.20 | 0.589 | |
| New mortality only | supplied | 0.22 | 0.528 | -0.083 to -0.040 |
| New mortality only | blank | 0.11 | 0.593 | -0.018 to 0.028 |
| All three new equations | blank | 0.04 | 0.662 | 0.045 to 0.100 |

- On 198 of these plots, all three new equations with both inputs supplied had an RMSE of 0.546, against 0.567 in production (difference -0.070 to 0.031). New mortality only had 0.501 (-0.102 to -0.028).
- Predicted deaths with new mortality only are 0.90 of observed (0.85 to 0.94) with the inputs supplied and 1.14 (1.08 to 1.19) with them blank. Production gives 0.98 (0.92 to 1.04), but it underpredicts deaths of hardwoods up to 12.7 cm DBH (0.67) and overpredicts softwoods from 12.7 to 30 cm (1.24).
- For hardwoods over 30 cm, predicted deaths are 1.02 of observed (0.85 to 1.25) with the inputs supplied and 1.30 (1.10 to 1.59) with them blank.
- Every version underpredicts diameter growth. On the 198 plots the observed mean is 0.24 cm per year and predictions are 0.17 to 0.20. Part of this may come from the assumed site index.
- Measured height increment rises with crown ratio. The new height equation falls:

| Crown ratio, percent | Trees | Observed, m per year | New equation | Production |
|:--|--:|--:|--:|--:|
| 20 or less | 1,613 | 0.12 | 0.40 | 0.12 |
| 20 to 40 | 12,980 | 0.12 | 0.22 | 0.12 |
| 40 to 60 | 6,630 | 0.15 | 0.15 | 0.13 |
| over 60 | 2,357 | 0.20 | 0.07 | 0.16 |

The same runs on 89 Rhode Island plot intervals (https://github.com/hunter-stanke/rFIA) showed the same height pattern. There the new mortality equation, with both inputs blank, predicted 2.5 times the observed deaths of hardwoods over 30 cm. Most of those trees are oaks.

## Checks on the files in this branch## Checks on the files in this branch

December 31, 2026, through `customRun_fvsRunAcadian.R`, with FVS-NE built from https://github.com/USDAForestService/ForestVegetationSimulator. The 17 runs were the five in the FVS-NE test file `net01.key`, and six Lake States stands from `FVS_Data.db.default` run as FVS-NE stands for 50 years, each uncut and thinned to 70 ft² per acre. The Lake States stands show whether the model behaves, not how accurate it is.

- All 17 runs finished without errors, with the new equations on and off.
- Mortality does not stop with the new equations. In the same 12 Lake States runs (six stands, uncut and thinned), stems per acre fell in all 60 ten-year periods. With the new equations off they did not fall in 18 of the 60.
- With the new equations off and before the hardwood percentage change, output matched production exactly.
- The hardwood percentage change moved basal area by 0.9 m² ha⁻¹ at most.
- Without the 5 m limit, the new height equation gave trees under 2 m tall a mean height increment of 5.3 m per year, against 0.06 m from the production equation.
- The hardwood class multiplier was 1 for every tree, because the code read the wrong column for form and risk. It now acts. In the six uncut Lake States stands, with form 6 and risk 3 assigned to five hardwood species as a test, basal area after 10 years was 0.3 to 3.2 m² ha⁻¹ lower than without the multiplier. Stands without codes, and production settings, did not change.
- Stands with no site index, a site index of 0, no trees, one tree, or no heights and crown ratios ran without errors.
- Ingrowth, budworm, each jurisdiction code, and invalid values for the last three settings in the table ran without errors. A value given for one stand changed only that stand.
- January 1, 2027: the code was rewritten to the production style: species lookups in the `calc_*` functions, plain coefficients passed to the equation functions, and parameter tables in their own commit. Output matched the earlier candidate files exactly in 11 settings on the Lake States stands and in the harvest runs. An unused years-since-cut term was removed.

## Known problems

- Stands with large hardwoods, thinned stands above all. In the six thinned Lake States stands, basal area went from 16.1 to 15.6 m² ha⁻¹ in 40 years, against 21.9 in production. The new mortality equation causes this. These runs had no ecoregion set, and the FIA check above shows that large hardwood mortality is too high in that case. Hardwood mortality rises with DBH above about 20 cm, so stands with a few large trees lose about what they grow. One uncut hardwood stand also went from 32.6 to 31.2 m² ha⁻¹ in 50 years, against 42.9 in production.
- Height increment falls as crown ratio rises, which is the reverse of what is expected for an individual tree, and the effect is large. For a balsam fir 12 m tall with BAL 15 m² ha⁻¹ and site index 15 m, height increment is 1.14 m per year at a crown ratio of 0.2 and 0.03 at 0.8. Production gives 0.15 and 0.19. Measured increment rises with crown ratio (see the FIA check).
- Bias in diameter increment is not settled. In the earlier test observed growth was 0.90 of predicted, and in the FIA check it was higher than predicted.
- Stands that start as balsam fir or spruce self-thin too steeply.
- Height increment is underpredicted in New Brunswick (0.078 m per year) and Prince Edward Island (0.124 m per year) and overpredicted in Quebec (0.030 m per year).
- Mortality of trees below 10 cm DBH has not been tested, because the fitting data have none.
- The hardwood class multiplier has not been tested on independent plots in FVS, since it did not act in the earlier runs. Production already adjusts hardwood survival for form class, and both adjustments now apply to the same trees, so form may be counted twice.
- The harvest multiplier has not been tested on independent plots outside Maine, and it varies sharply from year to year. In Maine after a light removal it is 4.81 in year 4 and 0.21 in year 7. The average over 20 years is close to 1.
- Young stands grow much faster with the New Brunswick setting than with the Maine default. In seven made-up test stands that start at 2,500 trees per ha and 1.5 to 4.5 cm DBH, basal area at year 20 was 19 to 27 m² ha⁻¹ with New Brunswick and 12 to 16 with Maine. By year 100 the two were within 4 m² ha⁻¹. Set `uiAcadianJURIS` for any stand outside Maine.
