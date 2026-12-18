# FIA national forest type algorithm, eastern branches, after Arner et al. (2001):
# "National Algorithms for Determining Stocking Class, Stand Size Class, and Forest Type
# for Forest Inventory and Analysis Plots" (13 Feb 2001).
# All coefficients and species assignments are read from the paper's Tables 2, 3 and 6
# (table2_parsed.csv, table3_parsed.csv, table6_parsed.csv, parsed from the paper text).
# Combined groups (Table 5) are encoded below as the strings printed in the paper.
# Western branches (Fig. 1 nodes A, B, N to S and the California test) are not implemented:
# a plot that reaches one returns NA.
#
# Inputs, one row per live tree:
#   plot  plot id; spcd  FIA species code; dbh_in  diameter (in); tpa  trees per acre expansion
#   subp  subplot id (optional, default 1); cclcd  FIA crown class code (optional, 1 to 5)
# Plot-level arguments: nsub = number of subplots in the design (1 for a single fixed plot,
#   4 for the FIA annualized design); lowland and southern flags drive the associate-species rules.

.here <- tryCatch(dirname(normalizePath(sys.frame(1)$ofile)), error = function(e) getwd())
.rd <- function(f) utils::read.csv(file.path(if (exists("FT_DIR")) FT_DIR else .here, f), stringsAsFactors = FALSE)

expand_ids <- function(s) {
  p <- strsplit(gsub("\\s", "", s), ",")[[1]]
  unlist(lapply(p, function(x) if (grepl("-", x)) { ab <- as.integer(strsplit(x, "-")[[1]]); ab[1]:ab[2] } else as.integer(x)), use.names = FALSE)
}

# Table 5, strings as printed (initial type groups). Name = combined group.
T5 <- c(
  softwoods = "1-58,60,62-79,161,162",
  hardwoods = "59,61,81-153,156-160,163,201-210",
  eastern_pines = "41,42,44-54,66", red_white_jack = "41,42,53,66", white_pine_hemlock = "53,66",
  eastern_white_pine = "53", eastern_hemlock = "66", red_pine = "42", jack_pine = "41",
  longleaf_slash = "46,48", longleaf = "48", slash = "46",
  loblolly_shortleaf = "44,45,47,49-52,54", loblolly = "52", shortleaf = "45", virginia = "54", sand = "44",
  table_mountain = "49", pond = "51", pitch = "50", spruce_pine = "47",
  pinyon_juniper = "38,63,64,161,162", eastern_redcedar = "64",
  eastern_spruce_fir = "16,17,55,58,60,65", upland_spruce_fir = "16,55,58", bf_rs = "55,58",
  balsam_fir = "55", red_spruce = "58", white_spruce = "16",
  lowland_spruce_fir = "17,60,65", black_spruce = "17", tamarack = "65", nwcedar = "60",
  exotic_softwoods = "70,71,72", scotch_pine = "71", other_exotic_sw = "70",
  oak_pine = "41,42,44-54,64",
  oak_hickory = "81-86,88,89,92,93,101,108,110,120,122,202,206,207",
  white_oak = "81", bur_oak = "83", chestnut_oak = "84", n_red_oak = "85", scarlet_oak = "82",
  yellow_poplar = "110", black_walnut = "108", black_locust = "122", red_maple = "95",
  post_blackjack = "86,206", chestnut_black_scarlet = "82,84,120", wo_ro_hickory = "81,85,92,94,120,207",
  yp_wo_ro = "81,85,110", southern_scrub = "89,203,206", sweetgum_yp = "109,110", sassafras_persimmon = "93",
  mixed_upland_hw = "83,88,94,101,106,108,113,122,125,201,202,203,204",
  oak_gum_cypress = "59,61,87,90,111,112,114,127,128,143",
  swamp_chestnut_cherrybark = "87", sweetgum_nuttall_willow = "109,125,143,201,203,204",
  cypress_tupelo = "61,112", overcup_water_hickory = "90,128", atlantic_white_cedar = "59",
  sweetbay_tupelo_rm = "95,111,113,114,127",
  elm_ash_cottonwood = "91,97,100,104,115,116,118,123,129,135,137,208",
  cottonwood = "118,137", willow = "123", river_birch_sycamore = "108,116,123,129",
  sycamore_pecan_elm = "91,94,109,116", black_ash_elm_maple = "104", silver_maple_am_elm = "94,97",
  sugarberry_elm_green_ash = "94,100,105,115,208,209", cottonwood_willow = "118,123,130,131,137", oregon_ash = "135",
  maple_beech_birch = "66,96,98,107,110,122,124", black_cherry = "121", cherry_ash_yp = "103,110,121",
  hard_maple_basswood = "96,124", elm_ash_locust = "94,105,122",
  maple_beech_yellow_birch = "66,94,95,96,98,102,105,107,108",
  aspen_birch = "99,117,119", aspen = "119", balsam_poplar = "117", paper_birch = "99",
  alder_maple = "130,131", western_oaks = "134,138,139,140,142,158,163,210", tanoak_laurel = "133,136,141",
  other_west_hw = "132,156,157,159,160", tropical_hw = "147,149", exotic_hw = "144,145,146,148"
)
G5 <- lapply(T5, expand_ids)

.t2 <- .rd("table2_parsed.csv"); .t3 <- .rd("table3_parsed.csv"); .t6 <- .rd("table6_parsed.csv")
.b0 <- setNames(.t2$b0, .t2$eq); .b1 <- setNames(.t2$b1, .t2$eq)

# Stocking per tree, steps 1 to 6 for one plot (one condition covering the plot, p = 1, q = 1).
fia_tree_stocking <- function(d, nsub = 1L) {
  n <- nrow(d); if (n == 0) return(numeric(0))
  m <- match(d$spcd, .t3$spcd)
  eq <- .t3$eq[m]; ig <- .t3$init_grp[m]
  un <- is.na(eq)                                    # unassigned species: Northeast Decision Model fallback
  eq[un] <- ifelse(d$spcd[un] < 300, 4L, 25L)         # jack pine (softwood), red maple (hardwood) equation
  b0 <- .b0[as.character(eq)]; b1 <- .b1[as.character(eq)]
  dbh <- ifelse(d$dbh_in < 1, 0.1, d$dbh_in)
  sub <- if (is.null(d$subp)) rep(1L, n) else d$subp
  I_l <- 100 / nsub; U <- 120 / nsub
  s1 <- b0 * dbh^b1 * d$tpa                           # step 1
  big <- dbh >= 5; sap <- dbh >= 1 & dbh < 5; sdl <- dbh < 1
  # step 2: crown competition factor
  G_l <- tapply(s1 * big, sub, sum)                   # pre-CF 5+ stocking by subplot (step 2A iii)
  cf <- rep(NA_real_, n)
  if (!is.null(d$cclcd)) cf[!is.na(d$cclcd)] <- c(`1` = 1, `2` = 1, `3` = 1, `4` = 0.5, `5` = 0.1)[as.character(d$cclcd[!is.na(d$cclcd)])]
  cf[is.na(cf) & big] <- 1
  need <- is.na(cf)
  if (any(need)) {
    dmax <- tapply(ifelse(!big, dbh, 0), sub, max)
    Dm <- ifelse(G_l[as.character(sub)] >= 0.1 * I_l, 5, dmax[as.character(sub)])
    cf[need] <- (dbh / Dm)[need]
  }
  s2 <- s1 * cf
  # step 3: future-stand test on the condition (more than 4 subplots not handled; the design here is 1 or 4)
  Gc <- sum(s1 * big)
  if (Gc < 0.2 * 100) {
    sf <- b0 * 5^b1 * d$tpa * cf
    s2[!big] <- sf[!big]
  }
  # step 5: clumpiness and remainder limits, by subplot
  s5 <- s2
  for (l in unique(sub)) {
    k <- sub == l
    Gl <- sum(s2[k & big]); Al <- sum(s2[k & sap]); El <- sum(s2[k & sdl])
    UA <- max(U - Gl, 0); UE <- max(UA - Al, 0)
    PR5 <- if (Gl > 0) min(U / Gl, 1) else 1
    PRA <- if (Al > 0) min(UA / Al, 1) else 1
    PRE <- if (El > 0) min(UE / El, 1) else 1
    pr <- ifelse(big[k], PR5, ifelse(sap[k], PRA, PRE))
    z <- ifelse(pr == 0 & !big[k], 1e-4, 0)
    s5[k] <- s2[k] * pr + z
  }
  attr(s5, "init_grp") <- ig
  s5                                                  # step 6: p = 1, so s / p = s
}

fia_type_from_stocking <- function(S, total, lowland = FALSE, southern = FALSE) {
  gs <- function(ids) sum(S[as.character(ids)], na.rm = TRUE)
  g <- function(nm) gs(G5[[nm]])
  pick <- function(vals) names(vals)[which.max(vals)]     # first maximum wins ties
  if (total < 10) return(999L)                            # nonstocked
  sw <- g("softwoods"); hw <- g("hardwoods")
  if (!(hw > sw)) {
    B <- c(true_firs_spruce = NA, sitka = NA, redwoods = NA, dflwwp = NA, other_west = NA,
           eastern_pines = g("eastern_pines"), eastern_spruce_fir = g("eastern_spruce_fir"),
           pinyon_juniper = g("pinyon_juniper"), exotic_softwoods = g("exotic_softwoods"))
    B[1:5] <- c(gs(c(1:5,7,9,14,15,28,34,35)), gs(c(11,18,34)), gs(c(31,32,33)), gs(c(8,10,11,13,23,24,26,27,30,31,36)), gs(c(6,12,19,20,21,22,25,29,40)))
    w <- pick(B)
    if (w == "eastern_pines") {
      C <- c(rwj = g("red_white_jack"), ll = g("longleaf_slash"), ls = g("loblolly_shortleaf")); cw <- pick(C)
      if (cw == "rwj") {
        wph <- g("white_pine_hemlock"); ewp <- g("eastern_white_pine"); hem <- g("eastern_hemlock")
        if (wph >= 0.5 * total && ewp >= 0.05 * total && ewp < 0.5 * total && hem >= 0.05 * total && hem < 0.5 * total) return(104L)
        D <- c(wph = wph, red = g("red_pine"), jack = g("jack_pine")); dw <- pick(D)
        if (dw == "wph") return(if (ewp >= hem) 103L else 105L)
        return(if (dw == "red") 102L else 101L)
      }
      if (cw == "ll") return(if (g("longleaf") >= g("slash")) 141L else 142L)
      L <- c(`161` = g("loblolly"), `162` = g("shortleaf"), `163` = g("virginia"), `164` = g("sand"),
             `165` = g("table_mountain"), `166` = g("pond"), `167` = g("pitch"), `168` = g("spruce_pine"))
      return(as.integer(pick(L)))
    }
    if (w == "eastern_spruce_fir") {
      up <- g("upland_spruce_fir"); lo <- g("lowland_spruce_fir")
      if (up >= lo) {
        bf <- g("balsam_fir"); rs <- g("red_spruce")
        if (g("bf_rs") >= 0.5 * total && bf >= 0.05 * total && bf < 0.5 * total && rs >= 0.05 * total && rs < 0.5 * total) return(124L)
        D <- c(bfrs = g("bf_rs"), ws = g("white_spruce")); dw <- pick(D)
        if (dw == "ws") return(122L)
        return(if (bf >= rs) 121L else 123L)
      }
      L <- c(`125` = g("black_spruce"), `126` = g("tamarack"), `127` = g("nwcedar"))
      return(as.integer(pick(L)))
    }
    if (w == "pinyon_juniper") return(if (g("eastern_redcedar") > 0) 181L else NA_integer_)
    if (w == "exotic_softwoods") return(if (g("scotch_pine") >= g("other_exotic_sw")) 381L else 383L)
    return(NA_integer_)                                   # western softwood branch, not implemented
  }
  # hardwoods predominate: H
  op <- g("oak_pine")
  if (op >= 0.25 * total) {
    P <- c(`402` = g("eastern_redcedar"), `404` = g("shortleaf"), `401` = g("eastern_white_pine"), `403` = g("longleaf"),
           `405` = g("virginia"), `406` = g("loblolly"), `407` = g("slash"), `409` = g("jack_pine"),
           `409` = g("red_pine"), `409` = g("sand"), `409` = g("spruce_pine"), `409` = g("table_mountain"),
           `409` = g("pitch"), `409` = g("pond"))
    return(as.integer(names(P)[which.max(P)]))
  }
  # T: associate species additions (stocking by initial group, S)
  s <- function(ids) gs(ids)
  bonus <- c(OH = 0, OGC = 0, EAC = 0, MBB = 0); bPBO <- 0; bCHO <- 0; bBA <- 0
  ULH <- c(95, 103, 105); ULO <- c(125, 201, 203, 204)
  if (g("post_blackjack") > 0) bPBO <- s(88)
  if (g("chestnut_oak") > 0) bCHO <- s(88)
  if (g("black_ash_elm_maple") > 0) bBA <- s(c(94, 95, 97, 103, 118))
  OH <- g("oak_hickory"); MBB <- g("maple_beech_birch"); EAC <- g("elm_ash_cottonwood"); OGC <- g("oak_gum_cypress")
  if (!lowland) {
    OH <- OH + s(c(109, ULO, 94, 209, 106, 113))
    if (southern) OH <- OH + s(c(ULH, 102, 121))
    else if ((getOption("fia_ft_variant", "paper") == "paper" && g("red_maple") >= 0.5 * total) || (s(c(ULH, 102, 121)) < 0.5 * total && OH > 0.05 * total)) OH <- OH + s(c(ULH, 102, 121))
    else {
      MBB <- MBB + s(c(ULH, 121, 102, 94))
      if (MBB > 0.05 * total && s(c(85, 110, 108)) < 0.5 * total) MBB <- MBB + s(c(85, 110, 108))
    }
  } else {
    OGC <- OGC + s(ULO)
    if (OGC > 0) OGC <- OGC + s(c(ULH, 109, 94, 102, 106, 113, 205))
    EAC <- EAC + s(c(94, 209))
    if (EAC > 0) EAC <- EAC + s(c(ULH, 109, 108))
    else if (!(OGC > 0)) { if (OH > MBB) OH <- OH + s(c(ULH, 121, 102)) else MBB <- MBB + s(c(ULH, 121, 102)) }
  }
  AB <- g("aspen_birch")
  Bh <- c(MBB = MBB, EAC = EAC, OH = OH, OGC = OGC, AB = AB, alder = g("alder_maple"), woaks = g("western_oaks"),
          tanoak = g("tanoak_laurel"), ow = g("other_west_hw"), trop = g("tropical_hw"), exo = g("exotic_hw"))
  w <- pick(Bh)
  if (w == "MBB") {
    if (g("black_cherry") >= 0.5 * total) return(802L)
    if (g("red_maple") >= 0.5 * total) return(809L)
    C <- c(`803` = g("cherry_ash_yp"), `805` = g("hard_maple_basswood"), `807` = g("elm_ash_locust"), `801` = g("maple_beech_yellow_birch"))
    return(as.integer(pick(C)))
  }
  if (w == "EAC") {
    if (g("cottonwood") >= 0.5 * total) return(703L)
    if (g("willow") >= 0.5 * total) return(704L)
    if (g("red_maple") >= 0.5 * total) return(708L)
    C <- c(`702` = g("river_birch_sycamore"), `705` = g("sycamore_pecan_elm"), `701` = g("black_ash_elm_maple") + bBA,
           `706` = g("sugarberry_elm_green_ash"), `707` = g("silver_maple_am_elm"), `709` = g("cottonwood_willow"), `722` = g("oregon_ash"))
    return(as.integer(pick(C)))
  }
  if (w == "OH") {
    one <- c(`504` = g("white_oak"), `509` = g("bur_oak"), `502` = g("chestnut_oak") + bCHO, `505` = g("n_red_oak"),
             `510` = g("scarlet_oak"), `511` = g("yellow_poplar"), `512` = g("black_walnut"), `513` = g("black_locust"), `519` = g("red_maple"))
    hit <- which(one >= 0.5 * total)
    if (length(hit)) return(as.integer(names(one)[hit[1]]))
    C <- c(`501` = g("post_blackjack") + bPBO, `515` = g("chestnut_black_scarlet"), `503` = g("wo_ro_hickory"),
           `506` = g("yp_wo_ro"), `514` = g("southern_scrub"), `508` = g("sweetgum_yp"), `507` = g("sassafras_persimmon"),
           `520` = g("mixed_upland_hw"))
    if (!any(C[1:7] >= 0.25 * OH)) return(520L)
    return(as.integer(pick(C)))
  }
  if (w == "OGC") {
    if (g("atlantic_white_cedar") >= 0.5 * total) return(606L)
    C <- c(`608` = g("sweetbay_tupelo_rm"), `601` = g("swamp_chestnut_cherrybark"), `602` = g("sweetgum_nuttall_willow"),
           `607` = g("cypress_tupelo"), `605` = g("overcup_water_hickory"))
    return(as.integer(pick(C)))
  }
  if (w == "AB") { C <- c(`901` = g("aspen"), `904` = g("balsam_poplar"), `902` = g("paper_birch")); return(as.integer(pick(C))) }
  NA_integer_                                              # western hardwood branches, not implemented
}

national_group <- function(fortypcd) .t6$nat_grp[match(fortypcd, .t6$local)]

# One row per plot: total stocking, FIA-style forest type code, national type group.
fia_forest_type <- function(trees, nsub = 1L, lowland = FALSE, southern = FALSE) {
  sp <- split(trees, trees$plot)
  out <- lapply(sp, function(d) {
    s <- fia_tree_stocking(d, nsub)
    ig <- attr(s, "init_grp")
    ig[is.na(ig)] <- ifelse(d$spcd[is.na(ig)] >= 300, 153L, NA)
    S <- tapply(s, ig, sum)
    ft <- fia_type_from_stocking(S, sum(s), lowland, southern)
    data.frame(plot = d$plot[1], total_stocking = sum(s), fortypcd = ft, stringsAsFactors = FALSE)
  })
  o <- do.call(rbind, out); o$type_group <- national_group(o$fortypcd); o$type_group[o$fortypcd == 999] <- 999L; rownames(o) <- NULL; o
}
