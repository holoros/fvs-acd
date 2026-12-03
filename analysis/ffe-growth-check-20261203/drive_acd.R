# usage: Rscript drive_acd.R <run_dir> <engine_dir> <engine_name>
# Official fvsOL Acadian harness (customRun_fvsRunAcadian.R + AcadianGY.R from Interface a42ce57, with logging hooks only).
args <- commandArgs(TRUE); rd <- normalizePath(args[1]); eng <- args[2]; pgm <- args[3]
job <- dirname(dirname(rd)); 
.libPaths(c("~/Rlib", .libPaths()))
suppressMessages({library(rFVS); library(dplyr); library(purrr)})
ext <- Sys.glob(file.path(job,"iface/Forest*/fvsOL/inst/extdata"))[1]
setwd(rd)
file.copy(file.path(ext,"AcadianGY.R"), "AcadianGY.R", overwrite=TRUE)
src <- file.path(job,"customRun_fvsRunAcadian_HOOKED.R")
stands <- sub("\\.key$","",list.files(".", pattern="^ME[0-9]+\\.key$"))
HOOK_PRE <- list(); HOOK_POST <- list()
ok <- character(0)
for (s in stands) {
  fvsLoad(pgm, bin=eng)
  fvsSetCmdLine(paste0("--keywordfile=", s, ".key"))
  source(src, local=FALSE)
  HOOK_PRE <- list(); HOOK_POST <- list()
  rtn <- try(fvsRunAcadian(runOps=NULL, logfile=paste0(s,".acd.log"), autoload.model=TRUE), silent=TRUE)
  if (inherits(rtn,"try-error")) { cat("FAIL", s, as.character(rtn), "\n") ; next }
  saveRDS(list(pre=HOOK_PRE, post=HOOK_POST), paste0(s,"_hook.rds")); ok <- c(ok, s)
}
cat("stands ok:", paste(ok, collapse=","), "\n"); cat("done\n")
