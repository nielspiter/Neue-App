import json,subprocess,os,re,collections
from concurrent.futures import ThreadPoolExecutor
R="/home/user/Neue-App"
def G(*a,b=False):
    o=subprocess.run(["git","-C",R,*a],capture_output=True).stdout
    return o if b else o.decode(errors="replace")
subprocess.run(["git","-C",R,"fetch","-q","origin"])
apps={x["app"]:x["zweig"] for x in json.load(open("../hb/testapps/apps.json"))}; apps["Restitu"]="claude/sammelklagen-leitbild"
refs=G("for-each-ref","--format=%(refname:short)","refs/remotes/origin").split()
def one(it):
    a,z=it; base="origin/"+z; c=[base]+[r for r in refs if r.startswith(base.replace("-leitbild",""))and("lauf" in r)]
    best=(0,None,[])
    for r in c:
        fs=[f for f in G("ls-tree","-r","--name-only",r,"docs/screenshots").splitlines() if re.match(rf"docs/screenshots/{a}-[^/]*\.(jpg|png)$",f)]
        if not fs: continue
        t=int(G("log","-1","--format=%ct",r,"--",*fs[:3]) or 0)
        if t>best[0]: best=(t,r,fs)
    t,r,fs=best; os.makedirs(a,exist_ok=True)
    for f in fs: open(f"{a}/{os.path.basename(f)}","wb").write(G("show",f"{r}:{f}",b=True))
    return a,r,t,[os.path.basename(f) for f in fs]
with ThreadPoolExecutor(8) as p: res=sorted(p.map(one,apps.items()))
import datetime
json.dump(res,open("liste.json","w"),indent=0)
for a,r,t,fs in res: print(a,"|",(r or "-").replace("origin/claude/",""),"|",datetime.datetime.fromtimestamp(t).strftime("%d.%m.") if t else "-","|",len(fs),"|"," ".join(f[len(a)+1:-4] for f in fs)[:230])
