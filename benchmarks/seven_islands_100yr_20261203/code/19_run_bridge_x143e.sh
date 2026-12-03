#!/bin/bash
# FVS-ACD 14.3 as adopted 30 Nov 2026 (dyne = A8 mortality ln5 + D3e + H4d + CR switch, 14.2 diameter multiplier off) on the Seven Islands plots,
# 100 years, ingrowth cut point 0 and 5 cm minimum, brms SDImax cap on. Copy of 09_run_bridge_x143.sh with the dyne switches and noG multiplier file.
# usage: 19_run_bridge_x143e.sh RUN CAP(0|1) SHARD NSHARD [LIMIT]
set -u
RUN=$1; CAP=$2; SH=$3; NS=$4; LIM=${5:-0}; ARM=x143m1l5e; LREF=1.6094379124341003
R=~/restricted/silc_agmbench_gapfill_20261117; J=~/jobs/silc_agmbench_100yr_20261117; A=~/fvsacd142/state/work/arms
B=$R/batch/$RUN/b$SH; mkdir -p $B; i=0; n=0
for k in $(ls $R/keys/c5/*.key | sort); do
  if [ $((i % NS)) -eq $SH ]; then [ "$LIM" -gt 0 ] && [ $n -ge "$LIM" ] && break; cp -n $k $B/; n=$((n+1)); fi; i=$((i+1))
done
export SILC_INGROWTH=Yes SILC_MINDBH=1.9685 SILC_CUT=0 V_ARM=$ARM V_ARMDIR=$A/$ARM V_CAPTURE= V_MAXRUNS=300
export V_X142=~/fvsacd142/state/work/x142/x142_gseq_noG.csv V_SDIB=$R/silc_sdib.csv V_ECO=$R/silc_eco.csv
unset V_X142_FOLDMAP V_X142_CUT V_TREEMORT V_LREF V_SDICAP V_DHT V_DG V_CR V_DGC V_DGD V_DHTD V_M9 V_DGE V_DHTE V_JUR ACD_JURIS
export V_TREEMORT=1 V_LREF=$LREF V_CR=1 V_DGE=1 V_DHTD=1
[ "$CAP" = 1 ] && export V_SDICAP=1
undone(){ c=0; for k in $B/*.key; do [ -f ${k%.key}/DONE ] || c=$((c+1)); done; echo $c; }
left=$(undone); echo "start $RUN b$SH keys $n undone $left $(date -Iseconds)"
while [ "$left" -gt 0 ]; do
  Rscript $J/bridge_silc3.R $B >> $R/batch/$RUN/b$SH.rout 2>&1
  now=$(undone); [ "$now" -ge "$left" ] && break; left=$now
done
echo "end $RUN b$SH undone $(undone) $(date -Iseconds)"
