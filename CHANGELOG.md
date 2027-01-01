# FVS-ACD 14.4 candidate: version notes

This branch holds only the two model files for review, in `production/`, and these notes. 14.4 adds new mortality, diameter increment and height increment equations to production 12.5.1 (December 11, 2026, https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/commit/4ab4d53a9e37f2785110294c9547dcbe7b588888).

All code changes from that version: https://github.com/holoros/fvs-acd/compare/d5f6ac4b44e2df53c403a4631f1be9604904a4de...CandidateModel

## Running it

Copy both files over the ones in the `extdata` folder of the `fvsOL` package. **The new equations are on.** To run the production equations instead, set the first three settings in the table to "No", in `runOps` or in the FVS interface. Production in that case still includes the hardwood percentage change under Maximum SDI. Names containing v143 or v144 mark code added for this candidate.

| Setting in `runOps` | Use for 14.4 | If not set | What it does |
|:--|:--|:--|:--|
| `uiAcadianTreeMort143` | "Yes" | "Yes" | annual mortality equation for each tree, in place of the stand mortality event |
| `uiAcadianDG143` | "Yes" | "Yes" | diameter increment equation |
| `uiAcadianDHT143` | "Yes" | "Yes" | height increment equation |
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

These results are from https://github.com/holoros/fvs-acd/blob/production/14.4/CHANGELOG.md. They were run before four changes now in the files: the December 11 production fixes, the hardwood percentage, the use of the production height equation below 5 m, and the hardwood class fix. They have not been rerun.

## Check against public US Forest Service FIA remeasurements

January 1, 2027. These are the current files. The data are the Rhode Island plots in https://github.com/hunter-stanke/rFIA (`data/fiaRI.rda`, commit 7166c07): 89 remeasured intervals at 58 locations, fully forested, with no cutting recorded and 3,101 trees. Each ran through `customRun_fvsRunAcadian.R` with ingrowth off, using measured height, crown ratio and FIA site index. Rhode Island is outside the Acadian region and its plots are mostly oak and red maple, so this is a test of behavior. Intervals are 95% bootstrap intervals by plot location.

| Measure | Observed | New equations | Production |
|:--|--:|--:|--:|
| Deaths, all trees | 275 | 289 | 112 |
| Deaths, hardwoods over 30 cm DBH (498 trees) | 20 | 50 | 13 |
| Change in basal area, m² ha⁻¹ yr⁻¹ | 0.18 | -0.03 | 0.42 |
| DBH increment, hardwoods, cm per year | 0.20 | 0.20 | 0.23 |
| DBH increment, softwoods, cm per year | 0.25 | 0.25 | 0.26 |
| Height increment at crown ratio 0.2 or less, m per year | 0.09 | 0.40 | 0.16 |
| Height increment at crown ratio over 0.5, m per year | 0.20 | 0.09 | 0.22 |

- Total mortality is much closer with the new equation: predicted deaths are 1.05 of observed (0.89 to 1.27), against 0.41 (0.29 to 0.56) in production.
- The new equation kills too many large hardwoods, 2.5 times observed (1.5 to 5.4).
- RMSE of basal area change is 0.54 with the new equations and 0.63 in production (difference -0.24 to 0.07), so the two are not separated.
- The new height equation does worse than production. RMSE of height increment is higher by 0.014 m per year (0.002 to 0.025). Using the production height equation with the new mortality and diameter equations leaves the basal area result unchanged.

One of these plots was also projected for 200 years with ingrowth on. Basal area leveled off at 39 m² ha⁻¹ with the new equations. In production it rose from 28 to 59 and was still rising.

## Checks on the files in this branch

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

- Stands with large hardwoods, thinned stands above all. In the six thinned Lake States stands, basal area went from 16.1 to 15.6 m² ha⁻¹ in 40 years, against 21.9 in production. The new mortality equation causes this, and the FIA check above shows the same problem on measured trees. Hardwood mortality rises with DBH above about 20 cm, so stands with a few large trees lose about what they grow. One uncut hardwood stand also went from 32.6 to 31.2 m² ha⁻¹ in 50 years, against 42.9 in production.
- Height increment falls as crown ratio rises, which is the reverse of what is expected for an individual tree, and the effect is large. For a balsam fir 12 m tall with BAL 15 m² ha⁻¹ and site index 15 m, height increment is 1.14 m per year at a crown ratio of 0.2 and 0.03 at 0.8. Production gives 0.15 and 0.19. Measured increment in the FIA check rises with crown ratio.
- Diameter increment of surviving trees is overpredicted. Observed growth is 0.90 of predicted.
- Stands that start as balsam fir or spruce self-thin too steeply.
- Height increment is underpredicted in New Brunswick (0.078 m per year) and Prince Edward Island (0.124 m per year) and overpredicted in Quebec (0.030 m per year).
- Mortality of trees below 10 cm DBH has not been tested, because the fitting data have none.
- The hardwood class multiplier has not been tested on independent plots in FVS, since it did not act in the earlier runs. Production already adjusts hardwood survival for form class, and both adjustments now apply to the same trees, so form may be counted twice.
- The harvest multiplier has not been tested on independent plots outside Maine, and it varies sharply from year to year. In Maine after a light removal it is 4.81 in year 4 and 0.21 in year 7. The average over 20 years is close to 1.
- Young stands grow much faster with the New Brunswick setting than with the Maine default. In seven made-up test stands that start at 2,500 trees per ha and 1.5 to 4.5 cm DBH, basal area at year 20 was 19 to 27 m² ha⁻¹ with New Brunswick and 12 to 16 with Maine. By year 100 the two were within 4 m² ha⁻¹. Set `uiAcadianJURIS` for any stand outside Maine.
