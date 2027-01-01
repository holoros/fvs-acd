import sys, itertools, pandas as pd, numpy as np
from multiprocessing import Pool
sys.path.insert(0,'.')
from fvsne_lib import *
M=pd.read_csv('silc_cfi_longhorizon_pairs_v16.csv')
BAI=[1.0]; MOR=[1.0]; BMX=[None,150.0,170.0,200.0,230.0]
def one(a):
    i,(bai,mor,bmx) = a
    pr=M.iloc[i]; td=pd.read_csv(pr.tree_list_file)
    ti=pd.DataFrame(dict(stand_id='CFI',plot_id=1,tree_id=range(len(td)),tree_count=td.EXPF,species=td.SPCD.astype(str),diameter=td.DBH,ht=td.HT.fillna(0),crratio=40))
    si=dict(stand_id='CFI',variant='NE',inv_year=int(pr.YEAR_PREV),latitude=46.46,longitude=-68.43,region=9,forest=0,district=0,basal_area_factor=0.0,inv_plot_size=1.0,brk_dbh=999.0,num_plots=1,age=60,aspect=0,slope=5,elevft=1000.0,site_species=12,site_index=42.0,state=23,county=21,forest_type=121,sam_wt=1.0)
    x=run(si,ti,extras(baimult=bai,mortmult=mor,bamax=bmx),int(pr.PERIOD_YR),1)
    if x is None or len(x)<2: return None
    e=x.iloc[-1]
    return dict(i=i,baimult=bai,mortmult=mor,bamax=bmx or 0,ba_pred=float(e.BA),tpa_pred=float(e.Tpa),qmd_pred=float(e.QMD),ba_obs=pr.BA_CURR_FT2AC,ba_prev=pr.BA_PREV_FT2AC,tpa_obs=pr.TPA_CURR,tpa_prev=pr.TPA_PREV,yrs=pr.PERIOD_YR)
if __name__=='__main__':
    jobs=[(i,(b,m,x)) for b,m,x in itertools.product(BAI,MOR,BMX) for i in range(len(M))]
    with Pool(2) as p: R=[r for r in p.map(one,jobs,chunksize=8) if r]
    D=pd.DataFrame(R); D.to_csv('out/cfi_bamax_plot.csv',index=False)
    g=[]
    for (b,m,x),d in D.groupby(['baimult','mortmult','bamax']):
        e=d.ba_pred-d.ba_obs
        g.append(dict(baimult=b,mortmult=m,bamax=x,n=len(d),ba_bias_pct=100*e.mean()/d.ba_obs.mean(),ba_rmse=np.sqrt((e**2).mean()),
          dba_obs=(d.ba_obs-d.ba_prev).mean(),dba_pred=(d.ba_pred-d.ba_prev).mean(),tpa_bias_pct=100*(d.tpa_pred-d.tpa_obs).mean()/d.tpa_obs.mean(),
          qmd_bias_pct=100*(d.qmd_pred-np.sqrt(d.ba_obs/d.tpa_obs/0.005454154)).mean()/np.sqrt(d.ba_obs/d.tpa_obs/0.005454154).mean()))
    G=pd.DataFrame(g).round(2); G.to_csv('out/cfi_bamax_summary.csv',index=False); print(G.to_string())
