suppressMessages({library(ggplot2)})
A <- read.csv("out/strata_curves.csv", check.names=FALSE)
arms <- c("OSM 2.26.1","AGM 8.42","FVS-NE","FVS-ACD 12.5.2 production","FVS-ACD 14.3 + SDImax cap","FVS-ACD 14.4 + SDImax cap")
cols <- setNames(c("#3b8bc2","#c5a55a","#d1495b","#8e6bbf","#6aa84f","#1a3d28"), arms)
A$arm <- factor(A$arm, arms)
foc <- c("H3C-N","H3B-N","S2A-N","H4B-N","S3B-N","S3D-P")
npl <- unique(A[A$year==0 & A$arm==arms[1], c("stratum","n_plots","n_stands")])
lab <- setNames(sprintf("%s (n = %d plots)", npl$stratum, npl$n_plots), npl$stratum)
A <- A[A$stratum %in% foc,]; A$stratum <- factor(A$stratum, foc)
lab6 <- lab[foc]
th <- theme_bw(base_size=11) + theme(panel.grid.minor=element_blank(), panel.grid.major=element_line(colour="#e3e8ec"),
  strip.background=element_rect(fill="#1a3d28", colour=NA), strip.text=element_text(colour="white", face="bold"),
  legend.position="bottom", legend.title=element_blank(), panel.border=element_rect(colour="#7f8c8d"))
ba_l <- expression(paste("Basal area (ft"^2, " ac"^-1, ")")); v_l <- expression(paste("Volume (ft"^3, " ac"^-1, ")"))
mai_l <- expression(paste("Net MAI (ft"^3, " ac"^-1, " yr"^-1, ")")); pai_l <- expression(paste("PAI (ft"^3, " ac"^-1, " yr"^-1, ")"))
yr_l <- "Years from inventory"
curve <- function(d, y, ylab, ribbon=TRUE, file, w=11, h=7.5) {
  d <- d[!is.na(d[[y]]),]; d$arm <- droplevels(d$arm)
  p <- ggplot(d, aes(year, .data[[y]], colour=arm, fill=arm)) +
    {if (ribbon) geom_ribbon(aes(ymin=.data[[paste0(y,"_lo95")]], ymax=.data[[paste0(y,"_hi95")]]), alpha=.18, colour=NA)} +
    geom_line(linewidth=.8) + facet_wrap(~stratum, ncol=3, scales="free_y", labeller=as_labeller(lab6)) +
    scale_colour_manual(values=cols) + scale_fill_manual(values=cols) +
    labs(x=yr_l, y=ylab) + th + guides(colour=guide_legend(nrow=2))
  ggsave(file, p, width=w, height=h, dpi=300, device="png", type="cairo", bg="white")
}
curve(A, "ba_ft2ac", ba_l, TRUE, "out/fig7_ba_yield_by_strata.png")
curve(A, "mcuft_ac", v_l, TRUE, "out/fig8_volume_yield_by_strata.png")
Av <- A[A$year>0,]
curve(Av, "mai_mcuft_ac", mai_l, TRUE, "out/fig9_mai_by_strata.png")
curve(Av, "pai_mcuft_ac", pai_l, TRUE, "out/fig10_pai_by_strata.png")
curve(Av, "pai_ba_ft2ac", expression(paste("Basal area PAI (ft"^2, " ac"^-1, " yr"^-1, ")")), TRUE, "out/fig11_ba_pai_by_strata.png")
# within strata spread: p10-p90 and p25-p75 of plot BA, three arms
sp <- A[A$arm %in% arms[c(1,3,6)],]
p <- ggplot(sp, aes(year, colour=arm, fill=arm)) +
  geom_ribbon(aes(ymin=ba_ft2ac_p10, ymax=ba_ft2ac_p90), alpha=.15, colour=NA) +
  geom_ribbon(aes(ymin=ba_ft2ac_p25, ymax=ba_ft2ac_p75), alpha=.28, colour=NA) +
  geom_line(aes(y=ba_ft2ac_p50), linewidth=.8) + facet_wrap(~stratum, ncol=3, scales="free_y", labeller=as_labeller(lab6)) +
  scale_colour_manual(values=cols[arms[c(1,3,6)]]) + scale_fill_manual(values=cols[arms[c(1,3,6)]]) +
  labs(x=yr_l, y=ba_l) + th
ggsave("out/fig12_plot_spread_ba_by_strata.png", p, width=11, height=7.5, dpi=300, device="png", type="cairo", bg="white")
# year-100 box from quantiles
b <- A[A$year==100,]
p <- ggplot(b, aes(arm, fill=arm)) + geom_boxplot(aes(ymin=ba_ft2ac_p10, lower=ba_ft2ac_p25, middle=ba_ft2ac_p50, upper=ba_ft2ac_p75, ymax=ba_ft2ac_p90), stat="identity", colour="#2c3e50", width=.7) +
  facet_wrap(~stratum, ncol=3, scales="free_y", labeller=as_labeller(lab6)) + scale_fill_manual(values=cols) +
  labs(x=NULL, y=expression(paste("Year-100 basal area (ft"^2, " ac"^-1, ")"))) + th + theme(axis.text.x=element_blank(), axis.ticks.x=element_blank())
ggsave("out/fig13_y100_ba_spread_by_strata.png", p, width=11, height=7.5, dpi=300, device="png", type="cairo", bg="white")
cat("ok\n")
