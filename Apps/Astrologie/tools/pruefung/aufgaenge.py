"""Auf-/Untergang, Mondphase, Aszendent bis 80° Breite an 1500 Zufallstagen gegen Swiss Ephemeris; wie vergleich.py, main.swift = swift/aufgaenge.swift.txt."""
import sys,random,subprocess,swisseph as swe,numpy as np
random.seed(5); rows=[]
for i in range(1500): rows.append((random.randint(0,2524608000),random.uniform(-80,80),random.uniform(-180,180)))
inp="".join(f"{a} {b!r} {c!r}\n" for a,b,c in rows)
r=subprocess.run(["docker","run","--rm","-i","-v",f"{sys.argv[1]}:/w","mirror.gcr.io/library/swift:6.0","/w/prog","x"],input=inp,capture_output=True,text=True); print(r.stderr[-500:])

stat={}
ph=[];il=[];asc=[];mc=[]
for (t,la,lo),l in zip(rows,r.stdout.splitlines()):
    p=l.split("|"); jd=t/86400+2440587.5
    for bi,(b,n) in enumerate(((0,"Sonne"),(1,"Mond"),(6,"Saturn"),(3,"Venus"))):
        mine=[(x[0],float(x[1:])) for x in p[bi].split(",") if x]
        ref=[]
        for f,c in ((1,"r"),(2,"s")):
            q=jd
            for _ in range(3):
                res,tt=swe.rise_trans(q,b,f|(swe.BIT_DISC_CENTER if b>1 else 0)|swe.BIT_NO_REFRACTION*0,(lo,la,0),1013.25,10,swe.FLG_MOSEPH)
                if res!=0 or tt[0]>jd+1: break
                ref.append((c,(tt[0]-2440587.5)*86400)); q=tt[0]+0.001
        s=stat.setdefault(n+(" <60" if abs(la)<60 else " 60-80"),{"d":[],"fehlt":0,"n":0})
        s["n"]+=len(ref)
        for c,x in ref:
            k=[abs(x-y) for cc,y in mine if cc==c]
            if k and min(k)<1800: s["d"].append(min(k))
            else: s["fehlt"]+=1
    e,i,a,m=map(float,p[4].split(","))
    s0=swe.calc_ut(jd,0,swe.FLG_MOSEPH)[0][0]; m0=swe.calc_ut(jd,1,swe.FLG_MOSEPH)[0][0]
    ph.append(abs((e-(m0-s0)+180)%360-180)); il.append(abs(i-swe.pheno_ut(jd,1,swe.FLG_MOSEPH)[1]))
    h,am=swe.houses(jd,la,lo,b'W'); asc.append((abs((a-am[0]+180)%360-180),la)); mc.append((abs((m-am[1]+180)%360-180),la))
for n,s in stat.items(): d=np.array(s["d"]); print(n,"n",s["n"],"fehlt",s["fehlt"],"max s %.0f  p99 %.0f  median %.1f"%(d.max(),np.percentile(d,99),np.median(d)))
print("Phase max",max(ph),"Beleuchtung max",max(il),"Asc max",max(asc),"MC max",max(mc), "Asc falsch >1:",sum(x[0]>1 for x in asc), "MC>1", sum(x[0]>1 for x in mc))
print([x for x in asc if x[0]>1][:5])
