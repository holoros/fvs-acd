# Validate fia_forest_type.R against FIA condition FORTYPCD on single-condition ME, NH and VT plots (public FIA tables).
suppressMessages(library(data.table))
FT_DIR <- getwd(); source("fia_forest_type.R"); options(fia_ft_variant = Sys.getenv("FT_VARIANT", "paper"))
source("~/perseus_me/tracks/acd142/tools/sdimax/sdimax_fns.R")   # approximate basal-area-share classifier, for comparison
FIA <- path.expand("~/jobs/rd_subplot_20261101/fia")
TT <- list(); CC <- list()
for (s in c("ME","NH","VT")) {
  P <- fread(file.path(FIA, sprintf("%s_PLOT.csv", s)), select = c("CN","STATECD","UNITCD","COUNTYCD","PLOT","INVYR"))[order(-INVYR)][!duplicated(paste(STATECD, UNITCD, COUNTYCD, PLOT))]
  C <- fread(file.path(FIA, sprintf("%s_COND.csv", s)), select = c("PLT_CN","CONDID","COND_STATUS_CD","CONDPROP_UNADJ","FORTYPCD"))[PLT_CN %in% P$CN]
  one <- C[, .(n = .N, nf = sum(COND_STATUS_CD == 1), pf = sum(CONDPROP_UNADJ[COND_STATUS_CD == 1])), by = PLT_CN][nf == 1 & n == 1 & abs(pf - 1) < 1e-6]
  C <- C[PLT_CN %in% one$PLT_CN & COND_STATUS_CD == 1 & FORTYPCD > 0 & FORTYPCD < 999]
  T <- fread(file.path(FIA, sprintf("%s_TREE.csv", s)), select = c("PLT_CN","SUBP","STATUSCD","SPCD","DIA","TPA_UNADJ","CCLCD"))[STATUSCD == 1 & DIA >= 1 & PLT_CN %in% C$PLT_CN]
  T[, `:=`(plot = PLT_CN, spcd = SPCD, dbh_in = DIA, tpa = TPA_UNADJ, subp = SUBP, cclcd = CCLCD, state = s)]
  C[, state := s]; TT[[s]] <- T; CC[[s]] <- C
}
T <- rbindlist(TT); C <- rbindlist(CC)
cat("plots:", uniqueN(T$plot), " trees:", nrow(T), "\n")
T <- T[plot %in% T[, .N, by = plot][N > 0]$plot]
t0 <- proc.time()
R <- as.data.table(fia_forest_type(as.data.frame(T[, .(plot, spcd, dbh_in, tpa, subp, cclcd)]), nsub = 4L))
cat("fia_forest_type elapsed (s):", round((proc.time() - t0)[3]), "\n")
V <- merge(R, C[, .(plot = PLT_CN, FORTYPCD, state)], by = "plot")
V[, grp_fia := type_group_of_fortypcd(FORTYPCD)]
V[, grp_alg := ifelse(is.na(type_group), -1L, as.integer(type_group))]
A <- T[, .(grp_approx = forest_type_group(spcd, dbh_in^2 * tpa)), by = plot]
V <- merge(V, A, by = "plot")
cat("n plots:", nrow(V), "\n")
cat("Arner algorithm: exact local type agreement", round(mean(V$fortypcd == V$FORTYPCD, na.rm = TRUE), 3),
    " national group agreement", round(mean(V$grp_alg == V$grp_fia), 3), "\n")
cat("Approximate classifier (same plots): group agreement", round(mean(V$grp_approx == V$grp_fia), 3), "\n")
cat("NA type returned:", sum(is.na(V$fortypcd)), "\n")
ag <- V[, .(n = .N, alg = round(mean(grp_alg == grp_fia), 3), approx = round(mean(grp_approx == grp_fia), 3)), by = grp_fia][order(grp_fia)]
print(ag)
cm <- dcast(V[, .N, by = .(grp_fia, grp_alg)], grp_fia ~ grp_alg, value.var = "N", fill = 0); print(cm)
tag <- Sys.getenv("FT_VARIANT", "paper"); fwrite(ag, sprintf("validation_agreement_by_group_%s.csv", tag)); fwrite(cm, sprintf("validation_confusion_%s.csv", tag))
top <- V[fortypcd != FORTYPCD, .N, by = .(FORTYPCD, fortypcd)][order(-N)][1:15]; print(top)
cat("done\n")
