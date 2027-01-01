# RUN.md: SDImax from FIA forest type (exploratory)

Date: 2026-12-17. Host: ifm-kershaw (firebreather). R 4.5.1; data.table 1.18.6.1, sf 1.1.4 (GEOS activation per the firebreather skill). Seed: none, the code is deterministic.

Inputs and md5 of code: sdimax_brms_from_forest_type.R ec7bcc7193742a1e69d5969a15b28928; fortyp/fia_forest_type.R 9c9c8fdd3c24bfd01a759e7c3e3068e2; README source 08de5f22e35dd3dff330b1136787157d (this repository's README differs by three edited sentences). Lookup csv (not in this repository) 04a928435ff6ce78fbaa41c550a29a1a. Validation data: public FIA tables for Maine, New Hampshire and Vermont (6,766 single-condition forested plots, FORTYPCD from COND).

Wall time: forest type algorithm about 80 s for the 6,766 validation plots on one core.

Outputs: fortyp/validation_*.csv (aggregate agreement with public FORTYPCD).

Not in this repository: Seven Islands data, plot coordinates, plot-level SDImax or relative density, the brms lookup, and the scripts that read Seven Islands files.

Zenodo: not applicable, exploratory. Parsed Table 2, 3 and 6 coefficients are transcribed from Arner et al. (2001), checked in check_table5.py (Table 5 strings) and by spot checks.
