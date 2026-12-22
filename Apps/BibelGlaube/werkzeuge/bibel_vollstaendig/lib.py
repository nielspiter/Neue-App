import os; HIER=os.path.dirname(os.path.abspath(__file__)); ZIEL=os.path.join(HIER,"../../Resources/Bibel/"); ALT=os.environ.get("BIBEL_ALT",ZIEL)  # ALT: frühere .txt-Dateien als Vergleich
import re,json,collections,xml.etree.ElementTree as ET
K=("GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB PSA PRO ECC SNG ISA JER LAM EZK DAN HOS JOL AMO OBA JON MIC NAM HAB ZEP HAG ZEC MAL MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB JAS 1PE 2PE 1JN 2JN 3JN JUD REV").split()
OS="Gen Exod Lev Num Deut Josh Judg Ruth 1Sam 2Sam 1Kgs 2Kgs 1Chr 2Chr Ezra Neh Esth Job Ps Prov Eccl Song Isa Jer Lam Ezek Dan Hos Joel Amos Obad Jonah Mic Nah Hab Zeph Hag Zech Mal Matt Mark Luke John Acts Rom 1Cor 2Cor Gal Eph Phil Col 1Thess 2Thess 1Tim 2Tim Titus Phlm Heb Jas 1Pet 2Pet 1John 2John 3John Jude Rev".split()
def n(s): return re.sub(r"\s+"," ",s).strip()
def js(f):
    d={};J=json.load(open(f,encoding="utf8"))
    bs=J["books"]
    for i,b in enumerate(bs[:66]):
        for c in b["chapters"]:
            for v in c["verses"]: d[(K[i],c["chapter"],v["verse"])]=n(v["text"])
    return d
def osis(f):
    d={}
    for v in (e for e in ET.parse(f).iter() if e.tag.split("}")[-1]=="verse"):
        o=v.get("osisID")
        if not o: continue
        b,c,x=o.split(".")
        if b in OS: d[(K[OS.index(b)],int(c),int(x))]=n(itx(v))
    return d
def itx(e):
    s=e.text or ""
    for x in e:
        if x.tag.split("}")[-1]!="note": s+=itx(x)
        s+=x.tail or ""
    return s
def usfx(f,skip=("f","x","fe","s","d_","ref_","fig","h","toc","r","cp","rem","ide","id","mt","qa_","ms","mr","sr","cl")):
    d=collections.OrderedDict();st={"b":None,"c":0,"v":None}
    def add(t):
        if t and st["v"] is not None and st["b"] in K:
            k=(st["b"],st["c"],st["v"]);d[k]=d.get(k,"")+t
    def walk(e):
        t=e.tag
        if t=="book": st.update(b=e.get("id"),c=0,v=None)
        if t=="c": st.update(c=int(e.get("id")),v=None)
        if t=="v": st["v"]=int(re.match(r"\d+",e.get("id")).group())
        if t=="ve": st["v"]=None
        if t in ("p","q","b","d"): add(" ")
        if t not in skip:
            add(e.text)
            for x in e: 
                walk(x); add(x.tail)
        
    r=ET.parse(f).getroot(); walk(r)
    return {k:n(v) for k,v in d.items() if n(v)}
def zef(f):
    d={}
    for b in ET.parse(f).iter("BIBLEBOOK"):
        i=int(b.get("bnumber"))-1
        if i>=66: continue
        for c in b.iter("CHAPTER"):
            for v in c.iter("VERS"): d[(K[i],int(c.get("cnumber")),int(v.get("vnumber")))]=n("".join(v.itertext()))
    return d
R=ZIEL
def app(t):
    d={}
    for l in open(R+t+".txt",encoding="utf8"):
        b,c,v,x=l.rstrip("\n").split("\t"); d[(b,int(c),int(v))]=x
    return d
def cnt(d):
    r=collections.Counter()
    for b,c,v in d: r[(b,c)]=max(r[(b,c)],v)
    return r
