# Changelog

## Production releases

| Version | Date | Changes | md5 of `AcadianGY.R` |
|:--|:--|:--|:--|
| 12.5.1 | December 11, 2026 | Bug fixes in the hardwood form and risk modifiers for diameter growth and survival. The runner passes imputed crown ratios to FVS as positive values, which avoids a problem with the Fire and Fuels Extension. In `production/`. [Commit](https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/commit/4ab4d53a9e37f2785110294c9547dcbe7b588888) | 4aa5eac728f70c96cfef6ebb98ab6dca |
| 12.5.1 | November 21, 2026 | Stand and run options are passed to the growth, mortality and ingrowth functions as arguments. Ingrowth tree ID assignment updated. [Commit](https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/commit/f53216b3aeec6f699b2a7896e424e88536f776d6) | fc236237e6c6b7ec55caed6b749f654c |
| 12.5.1 | November 20, 2026 | Diameter growth passed to FVS inside bark using FVS-NE bark ratios. Fixes to taper and diameter inside bark. Ingrowth tree IDs no longer collide with FVS tree IDs. The runner calls `fvsGetTreeAttrs()` at the correct step. [Commit](https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/commit/a8036ef30afdbc3cd529f2855c5c4d6e5e2f9255) | 285ae5fd2cca0314efbf6f996c70f0e0 |
| 12.5.1 | November 3, 2026 | 17 further FVS-NE species codes mapped to the other hardwood (OH) or other softwood (OS) attributes; duplicate pin cherry row removed (PC, kept as PR); thinning modifiers take basal area removed in percent, which is what the runner passes; summary values guarded against missing values; species calibration multipliers joined into the tree list. | acdcb964b2bf75da965b39ec212423f7 |
| 12.5.0 | June 6, 2026 | Rewrite of 12.3.5 with standardized names, one calculation function per model component, and no plyr dependency. The version in the official USDA build of FVS. | 3489f6b8cb68507c1530bce429683b55 |

Version 12.5.1 was first released on October 24, 2026. Ben Rice's notes at the top of `production/AcadianGY.R` list the changes back to 12.3.0.

## Candidate for review

FVS-ACD 14.4 has new mortality, diameter increment and height increment equations. The files and version notes are on the [CandidateModel branch](https://github.com/holoros/fvs-acd/tree/CandidateModel).

## Research versions

These ran in R outside FVS and were not adopted. Retrieve a file with `git show <tag>:<path>`. Tags: [research-14.1](https://github.com/holoros/fvs-acd/tree/research-14.1), [archive-2026-11-02](https://github.com/holoros/fvs-acd/tree/archive-2026-11-02).

| Version | Date | Changes | Tag and path | md5 |
|:--|:--|:--|:--|:--|
| 14.1 | September 24, 2026 | Two optional diameter increment multipliers on 14.0.4, one for stems above 12.7 cm in every stand and one for release after commercial thinning. | `research-14.1`, `engine/AcadianGY_14.1.r` | 0bf27dde81240e6bdf59c9a90f0051bd |
| 14.0.4 | September 17, 2026 | Optional mortality in three linked steps (whether a plot loses trees, how much basal area it loses, and which trees die) and a refitted stand basal area growth limit. | `research-14.1`, `engine/AcadianGY_14.0.4.r` | 61f95d99f896e8e513930d6e33a7391a |
| 13.1 | August 13, 2026 | Mixed model refit. 14.0.4 and 14.1 load this file. | `research-14.1`, `engine/AcadianGY_13.1.r` | 5894df6013c701d09e7ba67ba6c2f090 |
| 12.11.1 | September 8, 2026 | Repairs to 12.11 for cases where mortality stopped and projections became growth only; no fitted coefficient changed. | `archive-2026-11-02`, `scripts/AcadianGY_12.11_hardwood-branch-20260908.r` | 127cffc33ec35607e3b138a7acf12384 |
| 12.11 | July 22, 2026 | Hardwood form and risk update. | `archive-2026-11-02`, `scripts/AcadianGY_12.11.r` | 6b4e0b37285d581b2a861c64c99d47d0 |

A comparison on October 16, 2026 used 19 sets of remeasured plots. Version 14.1 had the smallest ten year error, with a median absolute biomass bias of 3.8 percent against 9.6 percent for 13.1. It also overpredicted growth after heavy harvests and lost biomass in most unmanaged stands over 200 years, so it was not adopted. Later tests of height growth in Quebec, ingrowth, survival in Nova Scotia and the thinning response were not adopted either. Reports are at https://doi.org/10.5281/zenodo.23670727.

## Repository changes

December 31, 2026. `production/` updated to the December 11 release. `CLAUDE.md` combined with the rules of the FVS interface repository. The candidate model has its own branch. The Seven Islands comparison and the regional evaluation were removed from `main`; they are kept at [commit e41920b](https://github.com/holoros/fvs-acd/tree/e41920b4d8025aabf2ca2dda08532c77483b7004).

November 3, 2026. `main` now holds only the production model, its documentation, and these notes. The 14.1 research files moved to tag `research-14.1`. `CLAUDE.md` collects Ben Rice's rules for AI assistants.

November 2, 2026. `main` was reduced from 3,681 files to the 14.1 release. Everything removed is at tag `archive-2026-11-02`, and the 18 former branches are tags under `branch/`.
