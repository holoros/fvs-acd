# FVS-ACD 14.4 candidate: version notes

This branch holds only the two model files for review, in `production/`, and these notes. 14.4 adds new mortality, diameter increment and height increment equations to production 12.5.1 (December 11, 2026, https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/commit/4ab4d53a9e37f2785110294c9547dcbe7b588888).

All code changes from that version: https://github.com/holoros/fvs-acd/compare/d5f6ac4b44e2df53c403a4631f1be9604904a4de...CandidateModel

An earlier, longer version of these notes, with details left out here: https://github.com/holoros/fvs-acd/blob/6e7807a1dfad5a4ecb3915163f8703ebd40e6749/CHANGELOG.md

## Running it

Copy both files over the ones in the `extdata` folder of the `fvsOL` package. **The new mortality equation is on. The new diameter and height equations are off**, because production growth did better on measured trees (see the FIA check below). Turn them on with the settings in the table, in `runOps` or in the FVS interface. Turn all three on for stands grown from regeneration (see Young stands under Known problems). Setting all three to "No" gives production plus the hardwood percentage and species multiplier fixes.

**Set `uiAcadianECO` for each stand.** Without it, the new mortality equation still predicts mortality better than production, but net basal area change is no better. Supplying `uiAcadianSDIMAX` made almost no difference in the FIA check. Names containing v143 or v144 mark code added for this candidate.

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

Assumed for every plot: site index 50 ft, all spruce as red spruce, and a maximum SDI of 950 stems per ha where one was supplied. Ecoregions were assigned by state, not from a map. The new equations were fit partly to FIA plots in these states, so this is not an independent test and it favors them.

Basal area change of the starting trees, m² ha⁻¹ yr⁻¹. The observed mean is 0.43. Intervals are 95% bootstrap intervals.

| Equations | Ecoregion | Predicted mean | RMSE | RMSE minus production | Deaths, predicted / observed |
|:--|:--|--:|--:|:--|--:|
| Production | not used | 0.20 | 0.589 | | 0.98 |
| New mortality only | 8.1.8 in Maine, 5.3.1 elsewhere | 0.20 | 0.540 | -0.072 to -0.026 | 0.95 |
| New mortality only | 8.1.8 everywhere | 0.22 | 0.528 | -0.083 to -0.040 | 0.90 |
| New mortality only | 5.3.1 everywhere | 0.17 | 0.557 | -0.054 to -0.010 | 1.01 |
| New mortality only | blank | 0.11 | 0.593 | -0.018 to 0.028 | 1.14 |
| All three new equations | blank | 0.04 | 0.662 | 0.045 to 0.100 | |

- With 8.1.8 in Maine and 5.3.1 elsewhere, new mortality beats production in Maine (-0.103 to -0.035) and New Hampshire (-0.104 to -0.014) and ties in Vermont (-0.044 to 0.062) and New York (-0.052 to 0.030).
- The gain comes from mortality. Scored on basal area lost to mortality alone, RMSE was 0.338 with new mortality (ecoregion by state) and 0.390 in production (difference -0.069 to -0.035). It was 0.359 with no ecoregion (-0.049 to -0.013). Using the observed mean for every plot gives 0.377, so production does worse than a constant rate. AUC, the chance that a tree that died was given a higher risk than one that lived, was 0.683 against 0.575.
- Every version underpredicts net change because diameter growth is too slow: basal area growth of surviving trees was 0.81 observed and 0.60 to 0.61 predicted. That is why an ecoregion code that predicts too few deaths (8.1.8 everywhere) scores best on net change.
- Assuming a site index of 40 or 65 ft in place of 50 did not change the ranking (198 plots; new mortality minus production -0.070 and -0.068).
- On the same 198 plots, RMSE was 0.570 in production, 0.502 with the ecoregion alone, and 0.501 with ecoregion and maximum SDI. Adding the new diameter equation raised it to 0.549, and all three gave 0.546.
- For hardwoods over 30 cm, predicted deaths are 1.02 of observed (0.85 to 1.25) with 8.1.8 and 1.30 (1.10 to 1.59) with no ecoregion.
- Measured height increment rises with crown ratio, from 0.12 m per year at 20% or less to 0.20 above 60%. The new height equation falls from 0.40 to 0.07. Production rises from 0.12 to 0.16.

## Checks on the files in this branch

December 31, 2026, through `customRun_fvsRunAcadian.R`, with FVS-NE built from https://github.com/USDAForestService/ForestVegetationSimulator. The 17 runs were the five in the FVS-NE test file `net01.key`, and six Lake States stands from `FVS_Data.db.default` run as FVS-NE stands for 50 years, each uncut and thinned to 70 ft² per acre. The Lake States stands show whether the model behaves, not how accurate it is.

- All 17 runs finished without errors, with the new equations on and off.
- Mortality does not stop with the new equations. In the same 12 Lake States runs (six stands, uncut and thinned), stems per acre fell in all 60 ten-year periods. With the new equations off they did not fall in 18 of the 60.
- With the new equations off and before the hardwood percentage change, output matched production exactly. That change moved basal area by 0.9 m² ha⁻¹ at most.
- The hardwood class multiplier had been 1 for every tree, because the code read the wrong column for form and risk. It now acts on coded stands and leaves the rest unchanged.
- Stands with no site index, a site index of 0, no trees, one tree, or no heights and crown ratios ran without errors.
- Ingrowth, budworm, each jurisdiction code, and invalid values for the last three settings in the table ran without errors. A value given for one stand changed only that stand.
- Rewriting the code to the production style did not change output in any of 11 settings or in the harvest runs.

## Known problems

- **Young stands.** The FIA plots are mostly mature. In stands grown from regeneration the defaults give low heights and volumes, and the production height equation is the reason. Seven made-up New Brunswick stands that start at 2 to 4 m tall, with a balsam fir site index of 15.9 m, were compared with the Open Stand Model (OSM) for the same strata. The table gives the median difference in merchantable volume from OSM. For now, turn on all three new equations for stands grown from regeneration, and set `uiAcadianJURIS`. This rests mainly on agreement with another model. Two other results point the same way. In the balsam fir stand, which starts 4 m tall, top height at projection year 40 was 15 to 16 m with the new height equation and 11 m with production. On the 27 FIA plots where the larger trees averaged 10 m or less in height, height increment was 0.23 to 0.36 m per year, against 0.14 to 0.17 predicted by production. The new diameter equation matters mostly before year 50, and its volumes there are the least certain.

| Equations | Year 30 | Year 50 | Year 70 | Year 100 |
|:--|--:|--:|--:|--:|
| Production equations | -56% | -39% | -41% | -38% |
| New mortality (14.4 defaults) | -62% | -40% | -31% | -28% |
| New mortality and height | -37% | -5% | -3% | 1% |
| All three, Maine setting | -58% | -19% | -7% | -1% |
| All three, New Brunswick setting | 21% | 6% | -4% | -4% |

- Stands with large hardwoods, thinned stands above all. In the six thinned Lake States stands, basal area went from 16.1 to 15.6 m² ha⁻¹ in 40 years, against 21.9 in production. These runs used all three new equations and no ecoregion, and the FIA check shows that large hardwood mortality is too high with no ecoregion. One uncut hardwood stand went from 32.6 to 31.2 m² ha⁻¹ in 50 years, against 42.9 in production.
- The crown ratio effect in the new height equation is reversed and large. For a balsam fir 12 m tall with BAL 15 m² ha⁻¹ and site index 15 m, it gives 1.14 m per year at a crown ratio of 0.2 and 0.03 at 0.8. Production gives 0.15 and 0.19.
- Bias in diameter increment is not settled. In the earlier test observed growth was 0.90 of predicted, and in the FIA check it was higher than predicted.
- Stands that start as balsam fir or spruce self-thin too steeply.
- The new height equation underpredicts in New Brunswick (0.078 m per year) and Prince Edward Island (0.124 m per year) and overpredicts in Quebec (0.030 m per year).
- Mortality of trees below 10 cm DBH has not been tested, because the fitting data have none.
- The hardwood class multiplier has not been tested on independent plots in FVS, since it did not act in the earlier runs. Production already adjusts hardwood survival for form class, and both adjustments now apply to the same trees, so form may be counted twice.
- The harvest multiplier has not been tested on independent plots outside Maine, and it varies sharply from year to year. In Maine after a light removal it is 4.81 in year 4 and 0.21 in year 7. The average over 20 years is close to 1.
- With the new diameter equation on, young stands grow much faster with the New Brunswick setting than with the Maine default. In seven made-up test stands, basal area at year 20 was 19 to 27 m² ha⁻¹ with New Brunswick and 12 to 16 with Maine. By year 100 the two were within 4 m² ha⁻¹. Set `uiAcadianJURIS` for any stand outside Maine. With the 14.4 defaults it changes only the mortality multipliers.
