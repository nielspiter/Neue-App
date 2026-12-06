import json,glob
FB=["Zum Fragebogen","https://claude.ai/artifact/BffxDx4sMr9bX7HM8BgENY"]
T=[]
for f in sorted(glob.glob('seed/taetigkeiten*.json')):
    L=json.load(open(f)); ch=False
    for t in L:
        if t['wer']=='niels' and not t.get('links') and any(w in (t['titel']+t.get('was','')) for w in ['Fragebogen','ankreuzen','Ja zu','Ja zum']):
            t['links']=[FB]; ch=True
    if ch: json.dump(L,open(f,'w'),ensure_ascii=False,indent=1)
    T+=L
p='portfolio-plan.html';s=open(p).read()
i=s.index('const TAT='); j=s.index(';\n',i)
s=s[:i]+'const TAT='+json.dumps(T,ensure_ascii=False).replace('<','\\u003c')+s[j:]
import os
A={}
if os.path.exists('seed/astra-empfehlungen.json'): A=json.load(open('seed/astra-empfehlungen.json'))
i=s.index('const ASTRA='); j=s.index(';\n',i)
s=s[:i]+'const ASTRA='+json.dumps(A,ensure_ascii=False).replace('<','\\u003c')+s[j:]
fb=sorted(glob.glob('/mnt/project-files/entscheidungen/bogen-runde-*.json'),key=lambda f:int(f.split('-')[-1].split('.')[0]))[-1]
FBD=json.load(open(fb)); FBD={'runde':FBD.get('runde'),'fragen':FBD['fragen']}
i=s.index('const FBK='); j=s.index(';\n',i)
s=s[:i]+'const FBK='+json.dumps(FBD,ensure_ascii=False).replace('<','\\u003c')+s[j:]
open(p,'w').write(s)
print(len(T),sorted({t['app'] for t in T}))
