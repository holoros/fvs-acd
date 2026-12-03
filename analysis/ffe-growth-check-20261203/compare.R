# usage: Rscript compare.R <runs_dir> <out_dir>
args <- commandArgs(TRUE); rd <- args[1]; od <- args[2]; dir.create(od, showWarnings=FALSE, recursive=TRUE)
.libPaths(c("~/Rlib", .libPaths())); suppressMessages({library(DBI);library(RSQLite)})
runs <- c("A0","A1","A2","A3","A4","A5s1","A5s2","A5s3","A5s4","A5s5","NE0","NE1")
runs <- runs[dir.exists(file.path(rd, runs))]
# ---- 1. summary metrics from FVS_Summary2
sm <- do.call(rbind, lapply(runs, function(r) { f <- file.path(rd,r,"FVSOut.db"); if(!file.exists(f)) return(NULL)
  con <- dbConnect(SQLite(), f, flags=SQLITE_RO); on.exit(dbDisconnect(con))
  d <- dbGetQuery(con, "select StandID, Year, Tpa, BA, QMD, TopHt, TCuFt, MCuFt from FVS_Summary2"); d$run <- r; d }))
sm <- sm[!duplicated(sm[,c("run","StandID","Year")]),]
sm$yr <- ave(sm$Year, sm$run, sm$StandID, FUN=function(x) x-min(x))
write.csv(sm, file.path(od,"summary_by_run_stand_cycle.csv"), row.names=FALSE)
mets <- c("Tpa","BA","QMD","TopHt","TCuFt","MCuFt")
pct <- function(a,b,yr=30) { x <- sm[sm$yr==yr & sm$run==a,]; y <- sm[sm$yr==yr & sm$run==b,]; m <- merge(x,y,by="StandID",suffixes=c(".a",".b"))
  sapply(mets, function(v) mean(100*(m[[paste0(v,".a")]]-m[[paste0(v,".b")]])/m[[paste0(v,".b")]], na.rm=TRUE)) }
pairs <- list(c("A1","A0"),c("A2","A0"),c("A4","A3"),c("A3","A0"),c("NE1","NE0"))
pt <- do.call(rbind, lapply(pairs, function(p) if(all(p %in% runs)) data.frame(a=p[1],b=p[2],t(round(pct(p[1],p[2]),3))) ))
write.csv(pt, file.path(od,"pct_diff_year30.csv"), row.names=FALSE); print(pt)
# seed noise: A1-config runs with five different seeds (A1 is seed 55329 and the A5s1..5 are the same config)
seedruns <- intersect(c("A1","A5s1","A5s2","A5s3","A5s4","A5s5"), runs)
sn <- do.call(rbind, lapply(mets, function(v) { x <- sapply(seedruns, function(r) { d <- sm[sm$yr==30 & sm$run==r,]; mean(d[[v]]) })
  data.frame(metric=v, mean=mean(x), sd=sd(x), range=diff(range(x)), pct_sd=100*sd(x)/mean(x)) }))
write.csv(sn, file.path(od,"seed_noise_year30.csv"), row.names=FALSE); print(sn)
# ---- 2. tree-level hook data
ld <- function(r, s, w) { f <- file.path(rd, r, paste0(s,"_hook.rds")); if(!file.exists(f)) NULL else readRDS(f)[[w]] }
stands <- sprintf("ME%02d", 1:8)
cyc <- function(r, w, s) { h <- ld(r,s,w); if(is.null(h)) return(NULL); h }
wm <- function(x,w) sum(x*w, na.rm=TRUE)/sum(w, na.rm=TRUE)
cyc_tab <- do.call(rbind, lapply(runs[!runs %in% c("NE0","NE1")], function(r) do.call(rbind, lapply(stands, function(s) {
  pre <- cyc(r,"pre",s); post <- cyc(r,"post",s); if(is.null(pre)) return(NULL)
  do.call(rbind, lapply(seq_along(pre), function(i) { p <- pre[[i]]; q <- if(!is.null(post) && length(post)>=i) post[[i]] else NULL
    surv <- p$tpa - p$mort
    data.frame(run=r, stand=s, cycle=i, year=p$year[1], n=nrow(p), tpa=sum(p$tpa), mort_tpa=sum(p$mort), mean_cr=wm(p$cratio,p$tpa),
      fvs_dg=wm(p$dg,pmax(surv,0)), fvs_htg=wm(p$htg,pmax(surv,0)), acd_dg=if(is.null(q)) NA else wm(q$dg, if("tpa"%in%names(q)) pmax(q$tpa,0) else rep(1,nrow(q))),
      acd_cr=if(is.null(q)) NA else wm(abs(q$cratio), if("tpa"%in%names(q)) pmax(q$tpa,0) else rep(1,nrow(q)))) })) }))))
write.csv(cyc_tab, file.path(od,"cycle_boundary_metrics.csv"), row.names=FALSE)
# ---- tree-level diff at the R/FVS boundary (pre = FVS state at stop point 5, before AcadianGY runs)
tdiff <- function(a, b, cycles=1:2) do.call(rbind, lapply(stands, function(s) { A <- ld(a,s,"pre"); B <- ld(b,s,"pre"); if(is.null(A)||is.null(B)) return(NULL)
  do.call(rbind, lapply(cycles, function(i) { if(length(A)<i||length(B)<i) return(NULL); x <- A[[i]]; y <- B[[i]]
    out <- data.frame(pair=paste(a,"vs",b), stand=s, cycle=i, n_a=nrow(x), n_b=nrow(y), same_ids=identical(x$id,y$id))
    if (nrow(x)==nrow(y)) for (v in c("tpa","dbh","ht","cratio","special","mgmtcd","dg","htg","mort")) out[[paste0("ndiff_",v)]] <- sum(abs(x[[v]]-y[[v]])>1e-6, na.rm=TRUE)
    if (nrow(x)==nrow(y)) for (v in c("dbh","cratio","mort","dg")) out[[paste0("maxabs_",v)]] <- max(abs(x[[v]]-y[[v]]), na.rm=TRUE)
    out })) }))
td <- do.call(rbind, lapply(list(c("A0","A1"),c("A0","A2"),c("A3","A4"),c("A1","A2")), function(p) if(all(p %in% runs)) tdiff(p[1],p[2])))
write.csv(td, file.path(od,"tree_diff_boundary_cycles1_2.csv"), row.names=FALSE)
# post-handoff diff: what R hands back to FVS
pdiff <- function(a,b) do.call(rbind, lapply(stands, function(s){ A<-ld(a,s,"post"); B<-ld(b,s,"post"); if(is.null(A)||is.null(B)||!length(A)||!length(B)) return(NULL)
  x<-A[[1]]; y<-B[[1]]; if(nrow(x)!=nrow(y)) return(data.frame(stand=s,n_a=nrow(x),n_b=nrow(y)))
  data.frame(pair=paste(a,"vs",b), stand=s, n=nrow(x), max_dg=max(abs(x$dg-y$dg)), max_cr=max(abs(x$cratio-y$cratio)), max_mort=if("mort"%in%names(x)) max(abs(x$mort-y$mort)) else NA) }))
pd <- if(all(c("A0","A1")%in%runs)) pdiff("A0","A1") else NULL; if(!is.null(pd)) write.csv(pd, file.path(od,"handoff_diff_cycle1_A0_A1.csv"), row.names=FALSE)
cat("\n--- tree diff (boundary) ---\n"); print(td)
cat("\n--- cycle metrics, year 1 across runs (means over stands) ---\n")
print(aggregate(cbind(n,tpa,mort_tpa,mean_cr,fvs_dg,acd_dg,acd_cr) ~ run+cycle, data=cyc_tab[cyc_tab$cycle<=2,], FUN=mean))
cat("compare done\n")
