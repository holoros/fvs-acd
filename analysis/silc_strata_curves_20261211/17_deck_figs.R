suppressMessages({library(ggplot2);library(data.table);library(ggtext);library(ggrepel);library(scales);library(patchwork)})
G <- "#1a3d28"; SL <- "#9DB2C0"
COL <- c("OSM 2.26.1"="#3b8bc2","AGM 8.42"="#c5a55a","FVS-NE default"="#d1495b","FVS-NE calibrated (BAMAX split)"="#e08a3c","FVS-ACD 12.5.2"="#8e6bbf","FVS-ACD 14.4"=G)
FA <- 0.229568; FV <- 0.069972  # ft2/ac -> m2/ha ; ft3/ac -> m3/ha
theme_wl <- function(b=15) theme_minimal(base_size=b, base_family="sans") +
  theme(panel.grid.major.x=element_blank(), panel.grid.minor=element_blank(), panel.grid.major.y=element_line(colour="#e3e8e5",linewidth=.4),
        axis.text=element_text(colour="#33403a"), axis.title=element_text(colour="#1a3d28"), plot.title=element_markdown(face="bold",colour=G,size=b+3),
        plot.subtitle=element_markdown(colour="#4a5a52",size=b-2), plot.caption=element_markdown(colour="#5a6a62",size=b-4,hjust=0),
        strip.text=element_text(face="bold",colour="white",size=b-4), strip.background=element_rect(fill=G,colour=NA), legend.position="none",
        plot.margin=margin(8,16,8,8))
D <- fread("out/deck_curves.csv"); D[,arm:=factor(arm,levels=names(COL))]
wrp <- function(x,w=135) paste(strwrap(x,w),collapse="<br>")
sv <- function(p,f,w=13.33,h=7.5) ggsave(file.path("out/deck",f),p,width=w,height=h,dpi=300,bg="white")
SW <- 9.43; SH <- 5.3  # 60/40 split slot on a 13.33 x 7.5 in slide
strata <- sort(unique(D$stratum)); nlab <- D[kind=="val"&var=="ba_ft2ac"&year==0&arm=="FVS-ACD 14.4",.(stratum,n_plots)]
sl <- setNames(paste0(nlab$stratum," (n=",nlab$n_plots,")"),nlab$stratum)
KEY <- c("OSM 2.26.1","AGM 8.42","FVS-NE default","FVS-NE calibrated (BAMAX split)","FVS-ACD 14.4")
cap95 <- "Lines are stratum means; bands are 95% stand-cluster bootstrap intervals (400 resamples). Seven Islands CFI plots, 5-yr steps, projections beyond year 20 are extrapolation."
curve <- function(v_,k_,sc,ylab,file,arms=KEY,title=NULL,sub=NULL,ribbon=TRUE,fs="fixed",cap=cap95,w=13.33,h=7.5,b=13){
  d <- D[D$var==v_ & D$kind==k_ & arm%in%arms]
  d[,`:=`(m=mean*sc,lo=lo95*sc,hi=hi95*sc)]
  lab <- d[year==100,.(year,m,arm)]
  p <- ggplot(d,aes(year,m,colour=arm,fill=arm)) + {if(ribbon) geom_ribbon(aes(ymin=lo,ymax=hi),alpha=.16,colour=NA)} +
    geom_line(linewidth=.9) + facet_wrap(~stratum,ncol=4,labeller=labeller(stratum=sl),scales=fs) +
    scale_colour_manual(values=COL) + scale_fill_manual(values=COL) + scale_x_continuous(breaks=c(0,50,100),expand=expansion(mult=c(.02,.04))) +
    labs(x="Years from inventory",y=ylab,title=title,subtitle=sub,caption=wrp(cap,ifelse(w<13,100,135))) + theme_wl(b)
  sv(p,file,w,h) }
# D1 BA by strata, D2 volume, D3 MAI volume
curve("ba_ft2ac","val",FA,expression(Basal~area~(m^2~ha^-1)),"D1_ba_by_strata.png",title="Calibrated FVS-NE tracks 14.4 in most strata; C4B-N is the miss",sub="<span style='color:#3b8bc2'>**OSM**</span> · <span style='color:#c5a55a'>**AGM**</span> · <span style='color:#d1495b'>**FVS-NE default**</span> · <span style='color:#e08a3c'>**FVS-NE calibrated**</span> · <span style='color:#1a3d28'>**FVS-ACD 14.4**</span>")
curve("mcuft_ac","val",FV,expression(Merchantable~volume~(m^3~ha^-1)),"D2_volume_by_strata.png",arms=setdiff(KEY,c("OSM 2.26.1","AGM 8.42")),title="Volume yield by stratum (OSM and AGM report no volume)",w=SW,h=SH,b=13,sub="<span style='color:#d1495b'>**FVS-NE default**</span> · <span style='color:#e08a3c'>**FVS-NE calibrated**</span> · <span style='color:#1a3d28'>**FVS-ACD 14.4**</span>")
curve("mcuft_ac","mai",FV,expression(Net~gain~since~inventory~(m^3~ha^-1~yr^-1)),"D3_mai_by_strata.png",arms=setdiff(KEY,c("OSM 2.26.1","AGM 8.42")),title="Mean annual increment by stratum (y axes differ by panel; OSM and AGM report no volume)",fs="free_y",sub="Net gain since inventory divided by years, because stand age is not recorded")
curve("ba_ft2ac","pai",FA,expression(Periodic~annual~increment~(m^2~ha^-1~yr^-1)),"D9_ba_pai_by_strata.png",fs="free_y",ribbon=FALSE,title="Basal area increment by stratum: OSM, AGM and the FVS arms",sub="<span style='color:#3b8bc2'>**OSM**</span> · <span style='color:#c5a55a'>**AGM**</span> · <span style='color:#d1495b'>**FVS-NE default**</span> · <span style='color:#e08a3c'>**FVS-NE calibrated**</span> · <span style='color:#1a3d28'>**FVS-ACD 14.4**</span> · y axes differ by panel",cap="Lines are stratum mean basal area change per year over each 5-year step (no interval drawn). Seven Islands CFI plots, 525 plots in 13 strata. Projections beyond year 20 are extrapolation.")
# D4 year-100 spread (p10-p90 of plots) for 14.4 and calibrated NE
s <- D[var=="ba_ft2ac"&kind=="val"&year==100&arm%in%c("OSM 2.26.1","AGM 8.42","FVS-ACD 14.4","FVS-NE calibrated (BAMAX split)","FVS-NE default")]
s[,`:=`(m=mean*FA,p10=p10*FA,p90=p90*FA,lo=lo95*FA,hi=hi95*FA)]
ord <- s[arm=="FVS-ACD 14.4"][order(m),stratum]; s[,stratum:=factor(stratum,levels=ord)]
p4 <- ggplot(s,aes(m,stratum,colour=arm)) + geom_linerange(aes(xmin=p10,xmax=p90),position=position_dodge(.8),linewidth=1.6,alpha=.35) +
  geom_pointrange(aes(xmin=lo,xmax=hi),position=position_dodge(.8),size=.3,linewidth=.7) + scale_colour_manual(values=COL) +
  scale_y_discrete(labels=function(x) sl[x]) +
  labs(x=expression(Basal~area~at~year~100~(m^2~ha^-1)),y=NULL,title="Plots within a stratum spread widely at year 100",
       subtitle="<span style='color:#3b8bc2'>**OSM**</span> · <span style='color:#c5a55a'>**AGM**</span> · <span style='color:#1a3d28'>**FVS-ACD 14.4**</span> · <span style='color:#e08a3c'>**FVS-NE calibrated**</span> · <span style='color:#d1495b'>**FVS-NE default**</span>",
       caption=wrp("Thick bar: plot 10th to 90th percentile. Point and thin line: stratum mean with 95% stand-cluster bootstrap interval (400 resamples). n per stratum on the axis. The BAMAX cap compresses the calibrated spread.")) + theme_wl(15) + theme(panel.grid.major.y=element_blank(),panel.grid.major.x=element_line(colour="#e3e8e5"))
sv(p4,"D4_year100_spread.png")
# D5 calibration lever (strata trajectory RMSE vs 14.4 and vs OSM); values from 07_ne_assess.py, ft2/ac -> m2/ha
cal <- data.table(arm=c("OSM","AGM","Default","brms SDImax","SDImax x0.7","BAMAX 0.30","BAMAX 0.35","BAMAX 0.40","BAMAX 0.45","BAMAX split"),
  r144=c(15.95,56.4,70.5,51.5,43.5,40.7,26.7,17.5,19.5,15.6), rosm=c(NA,46.5,63.2,43.8,34.8,49.1,35.4,25.2,22.3,24.7))
cal <- melt(cal,id.vars="arm",variable.name="ref",value.name="r"); cal[,r:=r*FA]; cal[,arm:=factor(arm,levels=unique(arm))]
cal[,ref:=factor(ref,labels=c("vs FVS-ACD 14.4","vs OSM"))]
p5 <- ggplot(cal,aes(arm,r,fill=ref)) + geom_col(position=position_dodge(.75),width=.7) + geom_text(data=function(d) d[!is.na(r)],aes(label=sprintf("%.1f",r)),position=position_dodge(.75),vjust=-.4,size=4.4,colour="#33403a") +
  scale_fill_manual(values=c("vs FVS-ACD 14.4"=G,"vs OSM"="#3b8bc2")) + scale_y_continuous(expand=expansion(mult=c(0,.12))) +
  labs(x=NULL,y=expression(Strata~trajectory~RMSE~(m^2~ha^-1)),title="A basal area cap does what SDImax scaling could not",
       subtitle="<span style='color:#1a3d28'>**vs FVS-ACD 14.4**</span> · <span style='color:#3b8bc2'>**vs OSM**</span>",
       caption=wrp("RMSE of stratum mean basal area over years 0 to 100 (13 strata, 21 steps). Calibrated to model output, so fits are in-sample. OSM and AGM are the other models, not calibration levers; OSM vs OSM is not shown. Leave-one-stratum-out RMSE for a single cap of 0.40: 4.0 m² ha⁻¹ vs 14.4.")) + theme_wl(15) + theme(legend.position="none")
sv(p5 + scale_x_discrete(labels=function(x) sub(" ","\n",x)) + theme_wl(13) + theme(legend.position="none"),"D5_calibration_lever.png",SW,SH)
# D6 14.4 sensitivity: year-100 BA and volume change vs reference by arm
sn <- fread("out/sens144_year100_by_strata.csv"); 
ov <- sn[,.(dBA=weighted.mean(d_ba100,n)*FA,dV=weighted.mean(d_mcuft100,n)*FV),by=arm]
ov[,arm:=factor(arm,levels=c("14.4 SDImax x0.85","14.4 SDImax x1.15","14.4 CSI x0.9","14.4 CSI x1.1"))]
ov <- ov[!is.na(arm)]; ov <- melt(ov,id.vars="arm"); ov[,v:=factor(variable,labels=c("Basal area (m² ha⁻¹)","Volume (m³ ha⁻¹)"))]
ov[,arm2:=gsub("14.4 ","",gsub(" x"," ×",as.character(arm)))]; ov[,arm2:=factor(arm2,levels=unique(arm2))]
ov[,drv:=ifelse(grepl("SDImax",arm2),"SDImax","CSI")]
p6 <- ggplot(ov,aes(arm2,value,fill=drv)) + geom_col(width=.65) + geom_hline(yintercept=0,colour="#33403a") + geom_text(aes(label=sprintf("%+.1f",value),vjust=ifelse(value>0,-.4,1.3)),size=4.8) +
  facet_wrap(~v,scales="free_y") + scale_fill_manual(values=c(SDImax="#e08a3c",CSI=G)) + scale_y_continuous(expand=expansion(mult=.15)) +
  labs(x=NULL,y="Change from the 14.4 reference at year 100",title="SDImax matters about 2.5 times more than site index",
       caption=wrp("Plot-weighted mean change across 13 strata, 525 plots; deterministic runs, so no sampling interval. A ±15% SDImax shift moves basal area by about 1.2 m² ha⁻¹ (±15%), a ±10% CSI shift by about 0.4 to 0.5 m² ha⁻¹.")) + theme_wl(15)
sv(p6,"D6_sens144.png")
# D7 SDImax and ESI by stratum
sd <- fread("~/jobs/silc_sdimax_esi_20261212/out/sdimax_esi_by_strata.csv"); 
sd <- sd[stratum!="All"]; sd[,stratum:=factor(stratum,levels=sd[order(brms_sdimax_ha_mean),stratum])]
pa <- ggplot(sd,aes(brms_sdimax_ha_mean,stratum)) + geom_segment(aes(x=min(brms_sdimax_ha_mean)-50,xend=brms_sdimax_ha_mean,yend=stratum),colour="#d9e2dc") + geom_point(size=4,colour=G) +
  scale_y_discrete(labels=function(x) paste0(x," (n=",sd$n_plots[match(x,sd$stratum)],")")) + labs(x=expression(Maximum~SDI~(stems~ha^-1)),y=NULL) + theme_wl(14)
sd[,esi_se:=esi_sd/sqrt(n_esi)]
pb <- ggplot(sd,aes(esi_mean,stratum)) + geom_pointrange(aes(xmin=esi_mean-1.96*esi_se,xmax=esi_mean+1.96*esi_se),colour="#3b8bc2",size=.6,linewidth=1) +
  scale_y_discrete(labels=NULL) + labs(x="Environmental site index (m)",y=NULL) + theme_wl(14)
p7 <- (pa|pb) + plot_annotation(title="SDImax separates hardwood from spruce strata; ESI does not",
  caption=wrp("Left: mean of plot-level Bayesian SDImax. Right: mean ESI (m) with 95% interval from plot-to-plot SD (normal approximation, plots as units, stand clustering ignored). ESI from the draft full-data 30 m map; 1 plot without a cell."),
  theme=theme(plot.title=element_markdown(face="bold",colour=G,size=18),plot.caption=element_markdown(colour="#5a6a62",size=10,hjust=0)))
sv(p7,"D7_sdimax_esi.png",SW,SH)
# D8 heatmap
H <- fread("out/deck_bamax_rmse_heat.csv"); H[,rm:=rmse_ft2ac*FA]; H[,cap:=factor(cap,levels=c("0.30","0.35","0.40","0.45","split"),labels=c("0.30","0.35","0.40","0.45","H 0.45 / other 0.40"))]
bst <- H[,.SD[which.min(rm)],by=stratum]
p8 <- ggplot(H,aes(cap,stratum,fill=rm)) + geom_tile(colour="white",linewidth=.8) + geom_text(aes(label=sprintf("%.1f",rm)),size=4.3,colour="white") +
  geom_tile(data=bst,fill=NA,colour="#e08a3c",linewidth=1.6) + scale_fill_gradientn(colours=c("#1a3d28","#4f7f5f","#9db2c0","#3b8bc2","#1f4e79"),name=expression(RMSE~(m^2~ha^-1))) +
  labs(x="BAMAX as a fraction of stratum SDImax",y=NULL,title="Hardwood strata want a higher cap than spruce strata",
       caption=wrp("RMSE of stratum mean basal area vs FVS-ACD 14.4 over years 0 to 100. Orange outline: lowest RMSE in each stratum. Cell values are stratum RMSE; stratum plot counts are in D1. In-sample.")) + theme_wl(14) + theme(legend.position="right",panel.grid=element_blank())
sv(p8,"D8_bamax_heatmap.png")
cat("figs done\n")
