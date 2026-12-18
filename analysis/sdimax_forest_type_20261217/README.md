# Forest type group to brms maximum SDI to relative density

`sdimax_brms_from_forest_type.R` takes a plot tree list and plot coordinates and returns, per plot, the FIA forest type group, the CEC Level III and II ecoregion, the brms SDImax, and relative density (RD). The same code path, with `type_method = "approx"`, supplied SDImax to the FVS-ACD 14.3 and 14.4 runs on the Seven Islands CFI plots; the default `"fia"` method is new.

## Steps

1. Forest type. `fortyp/fia_forest_type.R` implements the FIA national algorithm of Arner et al. (2001), "National Algorithms for Determining Stocking Class, Stand Size Class, and Forest Type for Forest Inventory and Analysis Plots". Each tree gets a stocking value from the paper's equations (Table 2 coefficients, Table 3 species assignment), crown class factors (Table 4, paper defaults when crown class is absent), the future-stand rule for seedlings and saplings, and the clumpiness limit. Stocking is summed by initial type group, then by combined group (Table 5), and the Figure 1 decision tree gives the local forest type, which maps to the national type group (Table 6). Only the eastern branches are implemented; a plot that reaches a western branch returns NA. The coefficients and species tables are parsed from the paper text (`table2_parsed.csv`, `table3_parsed.csv`, `table6_parsed.csv`), and `check_table5.py` confirms every Table 5 group string against the paper text. A plot with an FIA FORTYPCD can supply it in `plots.csv` and skips the classifier. `type_method = "approx"` keeps the earlier basal area share classifier for comparison.
2. Ecoregion. Point-in-polygon on the EPA Level III North America layer gives NA_L3CODE and NA_L2CODE.
3. SDImax. The lookup holds the median brms plot-level SDImax of FIA plots by ecoregion and type group (13 northeastern and Lake States). Each plot gets the finest cell with at least 30 FIA plots: L3 by type, then L2 by type, then type, then all plots.
4. RD. Reineke summation SDI of the live trees (exponent 1.605, 25.4 cm reference diameter) divided by SDImax.

## Units

SDImax is metric stems ha⁻¹ at 25.4 cm. FVS imperial is metric divided by 2.471054 (stems ac⁻¹ at 10 in). `sdimax_fvs` is the value passed to FVS-ACD, `round(round(v / 2.471054, 1) * 2.471054, 1)`.

## Inputs and run

`fortyp/` must sit beside the script. `trees.csv` has plot, spcd (FIA species code), dbh_in, tpa (live trees, stems ac⁻¹ each record represents). `plots.csv` has plot, lon, lat (WGS84), optional fortypcd. Trees under 1 cm are dropped.

```
Rscript sdimax_brms_from_forest_type.R trees.csv plots.csv sdimax_lookup_brms_l3_l2_type.csv NA_Eco_L3.shp out.csv
```

Requires R with data.table and sf. The ecoregion polygons are the public EPA Level III North America download (fields NA_L3CODE, NA_L2CODE).

## Forest type check against FIA

`fortyp/validate_fia.R` runs the algorithm on public FIA tables for 6,766 single-condition forested plots in Maine, New Hampshire and Vermont (latest measurement, four subplots, FIA crown class) and compares with the FORTYPCD in the COND table.

| Method | Exact local type | National type group |
|---|---|---|
| Arner et al. 2001, Figure 1 as drawn (default) | 69.3% | 81.2% |
| Same, with the red maple 50% trigger dropped (`fia_variant = "drop_rm50"`) | 73.0% | 85.0% |
| Earlier basal area share classifier | not applicable | 81.6% |

Group agreement for the default, by FIA group: white-red-jack pine 84%, spruce-fir 90.5%, oak-pine 79%, oak-hickory 91%, elm-ash-cottonwood 19%, maple-beech-birch 78%, aspen-birch 75%. The basal area share classifier gives 92, 96, 12, 45, 23, 84 and 58% on the same plots. The algorithm is much better for oak-pine, oak-hickory and aspen-birch and a little worse for pine-hemlock, spruce-fir and maple-beech-birch. Per group tables are in `validation_agreement_by_group_paper.csv` and `validation_confusion_paper.csv`.

Main disagreements with FIA: FIA types red maple dominated stands as red maple-upland (809), while Figure 1 as drawn sends stands with red maple at 50% or more of stocking through oak-hickory to red maple-oak (519); FIA calls some red spruce-balsam fir stands (124) red spruce (123); and mixedwood stands near the softwood and hardwood boundary split differently. The `drop_rm50` switch shows the effect of the first. It is a modification of the published figure, so it is off by default.

## Limits to know before comparing numbers

The public FORTYPCD is FIA's own algorithm output with condition mapping, crown class, a full four subplot design and, for conditions under 25% of a plot, field crew calls, so exact agreement is not expected. For a plain tree list the code uses one fixed plot (`nsub = 1`), the paper's crown class defaults, no seedlings, an upland non southern site (arguments `lowland` and `southern` change the associate species rules), and species outside Table 3 take the jack pine (softwood) or red maple (hardwood) equation as in the Northeast Decision Model.

The lookup is a cell median, so within-cell plot variation is not carried. The q25 and q75 columns give the interquartile range of the FIA plots in the cell.

Tree lists that use local species codes need a map to FIA SPCD first (for example BF 12, RS 97, SM 318, YB 371, RM 316, WC and CE 241, AB 531).

The lookup csv (`sdimax_lookup_brms_l3_l2_type.csv`, 307 rows) is derived from the brms SDImax predictions of Emmerson Chivhenge and is not included in this repository; request it from Aaron Weiskittel. Lookup source: brms SDImax of Chivhenge et al. (2025), median by cell. Method code and lookup build: tracks/acd142/tools/sdimax in the perseus_me repository.
