import sys,random,ephem; sys.path.insert(0,__import__('os').path.dirname(__file__)); from astro_ref import *
from math import *
random.seed(1); worst={}
B={'sun':ephem.Sun,'moon':ephem.Moon,'mercury':ephem.Mercury,'venus':ephem.Venus,'mars':ephem.Mars,'jupiter':ephem.Jupiter,'saturn':ephem.Saturn,'uranus':ephem.Uranus,'neptune':ephem.Neptune,'pluto':ephem.Pluto}
def dif(a,b): return abs((a-b+180)%360-180)
wa=0;wh=0
for k in range(400):
    y=random.randint(1925,2045);mo=random.randint(1,12);d=random.randint(1,28);h=random.random()*24
    jd=julian_day(y,mo,d,h); P=positions(jd,y)
    dt=ephem.Date(jd-2415020.0)
    for n,cls in B.items():
        b=cls(dt); ec=ephem.Ecliptic(b,epoch=dt); el=degrees(ec.lon)
        worst[n]=max(worst.get(n,0),dif(P[n][0],el))
    lat=random.uniform(-60,60); lon=random.uniform(-180,180)
    asc,mc,ramc,eps=angles(jd,lat,lon)
    o=ephem.Observer(); o.lat=str(lat); o.lon=str(lon); o.date=dt; o.pressure=0; o.epoch=dt
    # Aszendent: Ekliptikpunkt muss im Osten auf dem Horizont liegen
    eq=ephem.Equatorial(ephem.Ecliptic(radians(asc),0,epoch=dt),epoch=dt)
    fb=ephem.FixedBody(); fb._ra=eq.ra; fb._dec=eq.dec; fb._epoch=dt; fb.compute(o)
    wa=max(wa,abs(degrees(fb.alt))); assert 0<degrees(fb.az)<180, (degrees(fb.az),lat)
    cs,asc2=placidus(jd,lat,lon); wh=max(wh,dif(asc,asc2))
print({k:round(v,4) for k,v in worst.items()}); print('asc alt max',round(wa,4),'placidus asc check',round(wh,6))
