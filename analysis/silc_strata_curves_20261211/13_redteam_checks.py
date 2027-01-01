import pandas as pd, numpy as np, os
R=os.path.expanduser('~/restricted/silc_agmbench_gapfill_20261117'); res=R+'/results/'
P=pd.read_csv(R+'/plots.csv')[['PLOT_ID','Matrix']].set_index('PLOT_ID'); B=pd.read_csv(R+'/silc_sdib.csv'); B['pid']=B.sid.str[1:].astype(int); smx=B.set_index('pid').sdimax/2.471054
def ld(p,cols=('plot_id','year_offset','ba_ft2ac')):
    d=pd.read_csv(p); return d
out=[]
ref=ld(res+'g3dsilc_i0.csv'); r100=ref[ref.year_offset==100].set_index('plot_id').ba_ft2ac
print('14.4 ref y100 mean',round(r100.mean(),2),'n',len(r100))
for k in ['sens_sdi085','sens_sdi115','sens_csi090','sens_csi110']:
    d=ld(res+k+'.csv'); y=d[d.year_offset==100].set_index('plot_id').ba_ft2ac
    print(k,'n',len(y),'y100',round(y.mean(),2),'delta paired',round((y-r100.reindex(y.index)).mean(),2),'plots w/ NaN',int(y.isna().sum()),'neg ba',int((d.ba_ft2ac<0).sum()))
# BAMAX arms
for k,c in [('ne_bam040',.40),('ne_bam045',.45),('ne_base',None)]:
    d=pd.read_csv(res+'ne_cal/'+k+'.csv'); d=d[d.year_offset.isin(range(0,101,5))]
    y=d[d.year_offset==100]; print(k,'y100 mean',round(y.ba_ft2ac.mean(),2),'n',y.plot_id.nunique(),'rows/plot',d.groupby('plot_id').size().unique())
    if c:
        cap=(c*smx).reindex(d.plot_id).to_numpy(); d=d.assign(cap=cap); later=d[d.year_offset>0]
        print('  max(ba/cap) after yr0',round((later.ba_ft2ac/later.cap).max(),3),' share rows > cap*1.001',round(((later.ba_ft2ac>later.cap*1.001).mean()),4))
        print('  yr0 plots above cap',int((d[d.year_offset==0].ba_ft2ac>d[d.year_offset==0].cap).sum()),'of',d[d.year_offset==0].plot_id.nunique())
# spruce strata peak BA default NE and first-5yr drops
d=pd.read_csv(res+'ne_cal/ne_base.csv'); d['s']=P.loc[d.plot_id,'Matrix'].to_numpy()
pk=d.groupby(['s','plot_id']).ba_ft2ac.max().groupby('s').mean(); print('default NE mean peak BA by stratum'); print(pk.round(0).loc[['S2A-N','S3B-N','S3D-P']].to_dict())
for k,f in [('14.4',res+'g3dsilc_i0.csv')]:
    d=pd.read_csv(f); d['s']=P.loc[d.plot_id,'Matrix'].to_numpy(); g=d[d.year_offset.isin([0,5])].pivot_table(index=['s','plot_id'],columns='year_offset',values='ba_ft2ac'); print('14.4 mean 5-yr BA change spruce',(g[5]-g[0]).groupby('s').mean().round(1).loc[['S2A-N','S3B-N','S3D-P']].to_dict())
# row-shuffle (F14) on strata mean
d=pd.read_csv(res+'ne_cal/ne_bam040.csv'); y=d[d.year_offset==100].copy(); y['s']=P.loc[y.plot_id,'Matrix'].to_numpy()
a=y.groupby('s').ba_ft2ac.mean(); b=y.sample(frac=1,random_state=1).groupby('s').ba_ft2ac.mean(); print('shuffle max diff',float((a-b).abs().max()))
