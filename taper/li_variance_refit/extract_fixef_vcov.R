# Fixed effect variance-covariance matrices of the Li taper refits (long format)
suppressMessages(library(nlme))
cfg <- rbind(
  data.frame(sp=c('BF','BS','WS','RS','NS','JP','RP','EH','WC'), dir='out'),
  data.frame(sp=c('SM','RM','YB','PB','SB','RO','QA','BC','AB','GB','WA','GA','BP','BT'), dir='out_hw'),
  data.frame(sp='WP', dir='v_wp_v3/out'), data.frame(sp='TA', dir='v_ta3/out'))
res <- list()
for (i in seq_len(nrow(cfg))) {
  f <- file.path(cfg$dir[i], paste0(cfg$sp[i], '_nlme.rds'))
  m <- readRDS(f); V <- vcov(m); nm <- rownames(V)
  g <- expand.grid(row=seq_along(nm), col=seq_along(nm))
  res[[i]] <- data.frame(species=cfg$sp[i], param_row=nm[g$row], param_col=nm[g$col], covariance=V[cbind(g$row, g$col)], estimate_row=fixef(m)[nm[g$row]])
}
out <- do.call(rbind, res); rownames(out) <- NULL
write.csv(out, 'li_taper_fixef_vcov_DRAFT.csv', row.names=FALSE)
cat(nrow(out), 'rows,', length(unique(out$species)), 'species\n')
