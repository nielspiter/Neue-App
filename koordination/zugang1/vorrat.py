import os,re,glob
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','aufgaben'))
fertig=' '.join(os.path.basename(f) for f in glob.glob('fertig/*.md'))
inarb=' '.join(os.path.basename(f) for f in glob.glob('in-arbeit/*.md'))
free=[];wait=[]
for f in sorted(glob.glob('offen/*.md')):
    if 'LIESMICH' in f: continue
    t=open(f).read(); m=re.search(r'\| Abhängigkeiten \| (.*?) \|',t); d=m.group(1) if m else ''
    ids=re.findall(r'\b([A-Z]{2}-\d{4}|A-2026-12-05-\d+)\b',d)
    ok=all(i in fertig or (i in inarb and 'Sammelzweig' in t) for i in ids)
    if 'nicht vor 9.12' in d: ok=False
    short=re.findall(r'\b(?:ZK|HG|WW)-\d\b',d)
    for x in short:
        pre,n=x.split('-');n=int(n)+{'WW':1,'HG':2,'ZK':3}[pre];lid='%s-%04d'%(pre,n)
        ids.append(x)
        if not (lid in fertig or (lid in inarb and 'Sammelzweig' in t)): ok=False
    b=os.path.basename(f)
    if b.startswith('VORSCHLAG') or b.startswith('A-2026-12-05-18'): ok=False
    (free if ok else wait).append(os.path.basename(f)+(' <- '+','.join(ids) if ids else ''))
print('SOFORT',len(free)); [print(' ',x) for x in free]
print('WARTEN',len(wait)); [print(' ',x) for x in wait]
