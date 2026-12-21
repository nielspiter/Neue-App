import subprocess,re,json,sys
from concurrent.futures import ThreadPoolExecutor
G=lambda *a: subprocess.run(["git","-C","/home/user/Neue-App",*a],capture_output=True,text=True,errors="replace").stdout
B="origin/claude/project-thread-hebc7k"
refs=[r for r in G("for-each-ref","--format=%(refname:short)","refs/remotes/origin").split() if re.search(r"leitbild$|handfest-erechnung$|gp-0356-auswahl$|project-thread-(e4wcma|u2jka9)$",r) and not re.search("zugang2|konto1",r)]
base=set(x.split("/")[1] for x in G("ls-tree","--name-only",B,"Apps/").split())
own={}
def top(r):
    c={}
    for f in G("diff","--name-only",f"{B}...{r}","--","Apps").split():
        a=f.split("/")[1]; c[a]=c.get(a,0)+1
    return r,c
with ThreadPoolExecutor(8) as p:
    for r,c in p.map(top,refs):
        if c: own[max(c,key=c.get)]=r
own["Wiederwert"]="origin/claude/project-thread-e4wcma"
for a in base: own.setdefault(a,B)
rec=set(re.sub(r"\.ts$","",x.split("/")[-1]) for x in G("ls-tree","--name-only",B,"proxy/src/recipes/").split())
def scan(it):
    a,r=it; o={"app":a,"ref":r.split("claude/")[1]}
    src=G("grep","-nE",r'appID: *"|recipeID: *"|recipe(ID)? *= *"',r,"--",f"Apps/{a}/Sources")
    ids=set(re.findall(r'(?:appID: *|recipeID: *|recipe(?:ID)? *= *)"([a-z-]+)"',src))
    o["ki"]=sorted(ids); o["ki_fehlt"]=sorted(ids-rec)
    fl=G("grep","-nE",r'(static|let|var) .*(vailable|eleased|nabled|isOn|isReady|exists)[^=]*= *false',r,"--",f"Apps/{a}/Sources")
    o["schalter_aus"]=[l.split(":",2)[1].split("/")[-1]+":"+l.split(":",3)[2]+" "+l.split(":",3)[3].strip()[:70] for l in fl.splitlines()][:8]
    o["todo"]=len(G("grep","-nE",r"TODO|FIXME|Platzhalter|placeholder data",r,"--",f"Apps/{a}/Sources").splitlines())
    o["leer"]=len(G("grep","-nE",r"Button\([^)]*\) *\{ *\}|action: *\{ *\}",r,"--",f"Apps/{a}/Sources").splitlines())
    de=G("show",f"{r}:Apps/{a}/Resources/de.lproj/Localizable.strings")
    o["bald"]=[m[:110] for m in re.findall(r'^.*= *".*(?:[Kk]ommt bald|[Dd]emnächst|noch nicht (?:verfügbar|eingerichtet|möglich)|in Arbeit).*$',de,re.M)][:6]
    n=lambda t:set(re.findall(r'^\s*"([^"]+)"\s*=',t,re.M)); k=n(de); m={}
    for l in "en fr es it pt nl pl".split():
        x=n(G("show",f"{r}:Apps/{a}/Resources/{l}.lproj/Localizable.strings")); 
        if len(k-x): m[l]=len(k-x) if x else "fehlt"
    o["texte"]=len(k); o["sprachen_luecken"]=m
    t=G("ls-tree","-r","--name-only",r,f"Apps/{a}").splitlines()
    o["swift"]=sum(x.endswith(".swift") and "/Sources/" in x for x in t); o["testdateien"]=sum("/Tests/" in x for x in t)
    o["tests"]=len(G("grep","-hE",r"func test",r,"--",f"Apps/{a}/Tests").splitlines())
    o["papiere"]=[x for x in "SOLL LEITBILD BEGRUENDUNG VORSTELLUNG UEBERGABE".split() if f"Apps/{a}/{x}.md" in t]
    s=G("show",f"{r}:Apps/{a}/SOLL.md"); o["soll_offen"]=len(re.findall(r"\| *(?:offen|teilweise|❌|🟡|⬜)",s,re.I)); o["soll_ok"]=len(re.findall(r"\| *(?:erfüllt|✅|ja)\b",s,re.I))
    o["web"]=len(G("grep","-lE",r"URLSession|https://",r,"--",f"Apps/{a}/Sources").splitlines())
    return o
with ThreadPoolExecutor(8) as p: out=sorted(p.map(scan,own.items()),key=lambda x:x["app"])
json.dump(out,open(sys.argv[1],"w"),ensure_ascii=False,indent=1)
for o in out: print(o["app"],"|",o["ref"],"| KI",",".join(o["ki"]) or "-",("!!FEHLT "+str(o["ki_fehlt"])) if o["ki_fehlt"] else "","| Swift",o["swift"],"Tests",o["tests"],"| leer",o["leer"],"todo",o["todo"],"| aus",len(o["schalter_aus"]),"| bald",len(o["bald"]),"| Lücken",o["sprachen_luecken"],"| SOLL",o["soll_ok"],"/",o["soll_offen"],"|",",".join(x[0] for x in o["papiere"]))
