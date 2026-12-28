import json,os,re,glob
from rev import get
from concurrent.futures import ThreadPoolExecutor as T
S='/tmp/claude-0/s/482826164781/scratchpad/'
P=json.load(open('pool.json'));G={x['app']:x for x in json.load(open(S+'ist/gesamt.json'))['apps']}
O={x['app']:x['ordner'] for i in range(1,5) for x in json.load(open(S+f'ist/teil-{i}.json'))}
I={l.split()[0]:l.split()[1:] for l in open('ids3.txt')}
A=sorted({i for v in I.values() for i in v})
with T(6) as p: R=dict(zip([(i,c) for i in A for c in('de','us')],p.map(get,[(i,c) for i in A for c in('de','us')])))
print('fehlgeschlagen',[k for k,v in R.items() if v is None])
os.makedirs('pack',exist_ok=True);st={}
def bl(i,schlecht,gut):
    r=(R.get((i,'de')) or [])+(R.get((i,'us')) or [])
    b=sorted([x for x in r if x[0]<=3 and len(x[4])>40],key=lambda x:x[1],reverse=True)[:schlecht]
    g=sorted([x for x in r if x[0]>=4 and len(x[4])>60],key=lambda x:x[1],reverse=True)[:gut]
    f=lambda x:f'  [{x[0]}★ {x[1][:7]} {x[2]}] {x[3]}: {x[4][:280]}'
    return len(b),len(g),'\n'.join([' Kritik:']+list(map(f,b))+[' Lob:']+list(map(f,g)))
for a,v in I.items():
    g=G[a];t=[f"# {a}: {g['was']} ({g['art']})",'EIGENE APP','Vorsprung (geschätzt): '+g['vorsprung'],'Lücken: '+' | '.join(g['luecken']),'Plan: '+' | '.join(g['plan'])]
    f=S+f'cz/koordination/funktion-messung/{O[a]}.json'
    if os.path.exists(f):
        m=json.load(open(f));t+=['Kernfunktionen: '+'; '.join(k['funktion']+'='+k['status'] for k in m['kern']),'Mehrwert vorhanden: '+'; '.join(k['funktion'] for k in m['mehrwert']),f"Weg erster Start: {m['weg_erster_start'].get('antippen')} Antippen, {m['weg_erster_start'].get('pflichtfragen')} Pflichtfragen; Marktführer: {json.dumps(m['weg_marktfuehrer'],ensure_ascii=False)[:200]}",'Aufgaben aus der Messung: '+' | '.join(k['id']+' '+k['was'] for k in m['aufgaben'])]
    n=[]
    for r,i in zip(('MARKTFÜHRER','PLATZ 2','PLATZ 3'),v):
        b,h,x=bl(i,*((14,3) if r[0]=='M' else (6,6)));n+=[b,h];t+=[f'\n{r}: {P[i][0]} ({P[i][1]} Bewertungen im App Store)',x]
    w=S+f'cz/docs/leitbild/videos/{O[a]}/ZUSAMMENFASSUNG.md'
    if os.path.exists(w): t+=['\nVideoauswertung Marktführer (Auszug; bei Bedarf dort weiterlesen: '+w+')',open(w).read()[:2500]]
    open(f'pack/{a}.txt','w').write('\n'.join(t));st[a]=n
for a,n in st.items(): print(a,n,end='; ')
print();print(sum(os.path.getsize(f) for f in glob.glob('pack/*')))
