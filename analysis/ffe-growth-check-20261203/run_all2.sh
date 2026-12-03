#!/bin/bash
# official-engine set: all plan runs sequentially (one fbq slot).
cd ~/jobs/fvs_ffe_check_20261203
export LD_LIBRARY_PATH=$PWD/engine_official:$LD_LIBRARY_PATH
for r in A0 A1 A2 A3 A4 A5s1 A5s2 A5s3 A5s4 A5s5; do
  echo "== $r $(date +%T)"; Rscript --vanilla drive_acd.R runs_off/$r $PWD/engine_official FVSne > runs_off/$r.drive.log 2>&1
done
for r in NE0 NE1; do
  echo "== $r $(date +%T)"; cd runs_off/$r
  for k in ME0*.key; do $OLDPWD/engine_official/FVSne --keywordfile=$k > ${k%.key}.fvs.log 2>&1; done; cd ../..
done
echo done
