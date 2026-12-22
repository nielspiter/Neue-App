import os; HIER=os.path.dirname(os.path.abspath(__file__)); ZIEL=os.path.join(HIER,"../../Resources/Bibel/"); ALT=os.environ.get("BIBEL_ALT",ZIEL)  # ALT: frühere .txt-Dateien als Vergleich
import sys; sys.path.insert(0,HIER); import lib,pickle,difflib; from lib import *
lib.R=ALT
KJV=js("KJV.json"); CAN=sorted(KJV,key=lambda k:(K.index(k[0]),k[1],k[2]))
l=osis("deu-luther1912.osis.xml"); old=app("luther1912"); L=sorted(l,key=lambda k:(K.index(k[0]),k[1],k[2])); IX={k:i for i,k in enumerate(L)}
clean=lambda s:n(re.sub(r"\[(\d+:)?\d+[a-c]?\]","",s))
nz=lambda s: re.sub(r"[\W_]+","",s.lower())
al=pickle.load(open("../de_al.pkl","rb"))
W=lambda s: collections.Counter(re.findall(r"\w+",s.lower()))
def cov(a,b):  # Anteil von a in b
    A,B=W(a),W(b); return sum((A&B).values())/max(1,sum(A.values()))
res={}
for k in CAN:
    if k not in old: continue
    a=clean(old[k]); 
    # bestes einzelnes osis in der Nähe der DP
    c=al[k] or []
    base=IX[c[-1]] if c else None
    if base is None:
        p=CAN[CAN.index(k)-1]; base=IX.get(res[p]) if p in res else IX[al[p][-1]]
    cand=range(max(0,base-3),min(len(L),base+4)); 
    b=max(cand,key=lambda i:(cov(a,l[L[i]])+cov(l[L[i]],a)+(0.3 if L[i]==k else 0) if L[i][0]==k[0] else -1)); s=cov(a,l[L[b]])+cov(l[L[b]],a)
    res[k]=L[b]
    if s<1.3: print("?",k,L[b],round(s,2),a[:80],"|",l[L[b]][:80])
# neue Läufe
runs=[];cur=[]
for k in CAN:
    if k not in old: cur.append(k)
    elif cur: runs.append(cur);cur=[]
for r in runs:
    i=CAN.index(r[0]); a=IX[res[CAN[i-1]]]; e=IX[res[CAN[i+len(r)]]] if i+len(r)<len(CAN) else len(L)
    g=L[a+1:e]; print("ok " if len(g)==len(r) else "XX ",r[0],r[-1],len(r),g[0] if g else None,g[-1] if g else None,len(g))
    if len(g)==len(r):
        for x,y in zip(r,g): res[x]=y
used=set(res.values()); print("nicht belegt",[ (k,l[k][:50]) for k in L if k not in used and not(k[0]=="PSA" and k[2]<3)])
c=collections.Counter(res.values()); print("mehrfach",[(k,res[k]) for k in CAN if k in res and c[res[k]]>1])
pickle.dump(res,open("../de_res.pkl","wb"))
print("=== Marker-Vergleich")
x=0
for k in CAN:
    if k not in old or k not in res: continue
    m=re.match(r"\[(\d+):(\d+)[a-c]?\]",old[k])
    if m and (k[0],int(m[1]),int(m[2]))!=res[k]: print("M",k,m[0],res[k],old[k][:70]); x+=1
    if not m and res[k]!=k: print("N",k,res[k],old[k][:60],"|",l.get(k,"")[:60]); x+=1
print(x)
for k in [("ACT",19,40),("1SA",20,42),("1SA",21,1),("1KI",22,43),("1KI",22,44),("2KI",15,38),("JHN",10,10),("JHN",10,11),("JHN",10,12),("REV",12,17),("REV",13,1),("3JN",1,14),("LUK",11,2),("LUK",11,3),("LUK",11,4),("PSA",67,6),("PSA",51,1),("PSA",3,1)]: print(k,"ALT",old.get(k),"| OSIS",l.get(k))
