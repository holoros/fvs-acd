# Production model, AcadianGY 12.5.1

These two files are the production FVS-ACD model maintained by Ben Rice (Midgard Natural Resources). They start from `fvsOL/inst/extdata/` on the `main` branch of MidgardNaturalResources/ForestVegetationSimulator-Interface at commit f53216b3 (November 21, 2026), https://github.com/MidgardNaturalResources/ForestVegetationSimulator-Interface/tree/f53216b3/fvsOL/inst/extdata, and add the proposed 14.3 tree mortality, diameter growth and height growth components. Each is behind a switch in `runOps` that is off by default; with all switches off the projections match f53216b3 exactly.

| File | md5 | Role |
|:--|:--|:--|
| `AcadianGY.R` | b137017bd29697712dff17a5423e9026 | the model, 12.5.1 plus the proposed 14.3 switches |
| `customRun_fvsRunAcadian.R` | 98ac0751e277fd79f213cd8e2e8e35c4 | the FVS runner that calls the model at FVS stop points |

The official USDA build of FVS ships 12.5.0 (md5 3489f6b8cb68507c1530bce429683b55). Version 12.5.1 changes it in four ways. It maps 17 further FVS-NE species codes to the OH or OS attributes and drops a duplicate pin cherry row (PC, kept as PR). The thinning modifiers take basal area removed in percent, which is what the runner passes. Summary values are guarded against NA. The species calibration multipliers are joined into the tree list when it is built. The November 20 revision passes diameter growth to FVS inside bark using FVS-NE bark ratios, fixes taper and dib calculations, keeps ingrowth tree IDs from colliding with FVS tree IDs, and moves the runner's fvsGetTreeAttrs() call to the correct step. The November 21 revision passes stand and run options to the growth, mortality and ingrowth functions as arguments and changes how ingrowth tree IDs are assigned.

Changes to the production model are made on Midgard's fork and copied here when a new production version is released.
