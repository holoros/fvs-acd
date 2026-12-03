# usage: Rscript make_keys.R <outdir>   builds run directories with one key file per stand for every run in the plan
args <- commandArgs(TRUE); base <- args[1]
stands <- readLines("data/stand_ids.txt")   # ME01..ME08 (public FIA), last = example stand (skipped if bareground)
stands <- stands[grepl("^ME", stands)]
kw <- function(name, ...) { f <- c(...); sprintf("%-10s%s", name, paste(sprintf("%10s", f), collapse="")) }
ffe_on  <- c("FMIn","FuelOut","FuelRept","SnagSum","CarbRept","CarbCalc           0         0","MortRept","End")
ffe_bare <- c("FMIn","End")
runs <- list(
 A0=list(ffe="none",seed=55329,notriple=FALSE), A1=list(ffe="on",seed=55329,notriple=FALSE),
 A2=list(ffe="bare",seed=55329,notriple=FALSE), A3=list(ffe="none",seed=55329,notriple=TRUE),
 A4=list(ffe="on",seed=55329,notriple=TRUE),
 A5s1=list(ffe="on",seed=11111,notriple=FALSE), A5s2=list(ffe="on",seed=22223,notriple=FALSE),
 A5s3=list(ffe="on",seed=33337,notriple=FALSE), A5s4=list(ffe="on",seed=44441,notriple=FALSE),
 A5s5=list(ffe="on",seed=66667,notriple=FALSE),
 NE0=list(ffe="none",seed=55329,notriple=FALSE,ne=TRUE), NE1=list(ffe="on",seed=55329,notriple=FALSE,ne=TRUE))
for (rn in names(runs)) { r <- runs[[rn]]; d <- file.path(base, rn); dir.create(d, recursive=TRUE, showWarnings=FALSE)
  file.copy("data/FVS_Data.db", file.path(d,"FVS_Data.db"), overwrite=TRUE)
  for (s in stands) {
    k <- c("StdIdent", s, "Database","DSNIn","FVS_Data.db","StandSQL",
      sprintf("SELECT * FROM FVS_StandInit WHERE Stand_ID = '%s'", s),"EndSQL","TreeSQL",
      sprintf("SELECT * FROM FVS_TreeInit WHERE Stand_ID = '%s'", s),"EndSQL",
      "DSNOut", paste0(s,"_out.db"), "Summary            2","TreeLiDB           2","End",
      kw("TimeInt",0,5), kw("NumCycle",6), kw("RanNSeed", r$seed))
    if (r$notriple) k <- c(k, "NoTriple")
    k <- c(k, if (r$ffe=="on") ffe_on else if (r$ffe=="bare") ffe_bare, "Process")
    writeLines(k, file.path(d, paste0(s,".key"))) } }
cat("keys written for", length(runs), "runs x", length(stands), "stands\n")
