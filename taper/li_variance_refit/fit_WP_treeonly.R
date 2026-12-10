suppressMessages(library(nlme))
args <- commandArgs(trailingOnly=TRUE); SP <- args[1]
KozakExp02	<-	function (DHT, HT, DBHO, a0, a1, a2, b1, b2, b3, b4, b5, b6)
	{
        p = 1.3/HT
    		z = DHT/HT
    		Xi = (1 - z^(1/3))/(1 - p^(1/3))
    		Qi = 1 - z^(1/3)
    		y = (a0 * (DBHO^a1) * (HT^a2)) * Xi^(b1 * z^4 + b2 * (exp(-DBHO/HT)) +
        		b3 * Xi^0.1 + b4 * (1/DBHO) + b5 * HT^Qi + b6 * Xi)
    		return(y)
	}
	
KozakExp02a	<-	function (DHT, HT, DBHO, Planted, a0, a1, a2, b1, b2, b3, b4, b5, b6 ,b7)
	{
        p = 1.3/HT
    		z = DHT/HT
    		Xi = (1 - z^(1/3))/(1 - p^(1/3))
    		Qi = 1 - z^(1/3)
    		y = (a0 * (DBHO^a1) * (HT^a2)) * Xi^(b1 * z^4 + b2 * (exp(-DBHO/HT)) +
        		b3 * Xi^0.1 + b4 * (1/DBHO) + b5 * HT^Qi + b6 * Xi + b7*Planted)
    		return(y)
	}

SW.taper <- read.csv('SoftwoodTaper2.csv', stringsAsFactors=FALSE)
set.seed(20261210)
SW.taper$dob <- suppressWarnings(as.numeric(SW.taper$dob)); SW.taper$dib <- suppressWarnings(as.numeric(SW.taper$dib))
SW.taper$Loc <- trimws(SW.taper$Loc); SW.taper$TreeID <- paste(SW.taper$Loc, SW.taper$TreeID)
SW.taper$DHT <- jitter(SW.taper$DHT)
SW.taper$Planted <- ifelse(SW.taper$sourceID=='AdamNB',1,0)
t0 <- Sys.time()
fit <- nlme(dob~KozakExp02(DHT,HT,DBHO,a0,a1,a2,b1,b2,b3,b4,b5,b6),
                    	data=SW.taper,
			  	            fixed=a0+a1+a2+b1+b2+b3+b4+b5+b6~1,
			  	            random=a0+b3~1|TreeID,
                    	correlation=corCAR1(0.7,form=~DHT|TreeID),
                    	weights=varPower(0.037,~jitter(DHT)),
                    	start=c(a0=1.02,a1=0.985,a2=0.015,b1=0.37,b2=-0.7512,b3=0.354,b4=3.85,b5=0.107,b6=-0.5131),
                    	subset=SPEC==SP,
                    	na.action=na.omit,
             		control=nlmeControl(returnObject=TRUE,maxIter=100,msMaxIter=200))

rt <- as.numeric(difftime(Sys.time(), t0, units='mins'))
m <- fit
dir.create('out', showWarnings=FALSE)
saveRDS(m, file.path('out', paste0(SP,'_nlme.rds')))
vc <- VarCorr(m)
vcdf <- data.frame(species=SP, term=rownames(vc), variance=suppressWarnings(as.numeric(vc[,1])), sd=suppressWarnings(as.numeric(vc[,2])), corr=if(ncol(vc)>=3) vc[,3] else NA, stringsAsFactors=FALSE)
write.csv(vcdf, file.path('out', paste0(SP,'_varcorr.csv')), row.names=FALSE)
fx <- fixef(m)
extra <- data.frame(species=SP, sigma=m$sigma, residual_variance=m$sigma^2,
  car1_phi=tryCatch(unname(coef(m$modelStruct$corStruct, unconstrained=FALSE)), error=function(e) NA),
  varpower_delta=tryCatch(unname(coef(m$modelStruct$varStruct, unconstrained=FALSE)), error=function(e) NA),
  nobs=m$dims$N, ngroups=paste(m$dims$ngrps, collapse='/'), runtime_min=rt, converged=TRUE)
write.csv(extra, file.path('out', paste0(SP,'_extra.csv')), row.names=FALSE)
write.csv(data.frame(species=SP, param=names(fx), est=as.numeric(fx)), file.path('out', paste0(SP,'_fixef.csv')), row.names=FALSE)
writeLines(capture.output(summary(m)), file.path('out', paste0(SP,'_summary.txt')))
writeLines(capture.output(sessionInfo()), file.path('out', 'sessionInfo.txt'))
cat('done', SP, 'minutes', rt, '\n')
