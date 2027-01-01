#!/usr/bin/env Rscript
# sdimax_brms_from_forest_type.R
# Plot tree list -> FIA forest type group -> CEC Level III/II ecoregion -> brms maximum SDI (SDImax) -> relative density.
#
# Method (same code path as the FVS-ACD 14.3/14.4 runs on the SILC plots):
#   1. Forest type from the live trees with the FIA national stocking and decision-tree algorithm (Arner et al. 2001), implemented
#      in fortyp/fia_forest_type.R from the paper's Tables 2, 3, 5 and 6 and Figure 1 (eastern branches). Tree stocking uses the
#      paper's equations, the future-stand rule and the clumpiness limit for a single fixed plot; crown class is not in a plain
#      tree list, so the paper's defaults apply. type_method = "approx" keeps the earlier basal-area-share classifier for
#      comparison. If the plot already has an FIA FORTYPCD, supply it and the classifier is skipped.
#   2. CEC Level III and II ecoregion from the plot point (EPA/CEC North America Level III polygons).
#   3. SDImax = median brms plot-level SDImax of FIA plots in the same ecoregion x type group cell (Chivhenge et al. 2025),
#      using the finest level with at least 30 FIA plots: L3 x type, L2 x type, type, all. The lookup table is a plain csv.
# Units: SDImax is metric stems ha-1 at a 25.4 cm reference diameter. FVS imperial = metric / 2.471054 (stems ac-1 at 10 in).
# Dependencies: data.table, sf. Run: Rscript sdimax_brms_from_forest_type.R trees.csv plots.csv lookup.csv ecoregions.shp out.csv
#   trees.csv : plot, spcd (FIA species code), dbh_in (inches), tpa (stems ac-1 this tree represents; live trees only)
#   plots.csv : plot, lon, lat (WGS84 decimal degrees), optional fortypcd
#   lookup.csv: sdimax_lookup_brms_l3_l2_type.csv (columns l3, grp, n, sdimax, q25, q75, level, l2)
#   ecoregions.shp: EPA Level III ecoregions of North America (fields NA_L3CODE, NA_L2CODE)
suppressPackageStartupMessages({ library(data.table); library(sf) })
SCRIPT_DIR <- tryCatch({ f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]); if (is.na(f)) getwd() else dirname(normalizePath(f)) }, error = function(e) getwd())

## FIA forest type group from FORTYPCD (spruce-fir 120 to 129 kept apart from the 100 white/red/jack pine group)
type_group_of_fortypcd <- function(f) ifelse(f >= 120 & f <= 129, 120L, as.integer(floor(f / 100) * 100))

## Species (FIA SPCD) to indicator group. Unlisted: other_sw (SPCD < 300) or other_hw.
spgrp <- function(spcd) {
  g <- rep(NA_character_, length(spcd))
  g[spcd %in% c(12, 71, 91, 94, 95, 97, 241)] <- "g120"                    # fir, spruces, tamarack, northern white-cedar
  g[spcd %in% c(105, 125, 129, 130, 261)] <- "g100"                        # jack, red, white, Scots pine; hemlock
  g[spcd %in% c(316, 318, 371, 531, 762, 951, 621)] <- "g800"              # red and sugar maple, yellow birch, beech, cherry, basswood, yellow-poplar
  g[spcd %in% c(375, 379, 741, 743, 746)] <- "g900"                        # paper and gray birch, balsam poplar, aspens
  g[(spcd >= 800 & spcd <= 899) | (spcd >= 400 & spcd <= 409)] <- "g500"  # oaks, hickories
  g[spcd %in% c(541, 543, 544, 972, 975, 977, 742, 313, 317)] <- "g700"    # ashes, elms, cottonwood, boxelder, silver maple
  g[is.na(g)] <- ifelse(spcd[is.na(g)] < 300, "other_sw", "other_hw")
  g
}

## Type group of one plot from basal area weights (any proportional weight, here dbh^2 x tpa).
##   softwood share >= 0.5: the larger of spruce-fir (120) and pine-hemlock plus other softwood (100);
##   else pine-hemlock >= 0.25 and oak-hickory >= 0.25: oak-pine (400);
##   else the hardwood group with the largest share among 800 (other hardwoods counted here), 900, 500, 700.
forest_type_group <- function(spcd, ba) {
  g <- spgrp(spcd); s <- tapply(ba, g, sum); s <- s / sum(s); v <- function(k) if (k %in% names(s)) unname(s[k]) else 0
  sw <- v("g120") + v("g100") + v("other_sw")
  if (!is.finite(sw)) return(NA_integer_)
  if (sw >= 0.5) return(if (v("g120") >= v("g100") + v("other_sw")) 120L else 100L)
  if (v("g100") >= 0.25 && v("g500") >= 0.25) return(400L)
  hw <- c(`800` = v("g800") + v("other_hw"), `900` = v("g900"), `500` = v("g500"), `700` = v("g700"))
  as.integer(names(hw)[which.max(hw)])
}

ecoregion_of <- function(lon, lat, eco_shp) {
  e <- if (inherits(eco_shp, "sf")) eco_shp else st_read(eco_shp, quiet = TRUE)
  suppressMessages(sf_use_s2(FALSE)); e <- st_make_valid(st_transform(e[, c("NA_L3CODE", "NA_L2CODE")], 4326))
  p <- st_as_sf(data.table(i = seq_along(lon), lon = lon, lat = lat), coords = c("lon", "lat"), crs = 4326)
  j <- suppressMessages(st_join(p, e, join = st_intersects, left = TRUE)); j <- j[!duplicated(j$i), ]
  data.table(l3 = as.character(j$NA_L3CODE), l2 = as.character(j$NA_L2CODE))
}

## Finest lookup level with at least min_n FIA plots: L3 x type, L2 x type, type, all.
sdimax_estimate <- function(grp, l3, l2, lookup, min_n = 30L) {
  L <- lookup[n >= min_n]
  out <- data.table(grp = as.integer(grp), l3 = l3, l2 = l2, sdimax = NA_real_, q25 = NA_real_, q75 = NA_real_, n = NA_integer_, level = NA_character_)
  fill <- function(d, by, lev) { i <- out[is.na(sdimax), which = TRUE]; if (!length(i)) return(invisible())
    m <- d[out[i], on = by, .(sdimax = x.sdimax, q25 = x.q25, q75 = x.q75, n = x.n)]
    k <- !is.na(m$sdimax); out[i[k], `:=`(sdimax = m$sdimax[k], q25 = m$q25[k], q75 = m$q75[k], n = m$n[k], level = lev)] }
  fill(L[level == "L3 x type", .(l3, grp, sdimax, q25, q75, n)], c("l3", "grp"), "L3 x type")
  fill(L[level == "L2 x type", .(l2, grp, sdimax, q25, q75, n)], c("l2", "grp"), "L2 x type")
  fill(L[level == "type", .(grp, sdimax, q25, q75, n)], "grp", "type")
  a <- lookup[level == "all"]; out[is.na(sdimax), `:=`(sdimax = a$sdimax, q25 = a$q25, q75 = a$q75, n = a$n, level = "all")]
  out[]
}

## FVS passes SDImax in imperial units; the value used in the FVS-ACD runs is this round trip.
fvs_roundtrip <- function(v) round(round(v / 2.471054, 1) * 2.471054, 1)

## type_method "fia": forest type by the Arner et al. (2001) stocking and decision-tree algorithm (fortyp/fia_forest_type.R).
## type_method "approx": the earlier basal-area-share classifier (kept for comparison; 78.7 to 81.6% agreement with FIA type groups).
plot_sdimax <- function(trees, plots, lookup, eco_shp, min_n = 30L, min_dbh_cm = 1, type_method = c("fia", "approx"), fia_variant = "paper") {
  type_method <- match.arg(type_method)
  t <- copy(trees)[is.finite(dbh_in) & dbh_in * 2.54 >= min_dbh_cm]
  t[, `:=`(ba = dbh_in^2 * tpa, sdi_m = tpa * 2.471054 * (dbh_in / 10)^1.605)]          # Reineke summation, metric
  g <- t[, .(grp_approx = forest_type_group(spcd, ba), sdi_metric = sum(sdi_m)), by = plot]
  if (type_method == "fia") {
    FT_DIR <<- file.path(getOption("sdimax_dir", SCRIPT_DIR), "fortyp")
    options(fia_ft_variant = fia_variant); source(file.path(FT_DIR, "fia_forest_type.R"))
    ft <- as.data.table(fia_forest_type(as.data.frame(t[, .(plot, spcd, dbh_in, tpa)]), nsub = 1L))
    g <- merge(g, ft[, .(plot, fortypcd_algo = fortypcd, total_stocking)], by = "plot")
    g[, grp_algo := type_group_of_fortypcd(fortypcd_algo)]
  } else g[, grp_algo := grp_approx]
  p <- merge(plots, g, by = "plot", all.x = TRUE)
  p[, grp := if ("fortypcd" %in% names(p)) fifelse(is.finite(fortypcd), type_group_of_fortypcd(fortypcd), grp_algo) else grp_algo]
  p[, c("l3", "l2") := ecoregion_of(lon, lat, eco_shp)]
  e <- sdimax_estimate(p$grp, p$l3, p$l2, lookup, min_n)
  p[, `:=`(sdimax_metric = e$sdimax, sdimax_q25 = e$q25, sdimax_q75 = e$q75, n_fia_cell = e$n, level = e$level)]
  p[, `:=`(sdimax_imperial = sdimax_metric / 2.471054, sdimax_fvs = fvs_roundtrip(sdimax_metric), rd = sdi_metric / sdimax_metric)]
  p[, .(plot, grp, l3, l2, sdimax_metric, sdimax_imperial, sdimax_fvs, sdimax_q25, sdimax_q75, n_fia_cell, level, sdi_metric, rd)][]
}

if (sys.nframe() == 0L) {
  a <- commandArgs(TRUE); if (length(a) != 5) stop("usage: Rscript sdimax_brms_from_forest_type.R trees.csv plots.csv lookup.csv ecoregions.shp out.csv")
  trees <- fread(a[1]); plots <- fread(a[2]); lk <- fread(a[3], colClasses = list(character = c("l3", "l2")))
  stopifnot(all(c("plot", "spcd", "dbh_in", "tpa") %in% names(trees)), all(c("plot", "lon", "lat") %in% names(plots)))
  res <- plot_sdimax(trees, plots, lk, a[4]); fwrite(res, a[5])
  cat("plots:", nrow(res), "\nlevel used:\n"); print(table(res$level)); cat("type group:\n"); print(table(res$grp, useNA = "ifany"))
  cat("SDImax metric quantiles:\n"); print(round(quantile(res$sdimax_metric, c(0, .25, .5, .75, 1), na.rm = TRUE), 1))
}
