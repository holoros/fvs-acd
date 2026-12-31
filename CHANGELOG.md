# FVS-ACD candidate model: version notes

This branch holds only the candidate for review: the two model files in `production/` and these notes. The files identify themselves as AcadianV14.4. They are unchanged from https://github.com/holoros/fvs-acd/tree/production/14.4, where the full development changelog is kept.

- Starting point: production 12.5.1 as of November 21, 2026, https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/commit/f53216b3aeec6f699b2a7896e424e88536f776d6
- Code differences from that starting point: https://github.com/holoros/fvs-acd/compare/5f80558...CandidateModel

## Running it

Copy both files over the ones in the `fvsOL` `extdata` folder. **The new equations are off until you turn them on.** With the first three settings at "No" and `uiAcadianSDIMAX` blank, the model gives the same output as the starting point.

| Setting in `runOps` | Value for the candidate | What it does |
|:--|:--|:--|
| `uiAcadianTreeMort143` | "Yes" (file default "No") | new annual mortality equation for each tree, in place of the stand mortality event |
| `uiAcadianDG143` | "Yes" (file default "No") | new diameter increment equation |
| `uiAcadianDHT143` | "Yes" (file default "No") | new height increment equation |
| `uiAcadianMortHarvestV144`, `uiAcadianMortHwclassV144`, `uiAcadianMortBeechV144` | "Yes" (file default) | mortality multipliers for years since harvest, hardwood form and risk class, and beech by DBH; they act only with the new mortality equation |
| `uiAcadianSDIMAX` | stand maximum SDI, trees per ha at 25.4 cm | replaces the Weiskittel and Kuehne (2019) equation; blank uses that equation |
| `uiAcadianECO` | CEC Level 3 ecoregion code, for example "8.1.8" | regional adjustment to mortality; blank applies none |
| `uiAcadianJURIS` | "ME", "NB", "NS", "PE" or "QC" | regional adjustment to diameter increment and the multipliers; blank uses Maine |

The new diameter and height equations read the stand site index in the FVS input as environmental site index (ESI). Climate site index (CSI) in that field is not what they were fit to.

## What changed

- Mortality: an annual probability for each tree from species, DBH, basal area in larger trees and ecoregion. The production stand event fires only above a set probability, so closed stands lost too little basal area.
- Diameter and height increment: refit on the regional remeasurement data with site index, and for diameter also relative density and jurisdiction.
- Mortality multipliers for harvest, hardwood class and beech.
- Ingrowth equations are unchanged from production.

## Test results

All runs went through `customRun_fvsRunAcadian.R` inside FVS on remeasured plots not used in fitting. The table compares the new mortality, diameter and height equations with production 12.5.1, with ingrowth off. RMSE is for annual change in stand basal area; the interval is the paired 95% bootstrap interval of the difference.

| Test plots | Plots | RMSE, new (m² ha⁻¹ yr⁻¹) | RMSE, production (m² ha⁻¹ yr⁻¹) | Interval of the difference |
|:--|--:|--:|--:|:--|
| Acadian region, 5 to 15 years | 1,669 | 0.8037 | 0.8774 | -0.0936 to -0.0521 |
| Acadian region, 20 years or more | 599 | 0.4659 | 0.4939 | -0.0530 to -0.0031 |
| NY, NH and MA, 5 to 15 years | 766 | 0.4305 | 0.4881 | -0.1009 to -0.0234 |
| NY, NH and MA, long intervals | 578 | 0.2574 | 0.3376 | -0.1055 to -0.0569 |

Adding the three multipliers changed little: on the 599 long-interval Acadian plots RMSE went from 0.4659 to 0.4677 (interval 0.0010 to 0.0028), with the loss coming from the beech multiplier in New Brunswick and Prince Edward Island.

## Known problems

- Diameter growth of surviving trees is overpredicted: observed growth is 0.90 of predicted.
- Self-thinning is too steep in stands that start as balsam fir or spruce.
- Height increment is underpredicted in New Brunswick (0.078 m yr⁻¹) and Prince Edward Island (0.124 m yr⁻¹), and overpredicted in Quebec (0.030 m yr⁻¹).
- The harvest and hardwood class multipliers have not been tested on independent plots outside Maine.

## Not yet in these files

- Midgard commit https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/commit/4ab4d53a9e37f2785110294c9547dcbe7b588888 (December 11, 2026): the hardwood modifier fixes and the crown ratio sign change in the runner. A comparison with current production will include those differences.
- The hardwood percentage correction to the Weiskittel and Kuehne (2019) maximum SDI equation. `calc_sdi_max()` still passes a proportion, so it affects any run with `uiAcadianSDIMAX` blank.
