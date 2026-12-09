# Changelog

## Production releases

| Version | Date | Changes | md5 of `AcadianGY.R` |
|:--|:--|:--|:--|
| 12.5.1 | October 24, 2026, revised November 20, 2026 | November 20 revision by Ben Rice (Midgard commit a8036ef3): diameter growth passed to FVS inside bark using FVS-NE bark ratios; taper and dib fixes; ingrowth tree IDs no longer collide with FVS tree IDs; runner calls fvsGetTreeAttrs() at the correct step. In `production/`. | 285ae5fd2cca0314efbf6f996c70f0e0 |
| 12.5.1 | October 24, 2026, revised November 3, 2026 | 17 further FVS-NE species codes mapped to the other hardwood (OH) or other softwood (OS) attributes; duplicate pin cherry row removed (PC, kept as PR); thinning modifiers take basal area removed in percent, which is what the runner passes; summary values guarded against missing values; species calibration multipliers joined into the tree list. | acdcb964b2bf75da965b39ec212423f7 |
| 12.5.0 | June 6, 2026 | Rewrite of 12.3.5 with standardized names, one calculation function per model component, and no plyr dependency. The version in the official USDA build of FVS. | 3489f6b8cb68507c1530bce429683b55 |

Ben Rice's notes at the top of `production/AcadianGY.R` list the changes back to 12.3.0.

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

### 14.4, in development (status December 9, 2026)

Version 14.4 adds five optional components to the final 14.3 research build, each behind its own switch: a beech mortality adjustment, mortality by hardwood class, mortality after harvest, beech resprouting, and a refitted ingrowth model (ingrowth means trees that grow past the minimum measured diameter). It is not production code and nothing here has been proposed for the production files.

Long projection test (provisional). These runs used a height growth equation that was tested for 14.3 but not adopted. The test is being rerun on the equation 14.3 uses, and the numbers below will be replaced. 525 plots in 117 stands on Seven Islands Land Company ownership were projected 100 years through the Forest Vegetation Simulator (the plot set is described in `benchmarks/`, https://github.com/holoros/fvs-acd/tree/main/benchmarks). Relative density is the stand density index, computed from quadratic mean diameter and stem count, divided by the maximum for the plot; a value above 1.0 means the projection holds more stocking than the stand type is expected to carry. 135 plots already start above 1.0.

| Build | Plots above relative density 1.0 at year 100 | Basal area at year 100 (m² ha⁻¹) |
|:--|:-:|:-:|
| 14.4 with the existing ingrowth model | 14.7% | 35.7 |
| 14.4 with the refitted ingrowth model | 21.3% | 34.2 |
| 14.3 without a cap on maximum stand density | 15.6% | 37.2 |
| 14.3 with a cap on maximum stand density | 15.0% | 36.8 |

The refitted ingrowth model raises the share of overstocked plots by 6.7 percentage points over the existing one (95% interval 4.5 to 8.9, from resampling stands), by adding small stems to plots that were already close to the limit, so its switch stays off by default. With the existing ingrowth model, 14.4 does not differ from 14.3 on this measure (difference of 1.0 point, interval −4.0 to 2.0). An independent recomputation reproduced every number in the table.

Limits. The 14.4 and 14.3 runs in the table use different height growth equations, so the two versions differ in more than the 14.4 components. Among the 135 plots that start above 1.0, 14.4 keeps more of them above 1.0 at year 100 than 14.3 does (26.7% against 20.0%). The plots share only five distinct maximum density values. On 736 remeasured plots in Maine ecological reserves that were not used in any fit, 14.4 and 14.3 have the same error in net basal area change (difference of 0.07%, interval −0.05 to 0.21), and both predict about a third or less of the observed change; the inputs lack trees under 10 cm, so recruitment is missing from the projections.

## Data products

| Product | Date | Contents | Record |
|:--|:--|:--|:--|
| Cross-fitted site index map, version 1.0.0 | December 8, 2026 | 30 m raster of predicted site index (dominant tree height at base age 50, in metres) for the Acadian region, three GeoTIFF strips, with the code and the aggregate tables from the location recovery test. Each cell is predicted by a random forest that did not see the 1 degree block containing that cell. Restricted plot locations are not included, and there is no accuracy assessment against independent site index measurements. | https://doi.org/10.5281/zenodo.24972641 |

## Repository changes

November 3, 2026. `main` now holds only the production model, its documentation, and these notes. The 14.1 research files moved to tag `research-14.1`. `CLAUDE.md` collects Ben Rice's rules for AI assistants.

November 2, 2026. `main` was reduced from 3,681 files to the 14.1 release. Everything removed is at tag `archive-2026-11-02`, and the 18 former branches are tags under `branch/`.
