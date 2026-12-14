# Referenz in Python, 1:1 wie Apps/Astrologie/Sources/Astro/Ephemeris.swift
from math import *
R=pi/180
def norm(x): return x%360.0
def julian_day(y,mo,d,h):  # UTC, Gregorian
    if mo<=2: y-=1; mo+=12
    A=y//100; B=2-A+A//4
    return floor(365.25*(y+4716))+floor(30.6001*(mo+1))+d+B-1524.5+h/24.0
def delta_t(year):
    t=year
    if t<1900: u=(t-1820)/100; return -20+32*u*u
    if t<1920: u=t-1900; return -2.79+1.494119*u-0.0598939*u**2+0.0061966*u**3-0.000197*u**4
    if t<1941: u=t-1920; return 21.20+0.84493*u-0.076100*u**2+0.0020936*u**3
    if t<1961: u=t-1950; return 29.07+0.407*u-u**2/233+u**3/2547
    if t<1986: u=t-1975; return 45.45+1.067*u-u**2/260-u**3/718
    if t<2005: u=t-2000; return 63.86+0.3345*u-0.060374*u**2+0.0017275*u**3+0.000651814*u**4+0.00002373599*u**5
    if t<2050: u=t-2000; return 62.92+0.32217*u+0.005589*u**2
    u=(t-1820)/100; return -20+32*u*u
EL={ # a,e,I,L,peri,node  + rates per century (JPL Table 1, J2000 ecliptic)
'mercury':[(0.38709927,0.20563593,7.00497902,252.25032350,77.45779628,48.33076593),(0.00000037,0.00001906,-0.00594749,149472.67411175,0.16047689,-0.12534081)],
'venus':[(0.72333566,0.00677672,3.39467605,181.97909950,131.60246718,76.67984255),(0.00000390,-0.00004107,-0.00078890,58517.81538729,0.00268329,-0.27769418)],
'earth':[(1.00000261,0.01671123,-0.00001531,100.46457166,102.93768193,0.0),(0.00000562,-0.00004392,-0.01294668,35999.37244981,0.32327364,0.0)],
'mars':[(1.52371034,0.09339410,1.84969142,-4.55343205,-23.94362959,49.55953891),(0.00001847,0.00007882,-0.00813131,19140.30268499,0.44441088,-0.29257343)],
'jupiter':[(5.20288700,0.04838624,1.30439695,34.39644051,14.72847983,100.47390909),(-0.00011607,-0.00013253,-0.00183714,3034.74612775,0.21252668,0.20469106)],
'saturn':[(9.53667594,0.05386179,2.48599187,49.95424423,92.59887831,113.66242448),(-0.00125060,-0.00050991,0.00193609,1222.49362201,-0.41897216,-0.28867794)],
'uranus':[(19.18916464,0.04725744,0.77263783,313.23810451,170.95427630,74.01692503),(-0.00196176,-0.00004397,-0.00242939,428.48202785,0.40805281,0.04240589)],
'neptune':[(30.06992276,0.00859048,1.77004347,-55.12002969,44.96476227,131.78422574),(0.00026291,0.00005105,0.00035372,218.45945325,-0.32241464,-0.00508664)],
'pluto':[(39.48211675,0.24882730,17.14001206,238.92903833,224.06891629,110.30393684),(-0.00031596,0.00005170,0.00004818,145.20780515,-0.04062942,-0.01183482)],
}
def helio(name,T):
    e0,r=EL[name]; a,e,I,L,w,O=[e0[i]+r[i]*T for i in range(6)]
    M=norm(L-w); om=w-O
    Mr=M*R; E=Mr+e*sin(Mr)
    for _ in range(8): E=E-(E-e*sin(E)-Mr)/(1-e*cos(E))
    xp=a*(cos(E)-e); yp=a*sqrt(1-e*e)*sin(E)
    co,so=cos(om*R),sin(om*R); cO,sO=cos(O*R),sin(O*R); cI,sI=cos(I*R),sin(I*R)
    x=(co*cO-so*sO*cI)*xp+(-so*cO-co*sO*cI)*yp
    y=(co*sO+so*cO*cI)*xp+(-so*sO+co*cO*cI)*yp
    z=(so*sI)*xp+(co*sI)*yp
    return x,y,z
PREC=5028.796195/3600.0  # Grad je Jahrhundert (allgemeine Präzession in Länge)
def geo_lon_lat(name,T):
    ex,ey,ez=helio('earth',T)
    if name=='sun': x,y,z=-ex,-ey,-ez
    else:
        px,py,pz=helio(name,T); x,y,z=px-ex,py-ey,pz-ez
    lon=norm(atan2(y,x)/R+PREC*T); lat=atan2(z,hypot(x,y))/R
    return lon,lat
def moon(dd):  # dd = JD_TT - 2451543.5 (Schlyter)
    N=norm(125.1228-0.0529538083*dd); i=5.1454; w=norm(318.0634+0.1643573223*dd)
    e=0.054900; M=norm(115.3654+13.0649929509*dd)
    Ms=norm(356.0470+0.9856002585*dd); ws=norm(282.9404+4.70935e-5*dd)
    E=M*R+e*sin(M*R)*(1+e*cos(M*R))
    for _ in range(5): E=E-(E-e*sin(E)-M*R)/(1-e*cos(E))
    xv=cos(E)-e; yv=sqrt(1-e*e)*sin(E); v=atan2(yv,xv)/R
    cN,sN=cos(N*R),sin(N*R); vw=(v+w)*R
    x=cN*cos(vw)-sN*sin(vw)*cos(i*R); y=sN*cos(vw)+cN*sin(vw)*cos(i*R); z=sin(vw)*sin(i*R)
    lon=atan2(y,x)/R; lat=atan2(z,hypot(x,y))/R
    Ls=Ms+ws; Lm=M+w+N; D=Lm-Ls; F=Lm-N
    s=lambda a: sin(a*R)
    lon+=(-1.274*s(M-2*D)+0.658*s(2*D)-0.186*s(Ms)-0.059*s(2*M-2*D)-0.057*s(M-2*D+Ms)+0.053*s(M+2*D)
          +0.046*s(2*D-Ms)+0.041*s(M-Ms)-0.035*s(D)-0.031*s(M+Ms)-0.015*s(2*F-2*D)+0.011*s(M-4*D))
    lat+=(-0.173*s(F-2*D)-0.055*s(M-F-2*D)-0.046*s(M+F-2*D)+0.033*s(F+2*D)+0.017*s(2*M+F))
    return norm(lon),lat
def positions(jd_ut,year):
    jd=jd_ut+delta_t(year)/86400.0; T=(jd-2451545.0)/36525.0
    out={n:geo_lon_lat(n,T) for n in ['sun','mercury','venus','mars','jupiter','saturn','uranus','neptune','pluto']}
    out['moon']=moon(jd-2451543.5)
    out['node']=(norm(125.04452-1934.136261*T),0.0)
    return out
def obliquity(T): return 23.439291-0.0130042*T
def gmst(jd_ut):
    T=(jd_ut-2451545.0)/36525.0
    return norm(280.46061837+360.98564736629*(jd_ut-2451545.0)+0.000387933*T*T-T**3/38710000.0)
def angles(jd_ut,lat,lon_east):
    T=(jd_ut-2451545.0)/36525.0; eps=obliquity(T)*R
    ramc=norm(gmst(jd_ut)+lon_east)*R; phi=lat*R
    mc=norm(atan2(sin(ramc),cos(ramc)*cos(eps))/R)
    asc=norm(atan2(cos(ramc),-(sin(ramc)*cos(eps)+tan(phi)*sin(eps)))/R)
    return asc,mc,ramc/R,eps/R
def placidus(jd_ut,lat,lon_east):
    asc,mc,ramc,eps=angles(jd_ut,lat,lon_east); e=eps*R; phi=lat*R
    def cusp(f,below):
        lam=norm(ramc+ (180 if below else 0))*R
        for _ in range(50):
            dec=asin(sin(e)*sin(lam)); x=-tan(phi)*tan(dec); x=max(-1,min(1,x)); dsa=acos(x)/R
            ra = ramc+180-f*(180-dsa) if below else ramc+f*dsa
            new=atan2(sin(ra*R),cos(ra*R)*cos(e))
            if abs(((new-lam+pi)%(2*pi))-pi)<1e-9: lam=new;break
            lam=new
        return norm(lam/R)
    c={1:asc,10:mc,11:cusp(1/3,False),12:cusp(2/3,False),2:cusp(2/3,True),3:cusp(1/3,True)}
    for k in [4,5,6,7,8,9]: c[k]=norm(c[k-6 if k>6 else k+6]+180) if False else None
    c[4]=norm(mc+180);c[5]=norm(c[11]+180);c[6]=norm(c[12]+180);c[7]=norm(asc+180);c[8]=norm(c[2]+180);c[9]=norm(c[3]+180)
    return [c[i] for i in range(1,13)], cusp(1.0,False)
def horizontal(lon,lat_ecl,jd_ut,lat,lon_east):
    """Ekliptik (Datum) -> Höhe/Azimut (Azimut ab Nord über Ost), ohne Refraktion."""
    T=(jd_ut-2451545.0)/36525.0; e=obliquity(T)*R; l=lon*R; b=lat_ecl*R
    ra=atan2(sin(l)*cos(e)-tan(b)*sin(e),cos(l)); dec=asin(sin(b)*cos(e)+cos(b)*sin(e)*sin(l))
    H=(gmst(jd_ut)+lon_east)*R-ra; phi=lat*R
    alt=asin(sin(phi)*sin(dec)+cos(phi)*cos(dec)*cos(H))
    az=atan2(-cos(dec)*sin(H), sin(dec)*cos(phi)-cos(dec)*sin(phi)*cos(H))
    return alt/R, norm(az/R)
def moon_topocentric_alt(alt): return alt-0.9507*cos(alt*R)  # Mond-Parallaxe (mittlere Horizontalparallaxe)
