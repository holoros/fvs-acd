import sqlite3, subprocess, tempfile, math
from pathlib import Path
import numpy as np, pandas as pd
FVSNE = Path.home()/'jobs/fvs-build-9c99ff1/bin-v1_9c99ff1_fb/FVSne'
def card(kw, *f):  # fixed 10-col FVS keyword card
    return kw.ljust(10) + "".join(str(x).rjust(10) for x in f)
KEY = '''STDIDENT
{sid}
DATABASE
DSNIN
{db}
DSNOUT
{db}
STANDSQL
SELECT * FROM fvs_standinit WHERE stand_id = '%StandID%'
ENDSQL
TREESQL
SELECT * FROM fvs_treeinit WHERE stand_id = '%StandID%'
ENDSQL
END
DATABASE
SUMMARY            2
END
{tcard}
{ncard}
{extra}
PROCESS
STOP
'''
def extras(sdimax=None, baimult=1.0, mortmult=1.0, htgmult=1.0, pct_lo=None, pct_hi=None, bamax=None):
    k = []
    if sdimax and (pct_lo or pct_hi): k.append(card("SDIMAX", "ALL", f"{sdimax:.1f}", pct_lo if pct_lo else 55, pct_hi if pct_hi else 85))
    elif sdimax: k.append(card("SDIMAX", "ALL", f"{sdimax:.1f}"))
    if baimult != 1.0: k.append(card("BAIMULT", 0, "ALL", f"{baimult:.4f}"))
    if mortmult != 1.0: k.append(card("MORTMULT", 0, "ALL", f"{mortmult:.4f}", 0, 999))
    if htgmult != 1.0: k.append(card("HTGMULT", 0, "ALL", f"{htgmult:.4f}"))
    if bamax: k.append(card("BAMAX", f"{bamax:.1f}"))
    return "\n".join(k)
def run(si_row, ti, extra, ncyc, clen=5):
    sid = si_row['stand_id']
    with tempfile.TemporaryDirectory(prefix='nevar_') as d:
        d = Path(d); db = d/'f.db'
        with sqlite3.connect(db) as c:
            pd.DataFrame([si_row]).to_sql('fvs_standinit', c, index=False); ti.to_sql('fvs_treeinit', c, index=False)
        (d/'run.key').write_text(KEY.format(sid=sid, db=db, tcard=card('TIMEINT',0,clen), ncard=card('NUMCYCLE',ncyc), extra=extra))
        r = subprocess.run([str(FVSNE), '--keywordfile=run.key'], cwd=d, capture_output=True, text=True, timeout=600)
        try:
            with sqlite3.connect(db) as c: x = pd.read_sql_query('select * from FVS_Summary2', c)
        except Exception as e:
            return None
        return x
