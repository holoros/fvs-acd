import sys, math, pandas as pd, numpy as np
from pathlib import Path
from multiprocessing import Pool
sys.path.insert(0,'.'); sys.path.insert(0, str(Path.home()/'restricted/seven_islands_100yr_20261117'))
from fvsne_lib import *
import run_seven_islands_100yr as RS
R=Path.home()/'restricted/silc_agmbench_gapfill_20261117'; S=Path.home()/'restricted/seven_islands_100yr_20261117'
OUT=R/'results/ne_cal'; OUT.mkdir(exist_ok=True)
P=pd.read_csv(S/'plots.csv',dtype={'Stand':str}); T=pd.read_csv(S/'trees.csv',dtype={'STAND_ID':str})
G={int(k):RS.trees_for_plot(v) for k,v in T.groupby('PLOT_ID')}
SB=pd.read_csv(R/'silc_sdib.csv'); SB['plot_id']=SB.sid.str[1:].astype(int); SMX=(SB.set_index('plot_id').sdimax/2.471054).to_dict()   # per acre
# arm: (si_scale, sdimax_scale or None, baimult, mortmult)
ARMS={'ne_base':(1,None,1,1),'ne_si090':(0.9,None,1,1),'ne_si110':(1.1,None,1,1),
 'ne_sdi080':(1,0.8,1,1),'ne_sdi100':(1,1.0,1,1),'ne_sdi120':(1,1.2,1,1),
 'ne_sdi060':(1,0.6,1,1),'ne_sdi070':(1,0.7,1,1),'ne_sdi090':(1,0.9,1,1),'ne_sdi100_m15':(1,1.0,1,1.5),'ne_sdi100_b09':(1,1.0,0.9,1),'ne_sdi100_b09_m15':(1,1.0,0.9,1.5),'ne_sdi100_m20':(1,1.0,1,2.0),'ne_bam030':(1,1.0,1,1,0.30),'ne_bam035':(1,1.0,1,1,0.35),'ne_bam040':(1,1.0,1,1,0.40),'ne_bam045':(1,1.0,1,1,0.45),'ne_bamsplit':(1,1.0,1,1,'split')}
def one(a):
    arm,pid=a; sis,sds,bai,mor=ARMS[arm][:4]; bmx=ARMS[arm][4] if len(ARMS[arm])>4 else None; p=P[P.PLOT_ID==pid].iloc[0]; trees=G.get(int(pid),[])
    if bmx=='split': bmx=0.45 if str(p.Matrix).startswith('H') else 0.40
    if not trees: return []
    sid=f'P{int(pid)}'
    si=dict(stand_id=sid,variant='NE',inv_year=int(p.INV_YEAR),latitude=float(p.LATITUDE),longitude=float(p.LONGITUDE),region=9,forest=0,district=0,basal_area_factor=float(p.BASAL_AREA_FACTOR),inv_plot_size=500,brk_dbh=float(p.BRK_DBH),num_plots=1,age=60,aspect=0,slope=5,elevft=float(p.ElevationMeters)/0.3048,site_species=12,site_index=float(p.ClimateSiteIndexMeters)/0.3048*sis,state=23,county=21,forest_type=121,sam_wt=1.0)
    ti=pd.DataFrame([dict(stand_id=sid,plot_id=1,tree_id=x['tree_id'],tree_count=1,species=x['species'],diameter=x['diameter'],ht=x['ht'],crratio=40) for x in trees])
    x=run(si,ti,extras(sdimax=(SMX[pid]*sds if sds else None),baimult=bai,mortmult=mor,bamax=(SMX[pid]*bmx if bmx else None)),20,5)
    if x is None or len(x)<21: return []
    yr=pd.to_numeric(x.Year); off=(yr-yr.min()).round().astype(int)
    return [dict(plot_id=int(pid),stand_id=str(p.Stand),model=arm,year_offset=int(o),ba_ft2ac=float(v.BA),tpa=float(v.Tpa),qmd_in=float(v.QMD),mcuft_ac=float(v.MCuFt)) for o,(_,v) in zip(off,x.iterrows())]
if __name__=='__main__':
    arms=sys.argv[1:] or list(ARMS)
    jobs=[(a,int(p)) for a in arms for p in P.PLOT_ID]
    with Pool(8) as pool: rows=[r for rr in pool.imap_unordered(one,jobs,chunksize=4) for r in rr]
    D=pd.DataFrame(rows)
    for a,d in D.groupby('model'): d.to_csv(OUT/f'{a}.csv',index=False); print(a,d.plot_id.nunique(),'plots',round(d[d.year_offset==100].ba_ft2ac.mean(),1),'BA100',flush=True)
