# Sieben Vergleichsecken, die auch klein eindeutig aufsteigen. Die Bilder 2 bis 5 aus dem Bildmodell sahen fast gleich aus; darum entstehen
# diese Stufen aus Bild 1 (makellos) und Bild 6 (stark benutzt), das von der Ecke her immer weiter hineinreicht. 1, 6 und 7 sind unveraendert.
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
    r=74;cx,cy=X0-1+r,Y0+1-r;d=r-np.hypot(x-cx,y-cy);w=np.degrees(np.arctan2(y-cy,cx-x))-45;fein=nd.gaussian_filter(rs.rand(n,n),1.3);fein=(fein-fein.mean())/fein.std()
    t=tiefe*np.clip(1-(np.abs(w)/(winkel*(1+rau*.6)))**2,0,1)*(1+rau*1.1+fein*.22);m=np.clip((t-d)/2,0,1)*(d>-1)*(x<cx+20)*(y>cy-20)
    farbe=np.array([246,242,234])[None,None]*(1+fein[...,None]*.045)-np.clip(1-np.abs(d-t)/3,0,1)[...,None]*38
    return farbe,nd.gaussian_filter(m,.7)[...,None]
def misch(u,o,m): return u*(1-m)+o*m
B2=misch(eins,*bogen(27,25));B3=misch(misch(eins,*bogen(34,46)),sechs,stufe(1,20,.52,0)*(zurEcke>120)[...,None])
B4=misch(eins,sechs,stufe(215,46,.40,.12,weich=.55,rauh=.12));B5=misch(eins,sechs,stufe(330,82,.20,.30,weich=.7,rauh=.10))
F={1:eins,2:B2,3:B3,4:B4,5:B5,6:sechs,7:L(7)}
for i in range(1,8):
    im=F[i]
    w,h=690,510;Image.fromarray(np.clip(im,0,255).astype('u1')).crop((8,n-h-14,8+w,n-14)).resize((480,355),Image.LANCZOS).save(f'{Z}/stufe-{i}.jpg',quality=86)
