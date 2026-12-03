# merch_asg.R
# Sawlog / pulpwood / cull merchandizing, ported from Ryan Smith's
# inventoryfunctions::Merchandize.ASG + MerchDiam (rdrr.io), driven by Aaron's
# Kozak taper (kozak_taper.R). Outside-bark volumes, 1 ft (0.3048 m) merch stump.
#
# AGS/UGS is only partially recorded in the SILC CFI (~36% of live merch trees
# have an FIA tree class; projected trees have none), so sawlog grade is modeled
# in expectation using growing-stock fractions derived from the CFI's graded
# subset (softwood 80% AGS, hardwood 43% AGS; cull 14% SW / 34% HW). Each tree's
# sawlog volume is discounted by its species-group AGS fraction; rotten-cull
# fraction is removed from merch.
#
# NOTE: source("kozak_taper.R") before this file.

STUMP_MERCH <- 0.3048   # 1 ft
STUMP_TOTAL <- 0.10
CORD_FT3    <- 79.0
M3_TO_FT3   <- 35.314667

# ---- Minimum merch diameters (cm) by species (MerchDiam) ------------------
.merchdiam <- function(sp) {
  saw25 <- c("AB","BE","AS","BA","BC","BP","GA","GB","PB","WB","PC","PR","QA",
             "RM","RO","SM","HM","ST","WA","WC","OC","YB","WO")
  saw20 <- c("EH","HE","RP","RN","TA","WP")
  saw127<- c("BF","BS","RS","WS","NS")
  saw <- if (sp %in% saw127) 12.7 else if (sp %in% saw20) 20.32 else if (sp %in% saw25) 25.4 else 1000
  c(saw = saw, pulp = 10.16)
}

# ---- softwood / hardwood group + AGS rates (from CFI graded subset) --------
# AGS (growing-stock / sawlog-grade) probability is now SIZE-dependent, estimated
# directly from the SILC CFI tree-class records (TREECLCD==2) by group x DBH class.
# This replaces the earlier flat group rates with the CFI's own empirical grade.
.SW <- c("BF","BS","RS","WS","NS","EH","JP","RP","RN","TA","WP","WC","OS","OC","HE")
.grp_rates <- function(sp, dbh_cm = NA) {
  sw <- sp %in% .SW
  d_in <- if (is.na(dbh_cm)) 9 else dbh_cm / 2.54
  if (sw) {
    ags <- if (d_in < 8) 0.76 else if (d_in < 12) 0.89 else if (d_in < 16) 0.77 else 0.70
    merch <- 0.86
  } else {
    ags <- if (d_in < 8) 0.41 else if (d_in < 12) 0.45 else if (d_in < 16) 0.50 else 0.35
    merch <- 0.66
  }
  c(ags = ags, merch = merch)
}

# ---- International 1/4-inch board feet for one log (from ASG) --------------
.board_feet <- function(topD_cm, log_m) {
  a<-0.049621; b<-0.00622; cc<-0.185476; d<-0.000259; e<-0.011592; f<-0.04222
  len <- log_m * 3.28084; inches <- 0.3937008
  (a*(len*(inches*topD_cm)^2)) + (b*(len^2*(inches*topD_cm))) - (cc*(len*topD_cm*inches)) +
    (d*len^3) - (e*len^2) + (f*len)
}

# ---- sawlog board feet via 8 ft (2.4384 m) bucking to saw top -------------
.saw_bf_asg <- function(sp_t, dbh_cm, ht_m, saw_d) {
  if (dbh_cm < saw_d) return(0)
  f <- function(x) abs(saw_d - KozakTaper("ob", sp_t, x, dbh_cm, ht_m, 0))
  o <- tryCatch(optimize(f, lower = ht_m*0.25, upper = ht_m + 1, tol = 1e-4)$minimum,
                error = function(e) NA_real_)
  if (is.na(o)) return(0)
  log_len <- o - STUMP_MERCH
  if (log_len < 2.4384) return(0)
  secs <- seq(0, log_len, by = 2.4384)
  last <- (log_len - secs[length(secs)]) + 2.4384
  secs[length(secs)] <- secs[length(secs)-1] + last
  tops <- secs[-1]; lens <- diff(secs)
  bf <- 0
  for (i in seq_along(lens)) {
    htop <- secs[i+1] + STUMP_MERCH
    td <- KozakTaper("ob", sp_t, htop, dbh_cm, ht_m, 0)
    bf <- bf + .board_feet(td, lens[i])
  }
  max(bf, 0)
}

# ---- per-tree expected merchandizing --------------------------------------
# returns named vector: total, merch, saw, pulp, cull (m3, ob) and saw_bf (Intl 1/4)
merch_asg_tree <- function(sp, dbh_cm, ht_m) {
  if (is.na(dbh_cm) || is.na(ht_m) || dbh_cm <= 0 || ht_m <= 1.4)
    return(c(total=0,merch=0,saw=0,pulp=0,cull=0,saw_bf=0))
  sp_t <- to_taper_sp(sp)
  md <- .merchdiam(sp); saw_d <- md["saw"]; pulp_d <- md["pulp"]
  r  <- .grp_rates(sp, dbh_cm); ags <- r["ags"]; pmerch <- r["merch"]
  total <- tryCatch(KozakTreeVol("ob", sp_t, dbh_cm, ht_m, 0, stump=STUMP_TOTAL, topHT=NA, topD=NA),
                    error=function(e) 0)
  merch_full <- tryCatch(KozakTreeVol("ob", sp_t, dbh_cm, ht_m, 0, stump=STUMP_MERCH, topHT=NA, topD=pulp_d),
                    error=function(e) 0)
  if (!is.finite(total)) total <- 0
  if (!is.finite(merch_full)) merch_full <- 0
  asg_saw <- 0; asg_bf <- 0
  if (dbh_cm >= saw_d) {
    asg_saw <- tryCatch(KozakTreeVol("ob", sp_t, dbh_cm, ht_m, 0, stump=STUMP_MERCH, topHT=NA, topD=saw_d),
                        error=function(e) 0)
    if (!is.finite(asg_saw)) asg_saw <- 0
    asg_bf <- .saw_bf_asg(sp_t, dbh_cm, ht_m, saw_d)
  }
  merch_real <- pmerch * merch_full
  saw  <- ags * asg_saw
  saw  <- min(saw, merch_real)
  pulp <- max(merch_real - saw, 0)
  cull <- max(total - merch_real, 0)
  c(total = unname(total), merch = unname(merch_real), saw = unname(saw),
    pulp = unname(pulp), cull = unname(cull), saw_bf = unname(ags * asg_bf))
}

# to_taper_sp comes from merch_cords.R if loaded; define a fallback here
if (!exists("to_taper_sp")) {
  to_taper_sp <- function(sp) {
    m <- c(TA="TL", PC="PR", AS="WA", BA="WA", GA="WA", NC="WC", OS="BF", RN="RP")
    out <- ifelse(sp %in% names(m), m[sp], sp); unname(out)
  }
}
