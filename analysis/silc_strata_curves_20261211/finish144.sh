#!/bin/bash
cd ~/jobs/silc_strata_curves_20261211; R=~/restricted/silc_agmbench_gapfill_20261117
while true; do
  left=0; for r in sens_sdi085 sens_sdi115 sens_csi090 sens_csi110; do n=$(ls $R/batch/$r/b*/P*.key 2>/dev/null | wc -l); left=$((left+525-n)); for k in $R/batch/$r/b*/P*.key; do [ -f ${k%.key}/DONE ] || left=$((left+1)); done; done
  echo "$(date -Iseconds) undone $left"; [ "$left" -eq 0 ] && break; sleep 600
done
for r in sens_sdi085 sens_sdi115 sens_csi090 sens_csi110; do python3 ~/jobs/silc_agmbench_100yr_20261117/04_collate_bridge.py $r $r; done
python3 09_sens144_assess.py > sens144_assess.log 2>&1; echo FINISHED $(date -Iseconds)
