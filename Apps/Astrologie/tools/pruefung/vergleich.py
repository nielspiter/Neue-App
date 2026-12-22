"""3000 Zufallszeitpunkte 1920–2050 gegen Swiss Ephemeris. Vorher: Sources/Astro/*.swift + swift/positionen.swift.txt (als main.swift) in einen Ordner,
dort `swiftc -O *.swift -o prog` (Linux-Image swift:6.0), dann: python3 vergleich.py <Ordner>"""
import sys,random,subprocess,numpy as np,swisseph as swe
binv=sys.argv[1]
random.seed(7)
rows=[]
for i in range(3000):
    jd=random.uniform(2422324.5,2469807.5) # 1920-2050
    rows.append((jd,random.uniform(-65,65),random.uniform(-180,180)))
inp="\n".join(f"{a!r} {b!r} {c!r}" for a,b,c in rows)+"\n"
out=subprocess.run(["docker","run","--rm","-i","-v",f"{binv}:/w","mirror.gcr.io/library/swift:6.0","/w/prog"],input=inp,capture_output=True,text=True)
if out.returncode: print(out.stderr[-2000:])
M=np.array([[float(x) for x in l.split()] for l in out.stdout.splitlines()])
names="sun moon mercury venus mars jupiter saturn uranus neptune pluto node".split()
ids=[0,1,2,3,4,5,6,7,8,9,10]
def d(a,b): return (a-b+180)%360-180
F=swe.FLG_MOSEPH
R=[]
for jd,lat,lon in rows:
    r=[swe.calc_ut(jd,i,F)[0][0] for i in ids]
    c,am=swe.houses(jd,lat,lon,b'P')
    r+= [am[0],am[1]]+list(c)
    for b,parallax in ((0,1),(1,1)):
        x=swe.calc_ut(jd,b,F|swe.FLG_EQUATORIAL)[0]
        swe.set_topo(lon,lat,0)
        x=swe.calc_ut(jd,b,F|swe.FLG_TOPOCTR)[0]
        az=swe.azalt(jd,swe.ECL2HOR,(lon,lat,0),0,0,x[:3])
        r+=[az[1],(az[0]+180)%360]
    R.append(r)
R=np.array(R)
D=np.abs(d(M,R))
lab=names+["asc","mc"]+[f"h{i}" for i in range(1,13)]+["sunalt","sunaz","moonalt","moonaz"]
for i,l in enumerate(lab):
    extra=""
    if i<13: extra=f" falscher Grad {100*np.mean(np.floor(M[:,i])!=np.floor(R[:,i])):.1f} %  falsches Zeichen {100*np.mean(np.floor(M[:,i]/30)!=np.floor(R[:,i]/30)):.2f} %"
    print(f"{l:8s} max {D[:,i].max():.4f} mittel {D[:,i].mean():.4f}{extra}")
