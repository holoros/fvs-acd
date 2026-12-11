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

### 14.4, in development (status December 10, 2026)

Version 14.4 adds five optional components to the final 14.3 research build, each behind its own switch: a beech mortality adjustment, mortality by hardwood class, mortality after harvest, beech resprouting, and a refitted ingrowth model (ingrowth means trees that grow past the minimum measured diameter). The three mortality components were later carried into the production files and are on the review branch https://github.com/holoros/fvs-acd/tree/production/14.4 (changelog entry there); refitted ingrowth and beech resprouting were not carried.

Long projection test. 525 plots in 117 stands on Seven Islands Land Company ownership were projected 100 years through the Forest Vegetation Simulator (the plot set is described in `benchmarks/`, https://github.com/holoros/fvs-acd/tree/main/benchmarks), with the cap on maximum stand density switched on and the height growth equation that 14.3 uses. Relative density is the stand density index, computed from quadratic mean diameter and stem count, divided by the maximum for the plot; a value above 1.0 means the projection holds more stocking than the stand type is expected to carry. 135 plots already start above 1.0.

| Build | Plots above relative density 1.0 at year 100 | Basal area at year 100 (m² ha⁻¹) |
|:--|:-:|:-:|
| 14.3 | 11.4% | 35.8 |
| 14.4 with the existing ingrowth model | 12.8% | 35.8 |
| 14.4 with the refitted ingrowth model | 20.6% | 34.2 |

With the existing ingrowth model, 14.4 is close to 14.3: the share of overstocked plots is 1.3 percentage points higher (95% interval 0.2 to 2.7, from resampling stands) and basal area is the same. The refitted ingrowth model raises the share by 7.8 points over the existing one (interval 5.4 to 10.2), so its switch stays off by default. A relative density shut-off for the refitted ingrowth was tested and not built: in 87,284 measured intervals ingrowth declines smoothly with relative density and never stops, and the refitted model already matches it (predicted over observed 0.99 to 1.03 from relative density 0.5 to 1.2). Details are in the changelog entry on https://github.com/holoros/fvs-acd/tree/production/14.4.

Check against expected stand behavior. 25 stands at three levels of site quality were projected 100 years and scored against relationships that hold in real stands (the method is the modified Bakuzis matrix of Leary 1997, https://doi.org/10.1016/S0304-3800(96)01935-7).

| Relationship | 14.3 | 14.4, existing ingrowth | 14.4, refitted ingrowth |
|:--|:-:|:-:|:-:|
| Better sites are taller at every age | 100% | 100% | 100% |
| Better sites hold more volume at every age | 100% | 100% | 96% |
| Stem numbers fall along the expected self-thinning slope | 56.2% | 53.1% | 39.1% |
| Stands above relative density 1.0 | 16% | 16% | 28% |

Limits. The plots share only five distinct maximum density values. On 736 remeasured plots in Maine ecological reserves that were not used in any fit, 14.4 and 14.3 have the same error in net basal area change (difference of 0.07%, interval −0.05 to 0.21), and both predict about a third or less of the observed change; the inputs lack trees under 10 cm, so recruitment is missing from the projections. A first run of these tests on a height growth equation that 14.3 did not adopt gave the same ranking of the three builds.

## Data products

| Product | Date | Contents | Record |
|:--|:--|:--|:--|
| Cross-fitted site index map, version 1.0.0 | December 8, 2026 | 30 m raster of predicted site index (dominant tree height at base age 50, in metres) for the Acadian region, three GeoTIFF strips, with the code and the aggregate tables from the location recovery test. Each cell is predicted by a random forest that did not see the 1 degree block containing that cell. Restricted plot locations are not included, and there is no accuracy assessment against independent site index measurements. | https://doi.org/10.5281/zenodo.24972641 |

## Repository changes

November 3, 2026. `main` now holds only the production model, its documentation, and these notes. The 14.1 research files moved to tag `research-14.1`. `CLAUDE.md` collects Ben Rice's rules for AI assistants.

November 2, 2026. `main` was reduced from 3,681 files to the 14.1 release. Everything removed is at tag `archive-2026-11-02`, and the 18 former branches are tags under `branch/`.
