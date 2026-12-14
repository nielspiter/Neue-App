import sys,os,random,ephem; sys.path.insert(0,os.path.dirname(__file__)); from astro_ref import *
from math import *
random.seed(2); wa=wz=0
B={'sun':ephem.Sun,'moon':ephem.Moon,'mars':ephem.Mars,'jupiter':ephem.Jupiter,'saturn':ephem.Saturn,'venus':ephem.Venus}
for k in range(300):
    y=random.randint(1990,2040);jd=julian_day(y,random.randint(1,12),random.randint(1,28),random.random()*24)
    lat=random.uniform(-60,60);lon=random.uniform(-180,180);P=positions(jd,y)
    o=ephem.Observer();o.lat=str(lat);o.lon=str(lon);o.date=ephem.Date(jd-2415020.0);o.pressure=0
    for n,c in B.items():
        b=c(o); alt,az=horizontal(P[n][0],P[n][1],jd,lat,lon)
        if n=='moon': continue  # Mond: Parallaxe bis 1° (topozentrisch), separat
        wa=max(wa,abs(alt-degrees(b.alt))); 
        if abs(alt)<80: wz=max(wz,abs((az-degrees(b.az)+180)%360-180))
print('alt max',round(wa,3),'az max',round(wz,3))
