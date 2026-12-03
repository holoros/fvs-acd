# FFE growth check for the fvsOL Acadian harness (3 December 2026)

Question: does turning on the Fire and Fuels Extension (with Carbon and Fuels reports) change FVS-ACD projections?
Result: no. On eight public Maine FIA plots, 30 years, FFE on and off gave identical summaries and identical tree lists at the R/FVS handoff (stop point 5, cycles 1 and 2). Seeds changed nothing; tripling shifts year 30 basal area by about 1 percent with or without FFE.

Host ifm-kershaw, R 4.5.1, rFVS 2024.7.1, one thread through fbq.
Engine A: official USFS FVS-NE at ForestVegetationSimulator 5315d09 (NVEL submodule 3854807), built with two stock deviations (cmake_minimum_required 4.3 to 3.30, variant selector FVSbc to FVSne); see build_ne.sh.
Engine B: fvs-modern FVSne.so, same results.
Harness: fvsOL customRun_fvsRunAcadian.R and AcadianGY.R (AcadianV12.5.0) from ForestVegetationSimulator-Interface a42ce57, with two logging lines (customRun_fvsRunAcadian_HOOKED.R). No other change.
Stands: eight public Maine FIA plots drawn with a seeded selection; only non-coordinate columns are read (prep_stands.R). No coordinates in any input or output.
Runs: A0 to A5 and FVS-NE controls as laid out in make_keys.R; comparison in compare.R.
Data and outputs are not committed. Zenodo: not applicable (exploratory, not citable).
