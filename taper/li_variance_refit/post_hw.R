suppressMessages(library(nlme))
pub <- read.csv('LiWeiskittel2012Coefficients.csv')
sp <- c('SM','RM','YB','PB','SB','RO','QA','BC','AB','GB','WA','GA','BP','BT')
vcs <- list(); chk <- list()
for (s in sp) {
  f <- file.path('out_hw', paste0(s,'_nlme.rds')); if (!file.exists(f)) next
  m <- readRDS(f); vc <- VarCorr(m)
  pc <- tryCatch(unname(coef(m$modelStruct$corStruct, unconstrained=FALSE)), error=function(e) NA); if(is.null(pc)) pc<-NA; if(length(pc)==0) pc<-NA
  pv <- tryCatch(unname(coef(m$modelStruct$varStruct, unconstrained=FALSE)), error=function(e) NA); if(is.null(pc)) pc<-NA; if(length(pc)==0) pc<-NA
  vcs[[s]] <- data.frame(species=s, nobs=m$dims$N, trees=unname(m$dims$ngrps['TreeID']), locs=unname(m$dims$ngrps['Loc']),
    var_a0_Loc=as.numeric(vc[2,1]), var_b3_Loc=as.numeric(vc[3,1]), corr_Loc=if(ncol(vc)>=3) as.numeric(vc[3,3]) else 0,
    var_a0_Tree=as.numeric(vc[5,1]), var_b3_Tree=as.numeric(vc[6,1]), corr_Tree=if(ncol(vc)>=3) as.numeric(vc[6,3]) else 0,
    resid_var=m$sigma^2, resid_sd=m$sigma, car1_phi=pc[1], varpower_delta=pv[1])
  fx <- fixef(m); nm <- names(fx); r <- pub[pub[[1]]==s,]
  pn <- c('alpha0','alpha1','alpha2','beta1','beta2','beta3','beta4','beta5','beta6','beta7')
  est <- c(fx, if(length(fx)==9) b7=0)
  pubv <- if(nrow(r)) as.numeric(r[1,pn]) else rep(NA,10)
  chk[[s]] <- data.frame(species=s, param=pn, refit=as.numeric(est[1:10]), published=pubv, pct_diff=100*(as.numeric(est[1:10])-pubv)/abs(pubv))
}
write.csv(do.call(rbind,vcs),'li_hardwood_variance_components_refit.csv',row.names=FALSE)
write.csv(do.call(rbind,chk),'li_hardwood_fixef_check.csv',row.names=FALSE)
print(do.call(rbind,vcs), digits=3)
x <- do.call(rbind,chk); print(aggregate(abs(pct_diff)~species, x, function(v) round(c(median=median(v,na.rm=TRUE), max=max(v,na.rm=TRUE)),1)))
