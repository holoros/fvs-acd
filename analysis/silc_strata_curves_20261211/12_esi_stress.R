suppressMessages({library(data.table);library(terra)})
R<-path.expand("~/restricted/silc_agmbench_gapfill_20261117")
P<-fread(file.path(R,"plots.csv")); B<-fread(file.path(R,"silc_sdib.csv")); B[,PLOT_ID:=as.integer(substring(sid,2))]; P<-merge(P,B[,.(PLOT_ID)],by="PLOT_ID")
r<-rast(path.expand("~/fvsacd142/state/restricted/esi/2026-11-03_acadian-esi-v9na-30m_int16x10_DRAFT.tif"))
pts<-vect(as.matrix(P[,.(LONGITUDE,LATITUDE)]),crs="EPSG:4326")
P[,e_near:=extract(r,pts)[,2]/10]
P[,e_bil:=extract(r,pts,method="bilinear")[,2]/10]
# 3x3 focal mean (about 90 m) via buffer-free cell extraction
e3<-function(w){v<-vapply(seq_len(nrow(P)),function(i){cc<-cellFromXY(r,cbind(P$LONGITUDE[i],P$LATITUDE[i]));rc<-rowColFromCell(r,cc);if(is.na(cc))return(NA_real_);m<-values(r,row=max(1,rc[1]-w),nrows=2*w+1,col=max(1,rc[2]-w),ncols=2*w+1,mat=FALSE);mean(m[m>-30000],na.rm=TRUE)/10},0);v}; P[,e_f3:=e3(1)]
P[,e_f5:=e3(2)]
P[,e_fill:=fifelse(is.na(e_near),e_f3,e_near)]
cat("NA near",sum(is.na(P$e_near)),"NA after focal fill",sum(is.na(P$e_fill)),"\n")
cat("plot-level diff near vs bil: sd",sd(P$e_near-P$e_bil,na.rm=TRUE)," near vs f3 sd",sd(P$e_near-P$e_f3,na.rm=TRUE),"\n")
S<-P[,.(n=.N,near=mean(e_near,na.rm=TRUE),bil=mean(e_bil,na.rm=TRUE),f3=mean(e_f3,na.rm=TRUE),f5=mean(e_f5,na.rm=TRUE),filled=mean(e_fill,na.rm=TRUE),n_na=sum(is.na(e_near)),n_na_fill=sum(is.na(e_fill))),by=Matrix]
S[,maxdiff:=pmax(abs(near-bil),abs(near-f3),abs(near-f5),abs(near-filled),na.rm=TRUE)]; setorder(S,Matrix)
S[,(2:9):=lapply(.SD,round,2),.SDcols=2:9]; S[,maxdiff:=round(maxdiff,2)]
fwrite(S,"out/esi_extraction_sensitivity_by_strata.csv"); print(S)
# row-shuffle test: stratum means invariant to row order
set.seed(20261212); P2<-P[sample(.N)]; a<-P[,mean(e_near,na.rm=TRUE),by=Matrix][order(Matrix)]$V1; b<-P2[,mean(e_near,na.rm=TRUE),by=Matrix][order(Matrix)]$V1; cat("shuffle max diff",max(abs(a-b)),"\n")
