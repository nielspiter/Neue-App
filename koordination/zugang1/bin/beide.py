# Löst einen Zusammenstoß in einer reinen Anhänge-Datei: beide Seiten behalten, fremde Zeilen zuerst.
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read().split('\n')
out=[];mine=[];theirs=[];mode=None
for l in s:
    if l.startswith('<<<<<<< '): mode='m'; continue
    if l.startswith('=======') and mode=='m': mode='t'; continue
    if l.startswith('>>>>>>> ') and mode=='t':
        out+=theirs+mine; mine=[];theirs=[];mode=None; continue
    (mine if mode=='m' else theirs if mode=='t' else out).append(l)
open(p,'w',encoding='utf-8').write('\n'.join(out))
