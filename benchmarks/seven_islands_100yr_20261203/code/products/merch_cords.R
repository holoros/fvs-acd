# merch_cords.R
# Taper-based merchantable cord volume using Aaron Weiskittel's Kozak taper
# (kozak_taper.R: KozakTaper / DOBtoDIB / smalians / KozakTreeVol).
# Ports the merchantable-volume intent of McTague's SAS merchandizing program
# to R: integrate inside-bark stem volume from a stump to a pulp top diameter,
# convert to cords. Cords are the Seven Islands metric of interest.
#
# Merch spec (documented, applied identically to observed and all model trees):
#   stump height      = 0.30 m  (~1 ft)
#   pulp top (DOB)     = 10.16 cm (4 in) small-end
#   solid wood / cord  = 79 ft^3   (Maine convention used across the pipeline)
# cords_per_tree = KozakTreeVol(ib) [m3] * 35.3147 ft3/m3 / 79 ft3/cord
# NOTE: source("kozak_taper.R") before sourcing this file.

STUMP_M    <- 0.30
TOP_DOB_CM <- 10.16
CORD_FT3   <- 79.0
M3_TO_FT3  <- 35.314667

# AGY/FIA species code -> taper species code (taper falls back to OH otherwise)
to_taper_sp <- function(sp) {
  m <- c(TA = "TL", PC = "PR", AS = "WA", BA = "WA", GA = "WA",
         NC = "WC", OS = "BF", RN = "RP")
  out <- ifelse(sp %in% names(m), m[sp], sp)
  unname(out)
}

# merch cords for a single tree (returns cords of solid wood for one stem)
cords_one <- function(sp, dbh_cm, ht_m) {
  if (is.na(dbh_cm) || is.na(ht_m) || dbh_cm <= 0 || ht_m <= 1.4) return(0)
  v_m3 <- tryCatch(
    KozakTreeVol(Bark = "ib", SPP = to_taper_sp(sp), DBH = dbh_cm, HT = ht_m,
                 Planted = 0, stump = STUMP_M, topHT = NA, topD = TOP_DOB_CM),
    error = function(e) 0)
  if (!is.finite(v_m3) || v_m3 <= 0) return(0)
  v_m3 * M3_TO_FT3 / CORD_FT3
}

# merch cords per acre for a tree list
# df columns required: sp, dbh_cm, ht_m, expf_ac
cords_per_ac <- function(df) {
  if (nrow(df) == 0) return(0)
  cpt <- mapply(cords_one, df$sp, df$dbh_cm, df$ht_m)
  sum(cpt * df$expf_ac, na.rm = TRUE)
}
