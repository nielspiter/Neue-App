# Sieben Vergleichsecken, die auch klein eindeutig aufsteigen. Die Bilder 2 bis 5 aus dem Bildmodell sahen fast gleich aus; darum entstehen
# diese Stufen aus Bild 1 (makellos) und Bild 6 (stark benutzt), das von der Ecke her immer weiter hineinreicht.
# Alle sieben bekommen danach Ausschnitt, Massstab, Farbe, Tisch und Licht der eigenen Eckfotos (corner-0 bis 3 aus fotos.py), damit man vergleichen kann.
# Aufruf: python3 stufen.py <Ordner mit valtago-stufe-*.png> <Ziel>
import sys,numpy as np
from PIL import Image
from scipy import ndimage as nd
Q,Z=sys.argv[1:3];L=lambda i:np.asarray(Image.open(f'{Q}/valtago-stufe-{i}.png').convert('RGB')).astype('f4')
eins,sechs=L(1),L(6);n=1024;X0,Y0=58,941
rs=np.random.RandomState(7);R=lambda s:nd.zoom(rs.rand(n//s+3,n//s+3),s,order=1)[:n,:n]
y,x=np.mgrid[0:n,0:n].astype('f4');zurEcke=np.hypot(x-X0,y-Y0);rand=np.minimum(np.abs(x-X0),np.abs(y-Y0));rau=(R(9)-.5)+(R(23)-.5)*.9
def stufe(ecke,band,luecken,flaeche,weich=.16,rauh=.35):
    a=np.clip((ecke*(1+rau*rauh)-zurEcke)/(ecke*weich),0,1);a=a*a*(3-2*a)
    b=np.clip((band*(1+rau*.8)-rand)/(band*.5+1),0,1)*np.clip((R(41)*.6+R(17)*.4-luecken)*7,0,1)*np.clip(1.5-zurEcke/900,.4,1) if band else 0
    return np.maximum(np.maximum(a,b),flaeche)[...,None]
# Kleine Spuren direkt auf dem Bogen der makellosen Ecke: heller Karton mit Fasern, nur innerhalb der Karte
def bogen(tiefe,winkel):
    r=74;cx,cy=X0-1+r,Y0+1-r;d=r-np.hypot(x-cx,y-cy);w=np.degrees(np.arctan2(y-cy,cx-x))-45;fein=nd.gaussian_filter(rs.rand(n,n),2.1);fein=(fein-fein.mean())/fein.std()
    t=tiefe*np.clip(1-(np.abs(w)/(winkel*(1+rau*.6)))**2,0,1)*(1+rau*1.1+fein*.17);m=np.clip((t-d)/7+.2,0,1)*(d>-1)*(x<cx+20)*(y>cy-20)
    farbe=np.array([246,242,234])[None,None]*(1+fein[...,None]*.02)-np.clip(1-np.abs(d-t)/3,0,1)[...,None]*16
    return farbe,nd.gaussian_filter(m,1.)[...,None]
def misch(u,o,m): return u*(1-m)+o*m
B2=misch(eins,*bogen(21,30));B3=misch(misch(eins,*bogen(36,48)),sechs,stufe(1,20,.52,0)*(zurEcke>120)[...,None])
B4=misch(eins,sechs,stufe(215,46,.40,.12,weich=.55,rauh=.12));B5=misch(eins,sechs,stufe(330,82,.20,.30,weich=.7,rauh=.10))
F={1:eins,2:B2,3:B3,4:B4,5:B5,6:sechs,7:L(7)}
RADIUS={1:74,2:74,3:76,4:158,5:160,6:162,7:84} # benutzte Ecken sind runder
def abstand(r): # Tiefe innerhalb der Karte, aussen negativ
    qx=np.maximum(X0+r-x,0);qy=np.maximum(y-(Y0-r),0);return np.where((qx>0)&(qy>0),r-np.hypot(qx,qy),np.minimum(x-X0,Y0-y))
def farbe(im):
    """Grelles Blau wird das Nachtblau der Beispielkarte, der graue Rand dunkler; heller Karton bleibt hell und faellt darum auf."""
    grau=(im[...,0]+im[...,1])/2;blau=np.clip((im[...,2]-grau-14)/95,0,1)[...,None]
    ton=218*np.clip(im/246,0,1.05)**1.75;ton=ton.mean(-1,keepdims=True)*.55+ton*.45
    return ton*(1-blau)+(np.array([35,31,78])[None,None]+np.clip(grau-4,0,255)[...,None]*np.array([.62,.62,.60]))*blau
def tisch():
    r=lambda s:nd.gaussian_filter(rs.rand(n,n),s);z=lambda a:(a-a.mean())/a.std()
    g=58+z(r(1))*2.2+z(r(3))*2.4+z(r(7))*2;return np.stack([g*.97,g,g*1.05],-1)
for i in range(1,8):
    d=abstand(RADIUS[i])+(rau*1.6 if i in (4,5,6) else 0);a=nd.gaussian_filter(np.clip(d+.5,0,1),.7)
    bg=tisch()
    for dx,dy,r,s in((11,15,14,.42),(2.4,4,2.8,.5)): bg=bg*(1-s*nd.gaussian_filter(nd.shift(a,(dy,dx),order=1,mode='nearest'),r)[...,None])
    im=bg*(1-a[...,None])+farbe(F[i])*a[...,None]
    b,h=425,313;Image.fromarray(np.clip(im,0,255).astype('u1')).crop((0,Y0+51-h,b,Y0+51)).resize((480,354),Image.LANCZOS).save(f'{Z}/stufe-{i}.jpg',quality=88)
