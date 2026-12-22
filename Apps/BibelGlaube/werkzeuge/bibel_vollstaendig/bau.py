import os; HIER=os.path.dirname(os.path.abspath(__file__)); ZIEL=os.path.join(HIER,"../../Resources/Bibel/"); ALT=os.environ.get("BIBEL_ALT",ZIEL)  # ALT: frühere .txt-Dateien als Vergleich
import sys,difflib; sys.path.insert(0,HIER); import lib; from lib import *
lib.R=ALT
KJV=js("KJV.json"); CAN=sorted(KJV,key=lambda k:(K.index(k[0]),k[1],k[2]))
nz=lambda s: re.sub(r"[\W_]+","",s.lower().replace("æ","ae").replace("œ","oe"))
sim=lambda a,b: difflib.SequenceMatcher(None,nz(a),nz(b),autojunk=False).ratio()
bsbd={}  # Psalmen mit Überschrift nach BSB
def bsb_titles():
    t={};cur=None
    for e in ET.parse("eng-bsb.usfx.xml").getroot().iter():
        if e.tag=="book": bk=e.get("id")
        if e.tag=="c": ch=int(e.get("id"))
        if e.tag=="d" and bk=="PSA":
            t[ch]=(t.get(ch,"")+" "+txt(e)).strip()
    return {k:n(v) for k,v in t.items()}
def txt(e):
    s=e.text or ""
    for x in e:
        if x.tag not in("f","x"): s+=txt(x)
        s+=x.tail or ""
    return s
BT=bsb_titles()
out={}  # t -> {key:(title,local,text)}
def report(t,low):
    print(t,"unter 0,8 ähnlich:",len(low)); 
    for k,s,a,b in sorted(low,key=lambda x:x[1])[:14]: print("   ",k,round(s,2),"|",a[:110],"|",b[:110])
# ---- EN
b=usfx("eng-bsb.usfx.xml"); old=app("bsb"); low=[(k,sim(old[k],b[k]),old[k],b[k]) for k in old if k in b and nz(old[k])!=nz(b[k])]
report("bsb abweichend",low); print("fehlt neu",[k for k in old if k not in b][:5])
out["bsb"]={k:(BT.get(k[1]) if k[0]=="PSA" and k[2]==1 else None,None,old.get(k) or b[k]) for k in CAN if k in b}
# ---- Marker-Quellen
FR={"1JO":"1JN","2JO":"2JN","3JO":"3JN","EZE":"EZK","JAM":"JAS","JOE":"JOL","JOH":"JHN","MAR":"MRK","NAH":"NAM","PHI":"PHP","SON":"SNG"}
def chris():
    d={}
    for e in ET.parse("French.xml").iter("seg"):
        _,bb,c,v=e.get("id").split("."); d[(FR.get(bb,bb),int(c),int(v))]=n(e.text or "")
    return d
def segs(text,k,rx):
    parts=re.split(rx,text); r=[]
    if parts[0].strip(): r.append((None,parts[0].strip()))
    for i in range(1,len(parts),2): r.append((parts[i].replace(".",":"),parts[i+1].strip()))
    return r
def lk(s,k): 
    c,v=re.match(r"(\d+):(\d+)",s).groups(); return (k[0],int(c),int(v))
# ---- FR
c=chris(); old=app("segond1910"); O={}; low=[]; used=set(); neu=0
for k in CAN:
    sg=segs(c[k],k,r"\(?(\d+:\d+[ab]?)\)"); tl=[];T=[];loc=None
    for i,(l,tx) in enumerate(sg):
        q=lk(l,k) if l else k
        cl=tx.replace("`","’").replace("’'","’").replace("oe","œ") if False else tx.replace("`","’")
        o=old.get(q)
        half=(l or "")[-1:] in("a","b")
        if o and not half:
            s=sim(o,cl)
            if s<0.8: low.append((k,s,o,cl))
            if q in used: continue
            used.add(q); x=o
        else: x=cl; neu+=1; 
        if k[0]=="PSA" and k[2]==1 and i<len(sg)-1 and l: tl.append(x)
        else: T.append(x); loc=loc or (q if q!=k else None)
    O[k]=(" ".join(tl) or None,loc,n(" ".join(T)))
report("fr",low); print("fr neu aus Quelle 2:",neu,"unbenutzt",[ (q,old[q][:90]) for q in old if q not in used][:10], "leer",[k for k in O if not O[k][2]])
out["segond1910"]=O
# ---- PL
p=osis("pol-gdanska.osis.xml"); old=app("gdanska1881"); O={};low=[];neu=[]
# Mal 3,19–24 der alten Datei zurück auf 4,1–6
for v in range(19,25): old[("MAL",4,v-18)]=old.pop(("MAL",3,v))
for k in CAN:
    if k not in p: print("pl fehlt",k, old.get(k,"")[:60]); continue
    sg=segs(p[k],k,r"(?<![\d.])(\d+\.\d+)[a-c]?\s"); tl=[];T=[];loc=None
    if len(sg)==1 and not sg[0][0]:
        x=old.get(k) or p[k]
        if k not in old: neu.append(k)
        elif sim(x,p[k])<0.8: low.append((k,sim(x,p[k]),x,p[k]))
        O[k]=(None,None,x); continue
    for i,(l,tx) in enumerate(sg):
        q=lk(l,k) if l else k
        if k[0]=="PSA" and k[2]==1 and i<len(sg)-1: tl.append(tx)
        else: T.append(tx); loc=loc or (q if q!=k else None)
    O[k]=(" ".join(tl) or None,loc,n(" ".join(T)))
report("pl",low); print("pl neu",neu,[k for k in p if k not in KJV]); out["gdanska1881"]=O
# ---- NL
z=zef("dut-statenvertaling.zefania.xml"); old=app("statenvertaling"); O={};low=[]
for v in range(19,25): old[("MAL",4,v-18)]=old.pop(("MAL",3,v))
seq=[]
for k in sorted(old,key=lambda k:(K.index(k[0]),k[1],k[2])):
    m=re.split(r"\[\s*\(Psalms? (\d+:\d+)\)\s*",z.get(k,"")) 
    if len(m)>1 and k[0]=="PSA":
        seq.append((k,m[0].strip(" []"))); 
        for i in range(1,len(m),2): seq.append(((k[0],)+tuple(map(int,m[i].split(":"))),m[i+1].strip(" []")))
        if sim(old[k]," ".join(re.sub(r"\[|\]|\(Psalms? \d+:\d+\)","",z[k]).split()))<0.95: low.append((k,0,old[k],z[k]))
    else:
        if k in z and sim(old[k],z[k])<0.8: low.append((k,sim(old[k],z[k]),old[k],z[k]))
        seq.append((k,old[k]))
report("nl",low); loc=dict(seq); print("nl",len(seq))
kn=cnt(KJV); ln=cnt(loc)
for k in CAN:
    if k[0]!="PSA": 
        if k in loc: O[k]=(None,None,loc[k])
        else: print("nl fehlt",k)
        continue
    off=ln[k[:2]]-kn[k[:2]]
    if off==0: O[k]=(None,None,loc[k]); continue
    q=("PSA",k[1],k[2]+off)
    O[k]=(" ".join(loc[("PSA",k[1],i)] for i in range(1,off+1)) if k[2]==1 else None,q,loc[q])
print("nl Offsets",collections.Counter(ln[("PSA",i)]-kn[("PSA",i)] for i in range(1,151)))
out["statenvertaling"]=O
# ---- IT
i=osis("ita-riveduta.osis.xml"); old=app("riveduta1927"); O={};low=[];neu=[]
def it(s): return n(s.replace("\x92","’").replace("\x91","‘").replace('"',"”").replace("}",""))
for k in CAN:
    a=old.get(k); bb=it(i[k]); mk=re.findall(r"\(H?(\d+)[-:](\d+)[ab]?\)",(a or "")+" "+bb)
    if a is None: neu.append(k); a=bb
    else:
        s=sim(re.sub(r"\(H.*?\)","",a),re.sub(r"\(H.*?\)","",bb)); 
        if s<0.8: low.append((k,s,a,bb))
    x=n(re.sub(r"\(H\d+[-:]\d+[ab]?\)","",a)); q=(k[0],int(mk[0][0]),int(mk[0][1])) if mk else None
    O[k]=(None,q if q!=k else None,x)
report("it",low); print("it neu",len(neu),neu[:3],"Rest-Marker",[ (k,v[2][:80]) for k,v in O.items() if re.search(r"\d|H\d",v[2])][:10]); out["riveduta1927"]=O
# ---- ES
r=usfx("spa-rv1909.usfx.xml"); sp=js("SpaRV.json"); old=app("rv1909"); O={};low=[];neu=[]
for k in CAN:
    a=old.get(k) or r.get(k) or sp.get(k)
    if k not in old: neu.append((k,(a or "")[:50]))
    elif k in r and sim(a,r[k])<0.8: low.append((k,sim(a,r[k]),a,r[k]))
    if a: O[k]=(None,None,a)
report("es",low); print("es neu",len([1 for x in neu if x[1]]),"fehlt",[x for x in neu if not x[1]]); out["rv1909"]=O
# ---- PT
a=usfx("por-arc1911.usfx.xml",skip=("f","x","fe","s","fig","h","toc","r","cp","rem","ide","id")); O={}
T={};ch=0;bk=None
for e in ET.parse("por-arc1911.usfx.xml").getroot().iter():
    if e.tag=="book": bk=e.get("id")
    if e.tag=="c": ch=int(e.get("id"))
    if e.tag=="s" and e.get("style")=="s2" and bk=="PSA": T[ch]=n(txt(e))
print("pt zu viel",[(k,v[:90]) for k,v in a.items() if k not in KJV],"Titel",len(T))
for k in CAN: O[k]=(T.get(k[1]) if k[0]=="PSA" and k[2]==1 else None,None,a[k])
for k,v in a.items():
    if k not in KJV: q=(k[0],k[1],k[2]-1); O[q]=(O[q][0],O[q][1],O[q][2]+" "+v)
out["arc1911"]=O
# ---- DE
l=osis("deu-luther1912.osis.xml"); old=app("luther1912"); O={};low=[]
clean=lambda s:n(re.sub(r"\[\d+:\d+[a-c]?\]","",s))
lseq=sorted(l,key=lambda k:(K.index(k[0]),k[1],k[2])); j=0; neu=0; mism=[]
for bk in K:
    ks=[k for k in CAN if k[0]==bk]; ls=[k for k in lseq if k[0]==bk]; j=0
    for idx,k in enumerate(ks):
        t=old.get(k)
        if t is None:
            seg=[ls[j]] if j<len(ls) else []; j+=1; neu+=1
            tx=" ".join(l[q] for q in seg)
        else:
            t=clean(t); seg=[ls[j]] if j<len(ls) else []; j+=1; ziel=len(nz(t))
            cur=sum(len(nz(l[q])) for q in seg)
            while j<len(ls) and cur+len(nz(l[ls[j]]))*0.6<ziel: seg.append(ls[j]); cur+=len(nz(l[ls[j]])); j+=1
            s=sim(t," ".join(l[q] for q in seg))
            if s<0.8: low.append((k,s,t," ".join(map(str,seg))+" "+" ".join(l[q] for q in seg)))
            tx=t
        if not seg: mism.append(k); O[k]=(None,None,tx); continue
        ti=None; q=seg[0]
        if bk=="PSA" and k[2]==1 and len(seg)>1: ti=" ".join(l[x] for x in seg[:-1]); q=seg[-1]; tx=l[q]
        O[k]=(ti,q if q!=k else None,tx)
    if j!=len(ls): mism.append((bk,j,len(ls)))
report("de",low); print("de neu",neu,"Rest",mism); out["luther1912"]=O
import pickle; pickle.dump((out,BT,CAN),open("../out.pkl","wb"))
for t,O in out.items(): print(t,len(O),"Titel",sum(1 for v in O.values() if v[0]),"lokal",sum(1 for v in O.values() if v[1]),"leer",sum(1 for v in O.values() if not v[2]))
