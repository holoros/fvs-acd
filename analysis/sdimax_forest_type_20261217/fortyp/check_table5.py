# Verify every Table 5 string in fia_forest_type.R against the paper text (a.txt)
import re
txt=open('/home/aaron/jobs/silc_fia_fortyp_20261217/a.txt').read()
flat=re.sub(r'\s+','',txt)
src=open('fia_forest_type.R').read()
blk=src[src.index('T5 <- c('):src.index('G5 <-')]
items=re.findall(r'(\w+) = "([^"]+)"',blk)
miss=[];n=0
for k,v in items:
    n+=1
    if re.sub(r'\s+','',v) not in flat: miss.append((k,v))
print(n,'strings checked; not found verbatim in paper text:',miss)
