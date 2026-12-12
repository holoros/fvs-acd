suppressMessages(library(ggplot2))
A <- read.csv("out/ne_variants_strata_curves.csv", check.names=FALSE)
keep <- c("OSM 2.26.1","FVS-ACD 14.4 + SDImax cap","FVS-NE default","FVS-NE brms SDImax","FVS-NE BAMAX 0.40 SDImax","FVS-NE brms SDImax + BAI x0.9 + mort x1.5")
cols <- setNames(c("#3b8bc2","#1a3d28","#d1495b","#e08a3c","#8e6bbf","#c5a55a"), keep)
foc <- c("H3C-N","H3B-N","S2A-N","H4B-N","S3B-N","S3D-P")
npl <- unique(A[A$year==0 & A$arm==keep[1], c("stratum","n_plots")]); lab <- setNames(sprintf("%s (n = %d plots)", npl$stratum, npl$n_plots), npl$stratum)[foc]
d <- A[A$arm %in% keep & A$stratum %in% foc,]; d$arm <- factor(d$arm, keep); d$stratum <- factor(d$stratum, foc)
th <- theme_bw(base_size=11) + theme(panel.grid.minor=element_blank(), panel.grid.major=element_line(colour="#e3e8ec"),
  strip.background=element_rect(fill="#1a3d28", colour=NA), strip.text=element_text(colour="white", face="bold"),
  legend.position="bottom", legend.title=element_blank(), panel.border=element_rect(colour="#7f8c8d"))
p <- ggplot(d, aes(year, ba, colour=arm, linewidth=arm)) + geom_line() + facet_wrap(~stratum, ncol=3, scales="free_y", labeller=as_labeller(lab)) +
  scale_colour_manual(values=cols) + scale_linewidth_manual(values=setNames(c(.8,1.2,1.2,.8,.8,.8), keep)) +
  labs(x="Years from inventory", y=expression(paste("Basal area (ft"^2, " ac"^-1, ")"))) + th + guides(colour=guide_legend(nrow=2), linewidth="none")
ggsave("out/fig14_fvsne_calibration_by_strata.png", p, width=11, height=7.5, dpi=300, device="png", type="cairo", bg="white")
s <- read.csv("out/ne_variants_delta_vs_default.csv"); s <- s[grepl("FVS-NE", s$arm) & !grepl("original", s$arm) & s$arm!="FVS-NE default",]
s$grp <- ifelse(grepl("SI x", s$arm), "Site index", ifelse(grepl("SDImax x", s$arm), "Max SDI scale", "brms max SDI plus multipliers"))
s$arm <- sub("FVS-NE ", "", s$arm); s$arm <- factor(s$arm, s$arm[order(s$d_ba100)])
q <- ggplot(s, aes(d_ba100, arm, fill=grp)) + geom_col(width=.7) + geom_vline(xintercept=0, colour="#2c3e50") +
  scale_fill_manual(values=c("Site index"="#3b8bc2","Max SDI scale"="#d1495b","brms max SDI plus multipliers"="#1a3d28")) +
  labs(x=expression(paste("Change in year-100 basal area vs default (ft"^2, " ac"^-1, ")")), y=NULL) + th
ggsave("out/fig15_fvsne_sensitivity_y100.png", q, width=9, height=5.5, dpi=300, device="png", type="cairo", bg="white")
cat("ok\n")
