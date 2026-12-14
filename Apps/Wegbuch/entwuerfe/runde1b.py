import json,re
base=__import__('os').path.dirname(__import__('os').path.abspath(__file__))+'/'
d=json.load(open(base+'abstimmung_runde1_roh.json'))
W=[25,20,15,10,20,10]
sc=lambda p: sum(a*w for a,w in zip(p,W))/5
astra={
'eingang':{'C2':[4,3,2,4,5,3],'C3':[2,3,2,3,4,3],'C4':[5,5,5,4,4,4],'C5':[3,3,2,4,4,3]},
'einordnen':{'C2':[4,3,3,4,5,3],'C3':[4,4,3,4,3,4],'C4':[2,3,3,3,5,4],'C5':[5,4,4,4,4,4]},
'plus':{'C2':[4,3,4,4,4,3],'C3':[3,2,4,2,3,2],'C4':[5,5,4,4,4,4],'C5':[3,4,2,3,4,4]},
'fahrten':{'C2':[5,3,2,4,5,3],'C3':[3,4,4,4,3,5],'C4':[2,2,3,3,4,2],'C5':[3,2,2,4,4,2]},
'bericht':{'C2':[5,4,1,4,5,3],'C3':[4,1,2,5,3,3],'C4':[2,3,1,3,3,4],'C5':[3,4,4,4,3,5]},
'mehr':{'C2':[5,3,3,4,5,3],'C3':[3,4,2,4,3,5],'C4':[3,4,4,3,2,3],'C5':[4,4,4,5,2,5]},
}
astra_ab={('eingang','C4'):(4,4),('einordnen','C5'):(5,4),('plus','C4'):(5,4),('fahrten','C2'):(5,3),('bericht','C2'):(4,6),('mehr','C2'):(5,3)}
md=open(base+'abstimmung.md').read()
# parse claude abstand from tables: section order
sec={'eingang':'### 1 Eingang','einordnen':'### 2 Einordnen','plus':'### 3 Plus','fahrten':'### 4 Fahrten','bericht':'### 5 Bericht','mehr':'### 6 Mehr'}
out={}
for s,(h) in sec.items():
  part=md.split(h)[1].split('\n### ')[0]
  ab={}
  for m in re.finditer(r'^\| (C\d|A[ab]) \|.*?\| (\d)/(\d) · (\d)/(\d) \|',part,re.M):
    ab[m.group(1)]=tuple(int(x) for x in m.groups()[1:])
  zu=d['bildschirme'][s]['zuordnung']; pr=d['bildschirme'][s]['pruefer']
  rows=[]
  for v,var in zu.items():
    if var=='C1': continue
    c=d['claude'][s][var][:6]; p=[pr[v][k] for k in 'ABCDEF']
    a=astra[s].get(var)
    scores=[sc(c),sc(p)]+([sc(a)] if a else [])
    As=[c[0],p[0]]+([a[0]] if a else [])
    cs,ps,ca,pa=ab[var]
    vis=[cs,ps]; auf=[ca,pa]
    if (s,var) in astra_ab: vis.append(astra_ab[(s,var)][0]); auf.append(astra_ab[(s,var)][1])
    old=(sc(c)+sc(p))/2; new=sum(scores)/len(scores)
    mA=sum(As)/len(As); mv=sum(vis)/len(vis); ma=sum(auf)/len(auf)
    sperre=[]
    if mA<4: sperre.append(f'A {mA:.2f}')
    if ma<3: sperre.append(f'Aufbau {ma:.2f}')
    if mv<4: sperre.append(f'sichtbar {mv:.2f}')
    rows.append((var,sc(c),sc(p),sc(a) if a else None,old,new,mA,mv,ma,sperre))
  rows.sort(key=lambda r:-r[5])
  print('\n##',s)
  for r in rows: print(f"{r[0]:3} C{r[1]:5.1f} P{r[2]:5.1f} A{'' if r[3] is None else f'{r[3]:5.1f}':>5} alt {r[4]:5.1f} neu {r[5]:5.2f} | mA {r[6]:.2f} vis {r[7]:.2f} auf {r[8]:.2f} {r[9]}")
# stil
print('\n## stil')
pr=d['bildschirme']['stil']['pruefer']; zu=d['bildschirme']['stil']['zuordnung']
ast={'C-Strassenatlas':[4,4,2,4,5,3],'C-Wegweiser':[4,3,2,4,5,3],'C-Fahrzeugschein':[3,4,2,4,4,2],'C-Kassenbuch':[3,3,2,4,4,2],'C-Leitplanke':[3,2,2,4,4,2]}
print(d['claude']['stil'])
for v,var in zu.items():
  p=[pr[v][k] for k in 'ABCDEF']
  print(var,p,sc(p), pr[v]['M'])
for k,a in ast.items(): print(k, sc(a))
# rater offsets on claude variants
import statistics
for s in astra:
  zu=d['bildschirme'][s]['zuordnung']; pr=d['bildschirme'][s]['pruefer']
  inv={v:k for k,v in zu.items()}
  diffs=[sc(astra[s][v])-(sc(d['claude'][s][v][:6])+sc([pr[inv[v]][k] for k in 'ABCDEF']))/2 for v in astra[s]]
  print(s,'astra-offset',round(statistics.mean(diffs),1))
