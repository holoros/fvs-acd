#!/bin/bash
# FVS-ACD 14.3 arms on the Seven Islands plots, 100 years, ingrowth cut point 0 and 5 cm minimum.
# usage: 09_run_bridge_x143.sh RUN ARM TREEMORT(0|1) LREF CAP(0|1) SHARD NSHARD [LIMIT]
set -u
RUN=$1; ARM=$2; TM=$3; LREF=$4; CAP=$5; SH=$6; NS=$7; LIM=${8:-0}
R=~/restricted/silc_agmbench_gapfill_20261117; J=~/jobs/silc_agmbench_100yr_20261117; A=~/fvsacd142/state/work/arms
B=$R/batch/$RUN/b$SH; mkdir -p $B; i=0; n=0
for k in $(ls ${KEYS:-$R/keys/c5}/*.key | sort); do
  if [ $((i % NS)) -eq $SH ]; then [ "$LIM" -gt 0 ] && [ $n -ge "$LIM" ] && break; cp -n $k $B/; n=$((n+1)); fi; i=$((i+1))
done
export SILC_INGROWTH=Yes SILC_MINDBH=1.9685 SILC_CUT=0 V_ARM=$ARM V_ARMDIR=$A/$ARM V_CAPTURE= V_MAXRUNS=300
export V_X142=~/fvsacd142/state/work/x142/x142_gseq.csv V_SDIB=${SDIB:-$R/silc_sdib.csv} V_ECO=$R/silc_eco.csv
unset V_X142_FOLDMAP V_X142_CUT V_TREEMORT V_LREF V_SDICAP
[ "$TM" = 1 ] && export V_TREEMORT=1 V_LREF=$LREF
[ "$CAP" = 1 ] && export V_SDICAP=1
unset V_CR V_DGE V_DHTE V_DHTD
[ "${CR:-0}" = 1 ] && export V_CR=1
[ "${DGE:-0}" = 1 ] && export V_DGE=1   # 2026-12-08 same switches as 12b, for the 14.4 gates
[ "${DHTE:-0}" = 1 ] && export V_DHTE=1
[ "${DHTD:-0}" = 1 ] && export V_DHTD=1   # 2026-12-09 H4d, the height equation 14.3 shipped with
[ -n "${XG:-}" ] && export V_X142=$XG
undone(){ c=0; for k in $B/*.key; do [ -f ${k%.key}/DONE ] || c=$((c+1)); done; echo $c; }
left=$(undone); echo "start $RUN b$SH keys $n undone $left $(date -Iseconds)"
while [ "$left" -gt 0 ]; do
  Rscript $J/bridge_silc3.R $B >> $R/batch/$RUN/b$SH.rout 2>&1
  now=$(undone); [ "$now" -ge "$left" ] && break; left=$now
done
echo "end $RUN b$SH undone $(undone) $(date -Iseconds)"
