import os; HIER=os.path.dirname(os.path.abspath(__file__)); ZIEL=os.path.join(HIER,"../../Resources/Bibel/"); ALT=os.environ.get("BIBEL_ALT",ZIEL)  # ALT: frühere .txt-Dateien als Vergleich
# Baut die acht vollständigen Bibeldateien. Ergebnis je Sprache: O[kanon] = (Titel, lokale Stelle, Text)
import sys,pickle,difflib,re; sys.path.insert(0,HIER); import lib; from lib import *
lib.R=ALT
KJV=js("KJV.json"); CAN=sorted(KJV,key=lambda k:(K.index(k[0]),k[1],k[2]))
nz=lambda s: re.sub(r"[\W_]+","",s.lower().replace("æ","ae").replace("œ","oe"))
sim=lambda a,b: difflib.SequenceMatcher(None,nz(a),nz(b),autojunk=False).ratio()
pk,BT,_=pickle.load(open("../out.pkl","rb"))
out={}
def teile(t,s):
    assert t.count(s)==1,(t,s); i=t.index(s); return t[:i].strip(),t[i:].strip()
def loc(q,k): return q if q!=k else None
# ---- EN: BSB
out["bsb"]=pk["bsb"]
# ---- PT
out["arc1911"]=pk["arc1911"]
# ---- FR: Segond 1910; Zuordnung und Lücken aus der zweiten Quelle, sonst eBible-Text
def chris():
    FR={"1JO":"1JN","2JO":"2JN","3JO":"3JN","EZE":"EZK","JAM":"JAS","JOE":"JOL","JOH":"JHN","MAR":"MRK","NAH":"NAM","PHI":"PHP","SON":"SNG"}
    d={}
    for e in ET.parse("French.xml").iter("seg"):
        _,bb,c,v=e.get("id").split("."); d[(FR.get(bb,bb),int(c),int(v))]=n(e.text or "")
    return d
def fr(t):
    t=t.replace("`","’").replace("'","’").replace("...","…")
    t=re.sub(r"\b([Cc]|[Ss]|[Mm]|[Vv]|[Nn]|[Bb]|[Ch]h?|)oe(?=u|il)",lambda m:m[1]+"œ",t)
    t=re.sub(r"\bOeu","Œu",t)
    return n(t)
def segs(text,rx):
    p=re.split(rx,text); r=[]
    if p[0].strip(): r.append((None,p[0].strip()))
    for i in range(1,len(p),2): r.append((p[i].replace(".",":"),p[i+1].strip()))
    return r
c=chris(); old=app("segond1910"); O={}; ersetzt=[]
for k in CAN:
    sg=segs(c[k],r"\(?(?<!\d)(\d+:\d+[ab]?)\)?\s"); tl=[];T=[];lo=None
    for i,(l,tx) in enumerate(sg):
        q=(k[0],)+tuple(map(int,re.match(r"(\d+):(\d+)",l).groups())) if l else k
        tx=fr(tx); o=old.get(q); half=(l or "")[-1:] in ("a","b")
        if o and not half and sim(o,tx)>=0.8: x=o
        else:
            x=tx
            if o and not half: ersetzt.append((k,q,o[:70],tx[:70]))
        if k[0]=="PSA" and k[2]==1 and i<len(sg)-1 and l: tl.append(x)
        else:
            T.append(x)
            if lo is None: lo=q
    O[k]=(" ".join(tl) or None,loc(lo or k,k),n(" ".join(T)))
print("FR ersetzt",len(ersetzt)); print(*ersetzt[:25],sep="\n")
out["segond1910"]=O
# ---- PL: Biblia Gdańska
p=osis("pol-gdanska.osis.xml"); O={}
def pl(t): return n(t.replace("Gałą˙","Gałąź").replace("gałą˙","gałąź").replace('">',''))
P={}
for k,t in p.items(): P[k]=pl(t)
def plk(k):
    b,ch,v=k
    if b=="PSA" and ch in(51,52,54,60): return P[(b,ch,v+1)]
    if k==("LEV",24,23): return P[k]+" "+P[(b,24,24)]
    if k==("NUM",29,40): return P[(b,30,1)]
    if b=="NUM" and ch==30: return P[(b,30,v+1)]
    if k==("1SA",20,42): return P[k]+" "+P[(b,20,43)]
    if k==("JER",29,30): return teile(P[k],"Poślij do wszystkich")[0]
    if k==("JER",29,31): return teile(P[(b,29,30)],"Poślij do wszystkich")[1]
    if k==("JER",29,32): return P[(b,29,31)]
    if b=="ACT" and ch==19 and v in(40,41): return teile(P[(b,19,40)],"A to powiedziawszy")[v-40]
    if b=="2CO" and ch==11 and v in(32,33): return teile(P[(b,11,32)],"alem oknem")[v-32]
    if b=="2CO" and ch==13 and v in(11,12): return teile(P[(b,13,11)],"Pozdrówcie jedni")[v-11]
    if b=="2CO" and ch==13 and v in(13,14): return P[(b,13,v-1)]
    if b=="GAL" and ch==1 and v in(23,24): return teile(P[(b,1,23)],"I chwalili Boga")[v-23]
    return P[k]
for k in CAN:
    t=plk(k); ti=[]
    if k[0]=="PSA" and k[2]==1 and k[1] in(51,52,54,60): ti=[re.sub(r"\b\d+\.\d+\s","",P[("PSA",k[1],1)])]
    sg=segs(t,r"(?<![\d.])(\d+\.\d+)[a-c]?\s"); T=[];lo=None
    for i,(l,tx) in enumerate(sg):
        q=(k[0],)+tuple(map(int,l.split(":"))) if l else k
        if k[0]=="PSA" and k[2]==1 and i<len(sg)-1: ti.append(tx)
        else: T.append(tx); lo=lo or q
    O[k]=(n(" ".join(ti)) or None,loc(lo,k),n(" ".join(T)))
out["gdanska1881"]=O
# ---- NL: Statenvertaling
z=zef("dut-statenvertaling.zefania.xml"); old=app("statenvertaling"); L={}
for v in range(19,25): old[("MAL",4,v-18)]=old.pop(("MAL",3,v))
for k in old:
    m=re.split(r"\[\s*\(Psalms? (\d+:\d+)\)\s*",z.get(k,""))
    if len(m)>1 and k[0]=="PSA":
        L[k]=m[0].strip(" []")
        for i in range(1,len(m),2): L[("PSA",)+tuple(map(int,m[i].split(":")))]=m[i+1].strip(" []")
    else: L[k]=old[k]
kn=cnt(KJV); ln=cnt(L); O={}
for k in CAN:
    b,ch,v=k; q=k; t=None; ti=None
    if b=="PSA":
        off=ln[k[:2]]-kn[k[:2]]
        if off: q=(b,ch,v+off); ti=" ".join(L[(b,ch,i)] for i in range(1,off+1)) if v==1 else None
    elif k==("1SA",23,29): q=("1SA",24,1)
    elif b=="1SA" and ch==24:
        q=(b,ch,min(v+1,22)); t=L[q]
        if v>=21: t=teile(L[(b,ch,22)],"Toen zwoer David")[v-21]
        q=(b,ch,v+1)
    elif b=="ACT" and ch==19 and v in(40,41): t=teile(L[(b,19,40)],"En dit gezegd")[v-40]
    if t is None: t=L[q]
    t=t.replace("[ ","").replace(" ]","")
    O[k]=(ti,loc(q,k),n(t))
if False: pass
out["statenvertaling"]=O
# ---- IT: Riveduta
i=osis("ita-riveduta.osis.xml"); old=app("riveduta1927"); O={}
it=lambda s:n(s.replace("\x92","’").replace("\x91","‘").replace("}",""))
MK=r"\(\s*[HG]?\s*\d+[-:]\d+[a-c]?\s*\)"
for k in CAN:
    bb=it(i[k]); a=old.get(k) or bb
    m=re.match(r"\s*\(\s*[HG]?\s*(\d+)[-:](\d+)",a) or re.match(r"\s*\(\s*[HG]?\s*(\d+)[-:](\d+)",bb)
    q=(k[0],int(m[1]),int(m[2])) if m else k
    x=n(re.sub(r"Matteo Capitolo \d+","",re.sub(MK,"",a)))
    O[k]=(None,loc(q,k),x)
out["riveduta1927"]=O
# ---- ES: Reina-Valera 1909
r=usfx("spa-rv1909.usfx.xml"); O={}
def es(k):
    b,c_,v=k; g=lambda c,v:r[(b,c,v)]
    if b=="NUM":
        if (c_,v)==(12,16): return (13,1),None
        if c_==13: return ((13,v+1),None) if v<=31 else ((13,33),teile(g(13,33),"También vimos allí gigantes")[v-32])
        if (c_,v)==(29,40): return (30,1),None
        if c_==30: return ((30,v+1),None) if v<=14 else ((30,16),teile(g(30,16),"Estas son las ordenanzas")[v-15])
    if b=="1SA":
        if (c_,v)==(23,29): return (24,1),None
        if c_==24: return ((24,v+1),None) if v<=20 else ((24,22),teile(g(24,22),"Entonces David juró")[v-21])
    if b=="2CH" and c_==33:
        if v in(10,11): return (33,10),teile(g(33,10),"por lo cual Jehová trajo")[v-10]
        if v>=12: return (33,v-1),None
    if b=="JOB":
        if c_==38 and v>=39: return (39,v-38),None
        if c_==39 and v<=26: return (39,v+3),None
        S=["¿Se remonta","Ella habita","Desde allí acecha","Sus pollos","A más de eso","¿Es sabiduría","Y respondió Job","He aquí que yo soy vil","Una vez hablé"]
        n_=(v-27) if c_==39 and v>=27 else (v+3) if c_==40 and v<=5 else None
        if n_ is not None:
            t=g(39,30); st=[t.index(s) for s in S]+[len(t)]; return (39,30),t[st[n_]:st[n_+1]].strip()
        if c_==40: return (40,v-5),None
    if b=="HOS":
        if (c_,v)==(11,12): return (12,1),None
        if c_==12: return ((12,v+1),None) if v<=12 else ((12,14),teile(g(12,14),"Enojado ha Ephraim")[v-13])
    if b=="JON":
        if (c_,v)==(1,17): return (2,1),None
        if c_==2: return ((2,v+1),None) if v<=8 else ((2,10),teile(g(2,10),"Y mandó Jehová al pez")[v-9])
    if b=="2CO" and c_==13:
        if v in(12,13): return (13,12),teile(g(13,12),"Todos los santos")[v-12]
        if v==14: return (13,13),teile(g(13,13),"La segunda Epístola")[0]
    return (c_,v),None
for k in CAN:
    q,t=es(k); O[k]=(None,loc((k[0],)+q,k),t or r[(k[0],)+q])
    assert O[k][2],k
out["rv1909"]=O
# ---- DE: Luther 1912
l=osis("deu-luther1912.osis.xml"); old=app("luther1912"); res=pickle.load(open("../de_res.pkl","rb")); O={}
clean=lambda s:n(re.sub(r"\[(\d+:)?\d+[a-c]?\]","",s))
for k in CAN:
    b,c_,v=k; q=res.get(k,k); t=clean(old[k]) if k in old else l.get(q); ti=None
    m=re.match(r"\[(\d+):(\d+)",old.get(k,""))
    if m and b!="DEU" and k!=("GEN",32,32): q=(b,int(m[1]),int(m[2]))
    if b=="ACT" and c_==19 and v in(40,41): t=teile(l[(b,19,40)],"Und da er solches gesagt")[v-40]; q=k
    if b=="JHN" and c_==10 and v in(10,11,12): t=l[k]; q=k
    if b=="2CO" and c_==13 and v==14: q=(b,13,13)
    if b=="PSA" and c_==67: q=(b,67,v+1)
    if k==("ISA",64,2): q=(b,64,1)
    if b=="PSA" and v==1 and c_ in(52,54,60): q=(b,c_,3)
    if b=="PSA" and v==1 and q[2]>1:
        ti=" ".join(l[(b,c_,i)] for i in range(1,q[2])); t=l[q]
    O[k]=(ti,loc(q,k),n(t))
out["luther1912"]=O
# ---- Psalmen, deren Überschrift ein eigener Vers ist und deren letzte Verse zusammengezogen sind
for L,trenn in (("segond1910","Je chante à l’Éternel"),("gdanska1881","będę śpiewał Panu"),("statenvertaling","ik zal den HEERE zingen")):
    O=out[L]; a={v:O[("PSA",13,v)][2] for v in range(1,7)}; x,y=teile(a[6],trenn)
    for v in range(1,5): O[("PSA",13,v)]=(a[1] if v==1 else None,("PSA",13,v+1),a[v+1])
    O[("PSA",13,5)]=(None,("PSA",13,6),x); O[("PSA",13,6)]=(None,None,y)
O=out["gdanska1881"]
for ps,trenn in ((16,"Rzecz, duszo moja"),(66,"Śpiewajcież psalmy")):
    x,y=teile(O[("PSA",ps,2)][2],trenn); O[("PSA",ps,1)]=(O[("PSA",ps,1)][2],("PSA",ps,2),x); O[("PSA",ps,2)]=(None,None,y)
# ---- Überschriften, die im ersten Vers stecken
import titel
for L in titel.RX.keys()|{"rv1909"}:
    for p_ in range(1,151):
        k=("PSA",p_,1); ti,lo,t=out[L][k]
        if ti: continue
        r=titel.trenne(p_,t,L) if p_ in BT else None
        if r: out[L][k]=(n(r[0]),lo,n(r[1]))
# ---- Einzelne Druckfehler der Quelle
O=out["gdanska1881"]; k=("1CH",6,9); O[k]=(None,O[k][1],O[k][2].replace("spłodzi×","spłodził"))
O=out["arc1911"]; k=("NUM",5,3); O[k]=(None,O[k][1],O[k][2].replace("o[o?] homem","o homem"))
O=out["segond1910"]; k=("ACT",28,29); O[k]=(None,O[k][1],O[k][2].strip("[]"))
# ---- Eigene lokale Stellen, die es doppelt gibt (geteilte Verse), bleiben an beiden Teilen stehen.
pickle.dump((out,BT,CAN,KJV),open("../fertig.pkl","wb"))
for t,O in out.items():
    miss=[k for k in CAN if k not in O or not O[k][2]]
    print(t,len(O),"Titel",sum(1 for v in O.values() if v[0]),"lokal",sum(1 for v in O.values() if v[1]),"fehlt",len(miss),miss[:16])
    print("   Ziffern/Klammern:",[ (k,v[2][:60]) for k,v in O.items() if re.search(r"[0-9\[\]{}<>˙×\x80-\x9f]",v[2])][:12], "Zeichen",sorted({ch for v in O.values() for ch in v[2] if not ch.isalnum()}))
if "-t" in sys.argv:
    for L in out:
        print("==",L,sum(1 for v in out[L].values() if v[0]))
        for p_ in range(1,151):
            ti,lo,t=out[L][("PSA",p_,1)]
            if p_ in BT and not ti: print("OHNE",L,p_,t[:120])
            if ti and L=="riveduta1927": print(p_,ti,"##",t[:40])
    for L,p_ in (("luther1912",7),("luther1912",18),("luther1912",22),("luther1912",52),("luther1912",54),("luther1912",60),("luther1912",138),("luther1912",98),("rv1909",25),("rv1909",65),("rv1909",124),("statenvertaling",100),("segond1910",145)): print(L,p_,out[L][("PSA",p_,1)],out[L][("PSA",p_,2)][:2])
# ---- Zählung von Vers 1 bei Psalmen, deren Überschrift am Ort ein eigener Vers ist
for L,O in out.items():
    for p_ in range(1,151):
        a,b_=O[("PSA",p_,1)],O.get(("PSA",p_,2))
        if b_ and b_[1]==("PSA",p_,3) and a[1] is None and a[0]: O[("PSA",p_,1)]=(a[0],("PSA",p_,2),a[2])
# ---- Spanisch: die Kapitelanfänge stehen in der Quelle als Druck-Zierde in Großbuchstaben
NAMEN={"JEHOVÁ":"Jehová","DIOS":"Dios","PABLO":"Pablo","DAVID":"David","JESÚS":"Jesús","MOISÉS":"Moisés","JOB":"Job","JESUCRISTO":"Jesucristo"}
mehr=[]
for k,(ti,lo,t) in list(out["rv1909"].items()):
    m=re.match(r"[¡¿(]*((?:A )?[A-ZÁÉÍÓÚÑÜ]{2,}(?: [A-ZÁÉÍÓÚÑÜ]{2,})*)\b",t)
    if not m or not m[1].isupper(): continue
    w=m[1].split(" "); r_=[NAMEN.get(x,x.capitalize() if i==0 else x.lower()) for i,x in enumerate(w)]
    if len(w)>1: mehr.append((k,t[:40],r_))
    out["rv1909"][k]=(ti,lo,t.replace(m[1]," ".join(r_),1))
if "-t" in sys.argv: print(mehr)
# ---- Deutsch: deutsche Anführungszeichen
def anf(t):
    t=t.replace("“","\1").replace("”","\2"); o=False; r=""
    for ch in t:
        if ch=='"': ch="\2" if o else "\1"
        if ch=="\1": o=True
        if ch=="\2": o=False
        r+=ch
    r=re.sub(r"(?<!\w)[‘']([^‘’']+)[’'](?!\w)",r"‚\1‘",r)
    return r.replace("\1","„").replace("\2","“").replace("'","’")
out["luther1912"]={k:(ti,lo,anf(t)) for k,(ti,lo,t) in out["luther1912"].items()}
if "-t" in sys.argv:
    print([ (k,v[2][:120]) for k,v in out["luther1912"].items() if re.search("[„“‚‘’]",v[2])][:12])
    for L in out:
        z={}
        for k,v in out[L].items():
            for ch in v[2]:
                if not ch.isalnum() and ch not in " ,.;:!?()-": z.setdefault(ch,[]).append((k,v[2][:70]))
        print(L,{c_:(len(x),x[:2]) for c_,x in z.items()})
        print("   kurz",[(k,v[2]) for k,v in out[L].items() if len(v[2])<9][:8],"lang",[(k,len(v[2])) for k,v in out[L].items() if len(v[2])>620][:6],"klein nach Leer",[ (k,v[2][:40]) for k,v in out[L].items() if re.match(r"[,;.)]",v[2])][:5])
pickle.dump((out,BT,CAN,KJV),open("../fertig.pkl","wb"))
def kurve(t,a,z):
    o=False; r=""
    for i,ch in enumerate(t):
        if ch=='"':
            auf=not o if (i==0 or t[i-1] in " (“") else False; ch=a if auf else z; o=auf
        r+=ch
    return r
for L,a,z in (("riveduta1927","“","”"),("gdanska1881","„","”")):
    out[L]={k:(ti,lo,kurve(t.replace("_"," "),a,z)) for k,(ti,lo,t) in out[L].items()}
out["statenvertaling"]={k:(ti,lo,t.replace("'","’")) for k,(ti,lo,t) in out["statenvertaling"].items()}
out["bsb"]={k:(ti,lo,t.replace("...","…").replace("… ","… ",1)) for k,(ti,lo,t) in out["bsb"].items()}
import os,hashlib
for L in out:
    c_=0
    for k,(ti,lo,t) in list(out[L].items()):
        t2=n(re.sub(r"([,;:!?.])(?=[^\W\d_])",r"\1 ",t)); t2=re.sub(r"\s+([,;.])",r"\1",t2) if L!="bsb" else t2
        if t2!=t:
            c_+=1
            if c_<4: print("Abstand",L,k,t[:0],[m.group() for m in re.finditer(r".{6}[,;:!?.][^\W\d_].{4}|.{5}\s[,;.].{3}",t)][:2])
        out[L][k]=(ti,lo,t2)
    print(L,"Abstände",c_)
Z=ZIEL
if "-w" in sys.argv:
    if os.path.exists(Z+"bpm.txt"): os.remove(Z+"bpm.txt")
    for L,O in out.items():
        with open(Z+L+".txt","w",encoding="utf8",newline="\n") as f:
            for k in CAN:
                if k not in O or not O[k][2]: continue
                ti,lo,t=O[k]; assert "\t" not in t and "\n" not in t
                if ti: f.write(f"{k[0]}\t{k[1]}\t0\t{ti}\n")
                f.write("\t".join([k[0],str(k[1]),str(k[2]),t]+([f"{lo[1]}:{lo[2]}"] if lo else []))+"\n")
        print(L,hashlib.sha256(open(Z+L+".txt","rb").read()).hexdigest()[:16],os.path.getsize(Z+L+".txt"))
    for k in [("GEN",1,1),("PSA",23,1),("PSA",46,1),("PSA",51,10),("PSA",34,18),("PSA",55,22),("JOL",2,28),("MAL",4,2),("JHN",3,16),("JHN",10,11),("ACT",19,41),("2CO",13,14),("REV",22,21)]:
        for L in out: print(k,L,out[L][k][1:] )
