suppressMessages({library(ggplot2);library(data.table)})
O<-"out"; tr<-fread(file.path(O,"sens144_strata_curves.csv")); s<-fread(file.path(O,"sens144_year100_by_strata.csv"))
arms<-c("14.4 reference","14.4 SDImax x0.85","14.4 SDImax x1.15","14.4 CSI x0.9","14.4 CSI x1.1")
cols<-setNames(c("#1a3d28","#d1495b","#3b8bc2","#e08a3c","#8e6bbf"),arms)
lt<-setNames(c("solid","solid","solid","dashed","dashed"),arms)
m<-tr[,.(ba=mean(ba),mcuft=mean(mcuft)),by=.(arm,year_offset)]; m[,arm:=factor(arm,arms)]
th<-theme_classic(base_size=10)+theme(strip.background=element_rect(fill="#1a3d28"),strip.text=element_text(colour="white",face="bold"),legend.position="bottom",plot.tag=element_text(face="bold"))
g<-function(y,yl) ggplot(m,aes(year_offset,get(y),colour=arm,linetype=arm))+geom_line(linewidth=.8)+scale_colour_manual(values=cols,name=NULL)+scale_linetype_manual(values=lt,name=NULL)+labs(x="Years from inventory",y=yl)+th
pa<-g("ba",expression("Basal area (ft"^2~"ac"^-1*")"))+labs(tag="A")+theme(legend.position="none")
pb<-g("mcuft",expression("Volume (ft"^3~"ac"^-1*")"))+labs(tag="B")+guides(colour=guide_legend(nrow=3),linetype=guide_legend(nrow=3))+theme(legend.position="right")
s[,arm:=factor(arm,arms)]
ord<-s[arm=="14.4 SDImax x1.15"][order(d_ba100)]$stratum
h<-function(a,tg,t) ggplot(s[arm%in%a],aes(factor(stratum,levels=ord),d_ba100,fill=arm))+geom_col(position="dodge")+coord_flip()+scale_fill_manual(values=cols,name=NULL)+geom_hline(yintercept=0)+labs(x=NULL,y=expression(Delta~"year-100 basal area (ft"^2~"ac"^-1*")"),tag=tg,title=t)+th
pc<-h(arms[2:3],"C","Maximum SDI x0.85, x1.15"); pd<-h(arms[4:5],"D","CSI x0.9, x1.1")
library(grid); 
if(requireNamespace("patchwork",quietly=TRUE)){f<-patchwork::wrap_plots(pa,pb,pc,pd,ncol=2)}else{f<-NULL}
if(is.null(f)){png(file.path(O,"fig16_fvsacd144_sensitivity.png"),w=11,h=8,units="in",res=300);grid.newpage();pushViewport(viewport(layout=grid.layout(2,2)));for(i in 1:4){print(list(pa,pb,pc,pd)[[i]],vp=viewport(layout.pos.row=(i-1)%/%2+1,layout.pos.col=(i-1)%%2+1))};dev.off()}else ggsave(file.path(O,"fig16_fvsacd144_sensitivity.png"),f,w=11,h=8,dpi=300)
cat("ok\n")
