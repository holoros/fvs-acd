suppressMessages({library(ggplot2);library(data.table);library(ggtext);library(ggrepel);library(scales);library(patchwork)})
G <- "#1a3d28"; SLT <- "#9DB2C0"; AC <- "#e08a3c"
COL <- c("OSM 2.26.1"="#3b8bc2","AGM 8.42"="#c5a55a","FVS-NE default"="#d1495b","FVS-NE calibrated (BAMAX split)"=AC,"FVS-ACD 14.4"=G)
KEY <- names(COL); FA <- 0.229568; FV <- 0.069972
NOVOL <- c("OSM 2.26.1","AGM 8.42")
dir.create("out/deck2",showWarnings=FALSE)
tv <- function(b=18) theme_minimal(base_size=b,base_family="sans") + theme(axis.text=element_text(size=b,colour="#33403a"),axis.title=element_text(size=b,colour=G),
  strip.text=element_text(face="bold",colour="white",size=b),strip.background=element_rect(fill=G,colour=NA),panel.grid.minor=element_blank(),
  panel.grid.major.x=element_blank(),panel.grid.major.y=element_line(colour="#e3e8e5",linewidth=.4),legend.position="none",
  plot.subtitle=element_markdown(size=b,margin=margin(b=6)),plot.caption=element_markdown(size=12,colour="#5a6a62",hjust=0,margin=margin(t=6)),plot.margin=margin(6,12,6,6))
wrp <- function(x,w=140) paste(strwrap(x,w),collapse="<br>")
sv <- function(p,f,w,h,bg="white") ggsave(file.path("out/deck2",f),p,width=w,height=h,dpi=300,bg=bg)
keyline <- function(arms) paste(sapply(arms,function(a) sprintf("<span style='color:%s'>**%s**</span>",COL[a],c("OSM 2.26.1"="OSM","AGM 8.42"="AGM","FVS-NE default"="FVS-NE default","FVS-NE calibrated (BAMAX split)"="FVS-NE calibrated","FVS-ACD 14.4"="FVS-ACD 14.4")[a])),collapse=" · ")
Dg <- fread("out/deck_curves_group.csv"); Dg[,arm:=factor(arm,levels=KEY)]; Dg <- Dg[!is.na(arm)]
GL <- c("Hardwood (H)","Spruce (S)","Spruce-hardwood (SH)","Cedar and OS (C, OS)")
nl <- Dg[kind=="val"&var=="ba_ft2ac"&year==0&arm=="FVS-ACD 14.4"&stratum%in%GL,.(stratum,n_plots,n_stands)]
gl <- setNames(paste0(nl$stratum,", n=",nl$n_plots),nl$stratum)
cat("group n:\n"); print(nl)
W <- 12.4; H <- 5.75
cap_ci <- "Lines are group means; bands are 95% stand-cluster bootstrap intervals (400 resamples). Seven Islands CFI plots, 5-yr steps. Projections beyond year 20 are extrapolation."
gcurve <- function(v_,k_,sc,ylab,file,arms=KEY,ribbon=TRUE,fs="fixed",cap=cap_ci,w=W,h=H,b=18){
  d <- Dg[var==v_&kind==k_&arm%in%arms&stratum%in%GL]; d[,`:=`(m=mean*sc,lo=lo95*sc,hi=hi95*sc)]; d[,stratum:=factor(stratum,levels=GL)]
  p <- ggplot(d,aes(year,m,colour=arm,fill=arm)) + {if(ribbon) geom_ribbon(aes(ymin=lo,ymax=hi),alpha=.16,colour=NA)} + geom_line(linewidth=1.1) +
    facet_wrap(~stratum,ncol=2,labeller=labeller(stratum=gl),scales=fs) + scale_colour_manual(values=COL) + scale_fill_manual(values=COL) +
    scale_x_continuous(breaks=c(0,50,100),expand=expansion(mult=c(.02,.04))) + scale_y_continuous(breaks=pretty_breaks(3)) +
    labs(x="Years from inventory",y=ylab,subtitle=keyline(arms),caption=wrp(cap)) + tv(b)
  sv(p,file,w,h) }
gcurve("ba_ft2ac","val",FA,expression(Basal~area~(m^2~ha^-1)),"V2_ba_by_group.png")
gcurve("ba_ft2ac","pai",FA,expression(Increment~(m^2~ha^-1~yr^-1)),"V3_pai_by_group.png",ribbon=FALSE,fs="free_y",cap="Lines are group mean basal area change per year over each 5-year step; no interval drawn because steps are noisy. Y axes differ by panel. Seven Islands CFI plots.")
gcurve("mcuft_ac","val",FV,expression(Volume~(m^3~ha^-1)),"V4_volume_by_group.png",arms=setdiff(KEY,NOVOL),w=9.43,h=5.4,b=16)
gcurve("mcuft_ac","mai",FV,expression(Net~gain~per~yr~(m^3~ha^-1~yr^-1)),"V5_mai_by_group.png",arms=setdiff(KEY,NOVOL),fs="free_y",cap="Net gain since inventory divided by years, because stand age is not recorded. Bands are 95% stand-cluster bootstrap intervals (400 resamples). Y axes differ by panel. OSM and AGM report no volume.")
# cover and closer: all 525 plots basal area
a <- Dg[var=="ba_ft2ac"&kind=="val"&stratum=="All"&arm%in%KEY]; a[,`:=`(m=mean*FA,lo=lo95*FA,hi=hi95*FA)]
lab <- a[year==100,.(year,m,arm)]; lab[,txt:=c("OSM 2.26.1"="OSM","AGM 8.42"="AGM","FVS-NE default"="FVS-NE default","FVS-NE calibrated (BAMAX split)"="FVS-NE calibrated","FVS-ACD 14.4"="FVS-ACD 14.4")[as.character(arm)]]
cat("year100 all:\n"); print(lab[,.(arm,m=round(m,2))])
hero <- function(f,bg,fg,gridc,cols){ p <- ggplot(a,aes(year,m,colour=arm)) + geom_ribbon(aes(ymin=lo,ymax=hi,fill=arm),alpha=.18,colour=NA) + geom_line(linewidth=2) +
  geom_text_repel(data=lab,aes(label=txt),hjust=0,nudge_x=6,direction="y",size=6.5,fontface="bold",segment.colour=NA,xlim=c(100,215),seed=1) +
  scale_colour_manual(values=cols) + scale_fill_manual(values=cols) + scale_x_continuous(breaks=c(0,50,100),limits=c(0,215),expand=expansion(mult=c(.01,0))) +
  labs(x="Years from inventory",y=expression(Basal~area~(m^2~ha^-1))) + theme_minimal(base_size=20,base_family="sans") +
  theme(plot.background=element_rect(fill=bg,colour=NA),panel.grid.minor=element_blank(),panel.grid.major.x=element_blank(),panel.grid.major.y=element_line(colour=gridc,linewidth=.4),
        axis.text=element_text(colour=fg,size=20),axis.title=element_text(colour=fg,size=20),legend.position="none",plot.margin=unit(c(.5,.5,.4,5.6),"in"))
  ggsave(file.path("out/deck2",f),p,width=13.333,height=7.5,dpi=300,bg=bg) }
hero("V0_cover.png","#F6F8F5","#33403a","#e3e8e5",COL)
lt <- c("OSM 2.26.1"="#7fb8e6","AGM 8.42"="#e3c779","FVS-NE default"="#f08a97","FVS-NE calibrated (BAMAX split)"="#f4b070","FVS-ACD 14.4"="#9ed1ad")
hero("V14_closer.png",G,"#dfe8e2","#2c5a3e",lt)
# setup: plots per stratum and model key
D13 <- fread("out/deck_curves.csv"); D13 <- D13[var=="ba_ft2ac"&kind=="val"&year==0&arm=="FVS-ACD 14.4",.(stratum,n_plots,n_stands)]
D13[,grp:=ifelse(grepl("^SH",stratum),"Spruce-hardwood (SH)",ifelse(grepl("^H",stratum),"Hardwood (H)",ifelse(grepl("^S",stratum),"Spruce (S)","Cedar and OS (C, OS)")))]
D13[,stratum:=factor(stratum,levels=D13[order(n_plots),stratum])]
gcol <- c("Hardwood (H)"=G,"Spruce (S)"="#3b8bc2","Spruce-hardwood (SH)"=AC,"Cedar and OS (C, OS)"="#8e6bbf")
ps <- ggplot(D13,aes(n_plots,stratum,fill=grp)) + geom_col(width=.7) + geom_text(aes(label=n_plots),hjust=-.25,size=6.3,colour="#33403a") + scale_fill_manual(values=gcol,name=NULL) +
  scale_x_continuous(expand=expansion(mult=c(0,.12))) + labs(x="CFI plots",y=NULL) + tv(18) + theme(legend.position="bottom",legend.text=element_text(size=16),panel.grid.major.y=element_blank(),panel.grid.major.x=element_line(colour="#e3e8e5"))
mk <- data.table(y=5:1,arm=KEY,txt=c("OSM 2.26.1","AGM 8.42","FVS-NE default","FVS-NE calibrated","FVS-ACD 14.4")); mk[,arm:=factor(arm,levels=KEY)]
pm <- ggplot(mk,aes(0,y,colour=arm)) + geom_point(size=7) + geom_text(aes(x=.12,label=txt),hjust=0,size=7,colour="#33403a") + scale_colour_manual(values=COL) + xlim(-.1,1.6) + ylim(.5,5.5) + theme_void() + theme(legend.position="none")
sv(ps+pm+plot_layout(widths=c(1.25,1)),"V1_setup.png",W,H)
cat("setup sum plots:",sum(D13$n_plots),"stands:",sum(D13$n_stands),"\n")
# spread by group at year 100 (plot p10-p90 and bootstrap CI of mean)
s <- Dg[var=="ba_ft2ac"&kind=="val"&year==100&stratum%in%GL]; s[,`:=`(m=mean*FA,p10=p10*FA,p90=p90*FA,lo=lo95*FA,hi=hi95*FA)]
s[,stratum:=factor(stratum,levels=rev(GL))]
p8 <- ggplot(s,aes(m,stratum,colour=arm)) + geom_linerange(aes(xmin=p10,xmax=p90),position=position_dodge(.8),linewidth=3,alpha=.35) +
  geom_pointrange(aes(xmin=lo,xmax=hi),position=position_dodge(.8),size=.6,linewidth=1) + scale_colour_manual(values=COL) +
  scale_y_discrete(labels=function(x) gl[x]) + labs(x=expression(Basal~area~at~year~100~(m^2~ha^-1)),y=NULL,subtitle=keyline(KEY),
  caption=wrp("Thick bar: plot 10th to 90th percentile. Point and line: group mean with 95% stand-cluster bootstrap interval (400 resamples). The BAMAX cap compresses the calibrated spread.",100)) +
  tv(18) + theme(panel.grid.major.y=element_blank(),panel.grid.major.x=element_line(colour="#e3e8e5",linewidth=.4))
sv(p8,"V6_spread_by_group.png",W,H)
# calibration bars (values from 07_ne_assess.py, ft2/ac)
cal <- data.table(arm=c("OSM","AGM","FVS-NE default","SDImax ×0.7","BAMAX 0.40","BAMAX split"),r144=c(15.95,56.4,70.5,43.5,17.5,15.6)*FA)
cal[,arm:=factor(arm,levels=rev(arm))]; cal[,hl:=arm=="BAMAX split"]
p5 <- ggplot(cal,aes(r144,arm,fill=hl)) + geom_col(width=.7) + geom_text(aes(label=sprintf("%.1f",r144)),hjust=-.2,size=6.3,colour="#33403a") +
  scale_fill_manual(values=c("TRUE"=AC,"FALSE"=SLT)) + scale_x_continuous(expand=expansion(mult=c(0,.15))) +
  labs(x=expression(Strata~RMSE~vs~14.4~(m^2~ha^-1)),y=NULL,caption=wrp("RMSE of stratum mean basal area, years 0 to 100, 13 strata. Cap fitted to model output, so in-sample; no interval.",95)) + tv(16) + theme(panel.grid.major.y=element_blank(),panel.grid.major.x=element_line(colour="#e3e8e5",linewidth=.4))
sv(p5,"V7_calibration_lever.png",9.43,5.3)
# sdimax and esi by stratum
sd <- fread("~/jobs/silc_sdimax_esi_20261212/out/sdimax_esi_by_strata.csv"); sd <- sd[stratum!="All"]
sd[,stratum:=factor(stratum,levels=sd[order(brms_sdimax_ha_mean),stratum])]
pa <- ggplot(sd,aes(brms_sdimax_ha_mean,stratum)) + geom_segment(aes(x=850,xend=brms_sdimax_ha_mean,yend=stratum),colour="#d9e2dc",linewidth=1) + geom_point(size=4.5,colour=G) +
  scale_y_discrete(labels=function(x) paste0(x," (",sd$n_plots[match(x,sd$stratum)],")")) + scale_x_continuous(limits=c(850,1060),breaks=c(900,1000)) + labs(x=expression(Max~SDI~(stems~ha^-1)),y=NULL) + tv(18)
sd[,se:=esi_sd/sqrt(n_esi)]
pb <- ggplot(sd,aes(esi_mean,stratum)) + geom_pointrange(aes(xmin=esi_mean-1.96*se,xmax=esi_mean+1.96*se),colour="#3b8bc2",size=.7,linewidth=1.1) + scale_y_discrete(labels=NULL) + scale_x_continuous(breaks=c(14,16)) + labs(x="ESI (m)",y=NULL) + tv(18)
p7 <- (pa|pb) + plot_annotation(caption=wrp("Mean by stratum, plots in parentheses. ESI interval: 95%, normal approximation from plot SD (stand clustering ignored). ESI from the draft full-data 30 m map; SDImax is the Bayesian stratum value used in runs.",140),theme=theme(plot.caption=element_markdown(size=12,colour="#5a6a62",hjust=0)))
sv(p7,"V8_sdimax_esi.png",W,H)
# sensitivity
sn <- fread("out/sens144_year100_by_strata.csv")
ov <- sn[,.(dBA=weighted.mean(d_ba100,n)*FA,dV=weighted.mean(d_mcuft100,n)*FV),by=arm]
ov[,arm:=factor(arm,levels=c("14.4 CSI x0.9","14.4 CSI x1.1","14.4 SDImax x0.85","14.4 SDImax x1.15"))]; ov <- ov[!is.na(arm)]
ov <- melt(ov,id.vars="arm"); ov[,v:=factor(variable,labels=c("Basal area (m² ha⁻¹)","Volume (m³ ha⁻¹)"))]
ov[,a2:=gsub("14.4 ","",gsub(" x"," ×",as.character(arm)))]; ov[,a2:=factor(a2,levels=unique(a2))]; ov[,drv:=ifelse(grepl("SDImax",a2),"SDImax","CSI")]
p6 <- ggplot(ov,aes(a2,value,fill=drv)) + geom_col(width=.65) + geom_hline(yintercept=0,colour="#33403a") + geom_text(aes(label=sprintf("%+.1f",value),vjust=ifelse(value>0,-.4,1.3)),size=6.3) +
  facet_wrap(~v,scales="free_y") + scale_fill_manual(values=c(SDImax=AC,CSI=G)) + scale_y_continuous(expand=expansion(mult=.18)) + scale_x_discrete(labels=function(x) sub(" ","\n",x)) +
  labs(x=NULL,y="Change from 14.4 at year 100",caption=wrp("FVS-ACD 14.4 only. Plot-weighted mean change over 13 strata, 525 plots. Deterministic runs, so no sampling interval. SDImax ±15%, CSI ±10%.")) + tv(18)
sv(p6,"V9_sens144.png",W,H)
# tradeoff: distance to 14.4 vs plot spread at year 100
D13b <- fread("out/deck_curves.csv"); sp <- D13b[var=="ba_ft2ac"&kind=="val"&year==100&arm%in%KEY&n_plots>=1,.(w=mean((p90-p10)*FA)),by=arm]
rm <- data.table(arm=c("OSM 2.26.1","AGM 8.42","FVS-NE default","FVS-NE calibrated (BAMAX split)","FVS-ACD 14.4"),x=c(15.95,56.4,70.5,15.6,0)*FA)
tr <- merge(sp,rm,by="arm"); tr[,txt:=c("OSM 2.26.1"="OSM","AGM 8.42"="AGM","FVS-NE default"="FVS-NE default","FVS-NE calibrated (BAMAX split)"="FVS-NE calibrated","FVS-ACD 14.4"="FVS-ACD 14.4")[arm]]
cat("tradeoff:\n"); print(tr[,.(arm,x=round(x,2),w=round(w,2))])
tr[,arm:=factor(arm,levels=KEY)]
pt <- ggplot(tr,aes(x,w,colour=arm,label=txt)) + geom_point(size=7) + geom_text_repel(size=7,fontface="bold",box.padding=.6,seed=2,segment.colour=NA) + scale_colour_manual(values=COL) +
  scale_x_continuous(limits=c(-1,19)) + scale_y_continuous(limits=c(0,NA)) +
  labs(x=expression(Strata~RMSE~vs~14.4~(m^2~ha^-1)),y=expression(Plot~spread~at~year~100~(m^2~ha^-1)),caption=wrp("Plot spread: mean over 13 strata of the plot 10th to 90th percentile width at year 100. Descriptive summaries of fixed runs; no interval drawn. 14.4 is the reference (RMSE 0).",95)) + tv(16)
sv(pt,"V10_tradeoff.png",9.43,5.3)
# hand-off diagram
nd <- data.table(x=c(1.2,3.6,6.0,3.6),y=c(2.2,2.2,2.2,.7),lab=c("Ryan Smith\nESI vs CSI,\nSDImax summary","Bruce Carroll\nCalibrate to CFI,\nsend AGM versions","15 Jan review\n9:00 to 10:00","Ben Rice\nAGM and v14\nvs FIA data"),fill=c("#3b8bc2",AC,G,"#c5a55a"))
ar <- data.table(x=c(2.3,4.7,4.7),xe=c(2.5,4.9,5.0),y=c(2.2,2.2,.9),ye=c(2.2,2.2,1.8))
ph <- ggplot() + geom_rect(data=nd,aes(xmin=x-1.05,xmax=x+1.05,ymin=y-.6,ymax=y+.6,fill=fill)) + geom_text(data=nd,aes(x,y,label=lab),colour="white",size=7.5,fontface="bold",lineheight=1.05) +
  geom_segment(data=ar,aes(x=x,xend=xe,y=y,yend=ye),arrow=arrow(length=unit(.22,"in"),type="closed"),linewidth=1.6,colour="#33403a") + scale_fill_identity() + xlim(.1,7.2) + ylim(0,3) + theme_void() + theme(plot.margin=margin(6,6,6,6))
sv(ph,"V13_handoffs.png",W,H)
cat("v2 done\n")
