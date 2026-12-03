#!/usr/bin/env Rscript
# Seven Islands Bakuzis figures from bakz_out/ (stand-level trajectories, no identifiers). One 6-panel matrix per arm and a scorecard.
.libPaths(c("~/Rlib", .libPaths()))
suppressPackageStartupMessages({ library(ggplot2); library(dplyr); library(tidyr) })
O <- path.expand("~/jobs/silc_agmbench_100yr_20261117/dec02/bakz")
pal <- c("12" = "#D69500", "15" = "#007D5D", "18" = "#1475A2")
th <- theme_bw(base_size = 9) + theme(panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#E6ECEF", linewidth = 0.3),
  strip.background = element_rect(fill = "#1F4E3D", colour = NA), strip.text = element_text(colour = "white", face = "bold"),
  legend.position = "bottom", panel.border = element_rect(colour = "#1F4E3D"), plot.title = element_text(face = "bold", colour = "#1F4E3D"))
arms <- c(osm = "OSM 2.26.1", fvs_ne = "FVS-NE", prod = "ACD 12.5.2 production", x142 = "ACD 14.2 brms SDImax",
          l5 = "ACD 14.3 hazard ln5", l5m2 = "ACD 14.3 hazard ln5 + cap", l0 = "ACD 14.3 hazard L0", l0m2 = "ACD 14.3 hazard L0 + cap", x143e = "ACD 14.3 shipped (dyne) + cap")
r <- read.csv(file.path(O, "relations_by_arm.csv"))
sc <- r %>% transmute(arm, `HT monotone` = ht_monotone_pct, `HT site order` = ht_site_order_all_pct, `VOL site order` = vol_site_order_all_pct,
  `Sukachev` = sukachev_50_pct, `Reineke in band` = reineke_in_band_pct, `Eichhorn` = eichhorn_pass_pct, `Below brms SDImax` = 100 - stands_rd_brms_gt1_pct,
  `No late VOL decline` = 100 - vol_late_decline_pct) %>% pivot_longer(-arm, names_to = "relation", values_to = "pct") %>%
  mutate(arm = factor(arm, rev(arms)), relation = factor(relation, unique(relation)))
p <- ggplot(sc, aes(relation, arm, fill = pct)) + geom_tile(colour = "white") + geom_text(aes(label = round(pct)), size = 2.8) +
  scale_fill_gradient2(low = "#B2182B", mid = "#F7E9A0", high = "#1B7837", midpoint = 70, limits = c(0, 100), name = "Stands or trajectories passing (%)") +
  labs(x = NULL, y = NULL) + th + theme(axis.text.x = element_text(angle = 35, hjust = 1), legend.key.width = unit(1.2, "cm"))
ggsave(path.expand("~/jobs/silc_agmbench_100yr_20261117/dec02/final/fig6_bakuzis_scorecard.png"), p, width = 7.5, height = 4.6, dpi = 300, bg = "white")
cat("figures done\n")
