# Use of this repository in the Northern Forest multi-model evaluation

FVS-ACD was one of the models compared in Maine as part of a six state study (Maine, New Hampshire, Vermont, Michigan, Wisconsin, Minnesota). Data, scoring and assumptions are described at https://github.com/holoros/northern-forest-mpi/blob/main/docs/MODEL_DOCUMENTATION.md. This page records how FVS-ACD was set up there and how to run the matching scenario without harvest.

## Setup as evaluated

Versions 14.1 (https://github.com/holoros/fvs-acd/tree/research-14.1) and 14.3 (https://github.com/holoros/fvs-acd/tree/production/14.3-f53216b) were run for Maine with the Maine region code and a site index of 14 m. Neither is production code. Version 14.3 was scored from a 2006 start after the 14.1 result was known. FIA plots were among the data used to fit both versions, so some scored plots were probably also fitting plots.

## Common data and scoring

Observations are US Forest Service FIA remeasurement pairs from the public FIA database. Statewide targets are aboveground live dry biomass (no foliage, live trees 1 in and larger, forest land), gross growth, mortality, net growth and removals. The scoring method is described in the linked documentation. No restricted plot data are in either repository.

## No harvest scenario protocol

Each modeling group runs its own model without harvest, for comparison with the runs in the study.

- Extent: one or more of the six states, all forest land.
- Start: state the start year and the inventory used. Runs in the study start in 2000 (FVS), 2006 (the Carbon Budget Model, CBM, with Gompertz yield curves) or 2025 (yield curves). CBM, CEM (a plot imputation model, https://github.com/holoros/fia-cem-maine) and LANDIS-II run 50 years.
- Harvest: none. Say whether natural disturbance and regeneration are on.
- Climate: none or baseline. Say which.
- Return per state and year (5 or 10 yr steps, at least 50 years): aboveground live biomass (Tg dry mass, live trees 1 in and larger, no foliage) or carbon with the fraction stated, forest area (ha), and gross growth and mortality if available.
- Reference values, no harvest, 50 years unless noted: FVS stem volume 2000 to 2100 +193% (default) and +107% (recalibrated), six state total; CBM with FVS curves +59% to +70%; Gompertz CBM +17% (MI), +31% (MN), +26% (WI); CEM +16% (NH) to +59% (WI); LANDIS-II Maine +91%; FIA yield curves +28% (NH) to +51% (MI). These are demonstration or sensitivity results, not projections.
