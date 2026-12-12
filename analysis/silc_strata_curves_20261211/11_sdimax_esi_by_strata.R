suppressMessages({library(data.table);library(terra)})
R<-path.expand("~/restricted/silc_agmbench_gapfill_20261117"); set.seed(20261212)
P<-fread(file.path(R,"plots.csv")); B<-fread(file.path(R,"silc_sdib.csv"))
B[,PLOT_ID:=as.integer(substring(sid,2))]; P<-merge(P,B[,.(PLOT_ID,brms_sdimax_ha=sdimax)],by="PLOT_ID")
r<-rast(path.expand("~/fvsacd142/state/restricted/esi/2026-11-03_acadian-esi-v9na-30m_int16x10_DRAFT.tif"))
pts<-vect(as.matrix(P[,.(LONGITUDE,LATITUDE)]),crs="EPSG:4326")
P[,esi_raw:=extract(r,pts)[,2]]; P[,ESI:=esi_raw/10]
cat("ESI raw range", range(P$esi_raw,na.rm=TRUE), "n NA", sum(is.na(P$esi_raw)), "\n")
P[,brms_sdimax_ac:=brms_sdimax_ha/2.471054]
fwrite(P[,.(PLOT_ID,Matrix,Stand,ClimateSiteIndexMeters,SDImaxMetric,sdi_max,brms_sdimax_ha,brms_sdimax_ac,ESI)],file.path(R,"results/ne_cal/silc_plot_sdimax_esi.csv"))  # restricted, no coordinates
q<-function(x) c(mean=mean(x,na.rm=TRUE),sd=sd(x,na.rm=TRUE))
A<-P[,.(n_plots=.N,n_stands=uniqueN(Stand),
 brms_sdimax_ha_mean=mean(brms_sdimax_ha),brms_sdimax_ha_sd=sd(brms_sdimax_ha),brms_sdimax_ha_min=min(brms_sdimax_ha),brms_sdimax_ha_max=max(brms_sdimax_ha),
 brms_sdimax_ac_mean=mean(brms_sdimax_ac),
 sdimax_table_ha_mean=mean(SDImaxMetric,na.rm=TRUE),sdi_max_col_mean=mean(sdi_max,na.rm=TRUE),
 csi_m_mean=mean(ClimateSiteIndexMeters,na.rm=TRUE),csi_m_sd=sd(ClimateSiteIndexMeters,na.rm=TRUE),
 n_esi=sum(!is.na(ESI)),esi_mean=mean(ESI,na.rm=TRUE),esi_sd=sd(ESI,na.rm=TRUE),esi_min=min(ESI,na.rm=TRUE),esi_max=max(ESI,na.rm=TRUE)),by=.(stratum=Matrix)]
setorder(A,stratum)
O<-rbind(A,P[,.(stratum="All",n_plots=.N,n_stands=uniqueN(Stand),brms_sdimax_ha_mean=mean(brms_sdimax_ha),brms_sdimax_ha_sd=sd(brms_sdimax_ha),brms_sdimax_ha_min=min(brms_sdimax_ha),brms_sdimax_ha_max=max(brms_sdimax_ha),brms_sdimax_ac_mean=mean(brms_sdimax_ac),sdimax_table_ha_mean=mean(SDImaxMetric,na.rm=TRUE),sdi_max_col_mean=mean(sdi_max,na.rm=TRUE),csi_m_mean=mean(ClimateSiteIndexMeters,na.rm=TRUE),csi_m_sd=sd(ClimateSiteIndexMeters,na.rm=TRUE),n_esi=sum(!is.na(ESI)),esi_mean=mean(ESI,na.rm=TRUE),esi_sd=sd(ESI,na.rm=TRUE),esi_min=min(ESI,na.rm=TRUE),esi_max=max(ESI,na.rm=TRUE))])
num<-names(O)[sapply(O,is.numeric)]; O[,(num):=lapply(.SD,round,2),.SDcols=num]
fwrite(O,"out/sdimax_esi_by_strata.csv"); print(O[,.(stratum,n_plots,n_stands,brms_sdimax_ha_mean,sdimax_table_ha_mean,sdi_max_col_mean,csi_m_mean,n_esi,esi_mean,esi_sd)])
cat("cor(ESI,CSI)=",cor(P$ESI,P$ClimateSiteIndexMeters,use="complete"),"cor(ESI,brmsSDImax)=",cor(P$ESI,P$brms_sdimax_ha,use="complete"),"\n")
