# FVS-ACD (AcadianGY)

AcadianGY is the R implementation of the Acadian variant of the Forest Vegetation Simulator (FVS-ACD), an individual tree growth and yield model for the spruce-fir and northern hardwood forests of Maine, New Brunswick, Nova Scotia, and Quebec. The model is maintained jointly by the University of Maine and Midgard Natural Resources.

## Production model

The production model is version 12.5.1, maintained by Ben Rice on the `main` branch of https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface. The two files in `production/` are exact copies from December 11, 2026. The official USDA release of FVS has the earlier 12.5.0.

FVS-ACD runs with three files: `AcadianGY.R`, `customRun_fvsRunAcadian.R`, and the FVS-NE shared library (`.dll` on Windows, `.so` on Linux). In R it also needs the `fvsOL` and `rFVS` packages, both built from the FVS interface repository. To update an installed copy of FVS, replace the two R files in the `extdata` folder of the `fvsOL` package.

- [Model overview](docs/production/AcadianModelOverview.html), November 3, 2026: each model component with its equation, source and R function
- [User guide](docs/production/FvsAcdUserGuide.pdf): how to run FVS-ACD

## Candidate model

Version 14.4 is under review and is not production code. The two model files and version notes are on the [CandidateModel branch](https://github.com/holoros/fvs-acd/tree/CandidateModel).

## What is here

| Path | Contents |
|:--|:--|
| `production/` | the 12.5.1 model and the file that runs it in FVS |
| `docs/production/` | the model overview and user guide |
| `docs/northern-forest-evaluation.md` | how FVS-ACD was used in a six state model comparison |
| `CHANGELOG.md` | releases, with links and file checksums |
| `CLAUDE.md` | rules for AI assistants working on this code |
| `CITATION.cff` | citation record |

Two analyses were moved off `main` on December 31, 2026. They are kept in the repository history:

- [Seven Islands comparison](https://github.com/holoros/fvs-acd/tree/e41920b4d8025aabf2ca2dda08532c77483b7004/benchmarks/seven_islands_100yr_20261203): summary results and code for a 100 year comparison of growth models on Seven Islands land
- [Regional evaluation](https://github.com/holoros/fvs-acd/tree/e41920b4d8025aabf2ca2dda08532c77483b7004/evaluation/2026-11-regional): code for the November 2026 comparison with remeasured plots

Research versions 12.11 to 14.1 were not adopted. The changelog says where to find them.

## Related data

[Site index map for the Acadian region](https://doi.org/10.5281/zenodo.24972641), December 8, 2026: a 30 m map of predicted site index (dominant tree height at base age 50, in meters). It has not been checked against independent site index measurements. Production FVS-ACD does not need it.

## Data policy

FIA true plot coordinates, tree lists keyed to plots, and proprietary industry inventories are never committed.

## Citation

Cite the Zenodo concept DOI, https://doi.org/10.5281/zenodo.22996790, which resolves to the latest deposited version, and state the version used. The deposit is licensed CC BY 4.0. The code does not yet carry a license file. For the diameter and height increment equations, cite Kuehne, Weiskittel, and Kershaw (2022, *Mathematical and Computational Forestry & Natural-Resource Sciences* 14(2):9-31).

## Contact

Aaron Weiskittel, Center for Research on Sustainable Forests, University of Maine (aaron.weiskittel@maine.edu), and Ben Rice, Midgard Natural Resources.
