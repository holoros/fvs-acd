#!/bin/bash
# usage: sens144.sh RUN KEYS_DIR SDIB_CSV SHARD NSHARD [LIMIT]   (14.4 arm x144m4, existing ingrowth, brms SDImax cap, H4d; same switches as the G3 run g3dsilc_i0)
cd ~/perseus_me && source run/env.sh >/dev/null 2>&1
F=~/fvsacd142; W=$F/state/work/x142; J=~/jobs/silc_agmbench_100yr_20261117; LN5=1.6094379124341003
export XG=$W/x142_gseq_noG.csv CR=1 DGE=1 DHTD=1; unset DHTE V_ING144
export KEYS=$2 SDIB=$3
cd $J
exec bash ~/jobs/silc_strata_curves_20261211/run144_sens.sh $1 x144m4 1 $LN5 1 $4 $5 ${6:-0}
