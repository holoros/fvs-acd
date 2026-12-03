# Public stands only: (i) the single NE example stand shipped in fvsOL FVS_Data.db.default,
# (ii) 8 public Maine FIA plots. Only non-coordinate columns are read (no LAT, LON). Plot CNs are the only identifiers kept.
.libPaths(c("~/Rlib", .libPaths()))
suppressMessages({library(DBI);library(RSQLite)})
set.seed(20261203)
fia <- "~/fia_data"
rd <- function(f, cols) {
  stopifnot(!any(c("LAT","LON") %in% cols))
  h <- gsub('"',"",strsplit(readLines(file.path(fia,f), 1), ",")[[1]])
  idx <- match(cols,h); stopifnot(!anyNA(idx))
  cc <- rep("NULL", length(h)); cc[idx] <- NA
  read.csv(file.path(fia,f), colClasses=cc, check.names=FALSE) }
pl <- rd("ME_PLOT.csv", c("CN","INVYR","PLOT","ELEV","DESIGNCD"))
cd <- rd("ME_COND.csv", c("PLT_CN","INVYR","CONDID","COND_STATUS_CD","FORTYPCD","STDAGE","SICOND","SISP","STDORGCD","CONDPROP_UNADJ","SLOPE","ASPECT","DSTRBCD1","TRTCD1"))
tr <- rd("ME_TREE.csv", c("PLT_CN","INVYR","SUBP","TREE","CONDID","STATUSCD","SPCD","DIA","HT","ACTUALHT","CR","TPA_UNADJ"))
# candidates: single condition, forested, undisturbed, untreated, natural, site index present, standard design, recent inventory
c1 <- cd[cd$CONDPROP_UNADJ==1 & cd$COND_STATUS_CD==1 & cd$CONDID==1 & !is.na(cd$SICOND) & !is.na(cd$SISP) &
         (is.na(cd$DSTRBCD1)|cd$DSTRBCD1==0) & (is.na(cd$TRTCD1)|cd$TRTCD1==0) & (is.na(cd$STDORGCD)|cd$STDORGCD==0) & cd$INVYR>=2015, ]
c1 <- merge(c1, pl, by.x=c("PLT_CN","INVYR"), by.y=c("CN","INVYR"))
c1 <- c1[c1$DESIGNCD==1 & !is.na(c1$ELEV), ]
tl <- tr[tr$STATUSCD==1 & !is.na(tr$DIA) & tr$DIA>=1 & !is.na(tr$TPA_UNADJ) & tr$CONDID==1, ]
n <- table(tl$PLT_CN); ba <- tapply(tl$DIA^2*0.005454*tl$TPA_UNADJ, tl$PLT_CN, sum)
ok <- names(n)[n>=25 & n<=120 & ba[names(n)]>=60 & ba[names(n)]<=180]
c1 <- c1[c1$PLT_CN %in% ok, ]
# spread over forest type groups: spruce-fir (100s), northern hardwood (800s), mixed; draw 8
c1$grp <- cut(c1$FORTYPCD, c(0,199,399,799,999), labels=c("sprfir","pine","oakhick_other","nhw"))
pick <- do.call(rbind, lapply(split(c1, c1$grp), function(d) if(nrow(d)) d[sample(nrow(d), min(3,nrow(d))),] else NULL))
pick <- pick[sample(nrow(pick)),][1:8,]
sid <- paste0("ME", sprintf("%02d", 1:8)); pick$SID <- sid
# FVS tables
si <- data.frame(STAND_ID=sid, STAND_CN=pick$PLT_CN, VARIANT="NE", INV_YEAR=pick$INVYR, STATE=23L, REGION=9L, FOREST=0L,
   AGE=pick$STDAGE, ASPECT=pick$ASPECT, SLOPE=pick$SLOPE, ELEVFT=pick$ELEV, ELEVATION=round(pick$ELEV/100),
   BASAL_AREA_FACTOR=0, INV_PLOT_SIZE=1, BRK_DBH=999, NUM_PLOTS=1L, SAM_WT=1,
   SITE_SPECIES=pick$SISP, SITE_INDEX=pick$SICOND, stringsAsFactors=FALSE)
tt <- merge(data.frame(PLT_CN=pick$PLT_CN, STAND_ID=sid), tl, by="PLT_CN")
ti <- data.frame(STAND_ID=tt$STAND_ID, STAND_CN=tt$PLT_CN, PLOT_ID=1L, TREE_ID=seq_len(nrow(tt)), TREE_COUNT=tt$TPA_UNADJ,
   HISTORY=1L, SPECIES=as.character(tt$SPCD), DIAMETER=tt$DIA, HT=ifelse(is.na(tt$ACTUALHT)|tt$ACTUALHT==0, 0, tt$ACTUALHT),
   CRRATIO=ifelse(is.na(tt$CR), 0, tt$CR), stringsAsFactors=FALSE)
ti <- ti[order(ti$STAND_ID, ti$TREE_ID),]; ti$TREE_ID <- ave(ti$TREE_ID, ti$STAND_ID, FUN=seq_along)
# example stand from fvsOL default DB
iface <- Sys.glob("iface/Forest*/fvsOL/inst/extdata/FVS_Data.db.default")
src <- dbConnect(SQLite(), iface, flags=SQLITE_RO)
ex <- dbGetQuery(src, "select * from FVS_StandInit where upper(VARIANT)='NE'")
stopifnot(nrow(ex)>=1)
ex <- ex[1,]; exid <- ex$STAND_ID
ext <- dbGetQuery(src, sprintf("select * from FVS_TreeInit where STAND_ID='%s'", exid))
out <- "data/FVS_Data.db"; unlink(out); dst <- dbConnect(SQLite(), out)
dbWriteTable(dst, "FVS_StandInit", si); dbWriteTable(dst, "FVS_TreeInit", ti); dbDisconnect(dst)
out2 <- "data/FVS_Example.db"; unlink(out2); d2 <- dbConnect(SQLite(), out2)
dbWriteTable(d2, "FVS_StandInit", ex); dbWriteTable(d2, "FVS_TreeInit", ext); dbDisconnect(d2)
writeLines(c(sid, exid), "data/stand_ids.txt")
cat("FIA plots:", nrow(si), " trees:", nrow(ti), "\nexample stand:", exid, " trees:", nrow(ext), "\n")
print(si[,c("STAND_ID","INV_YEAR","SITE_SPECIES","SITE_INDEX","ELEVFT")]); print(table(pick$grp))
