# Fotokarte „Milo Tarven“: macht aus den sechs KI-Nahaufnahmen (Zustandsstufen derselben Ecke) und der gesetzten Karte alle Beispielbilder.
# Aufruf: python3 spielerkarte_stufen.py <hi-1.png> <vorlage-ecke.png> <Ordner valtago-karte-ecke-*.png> <Ziel>
import sys,numpy as np
from PIL import Image
from scipy import ndimage as nd
HI,VOR,Q,Z=sys.argv[1:5];n=1024;k=n/275.6;ox,oy=-37.8,1320+32.8-275.6
L=lambda p:np.asarray(Image.open(p).convert('RGB')).astype('f4');E=lambda s:L(f'{Q}/valtago-karte-ecke-{s}.png')
g=lambda a,s:np.stack([nd.gaussian_filter(a[...,i],s) for i in range(3)],-1)
py,px=np.mgrid[0:n,0:n].astype('f4');X=px/k+ox;Y=py/k+oy
def tiefe(X,Y,r=47):
    qx=np.maximum(np.abs(X-472.5)-(472.5-r),0);qy=np.maximum(np.abs(Y-660)-(660-r),0)
    d=np.where((qx>0)&(qy>0),r-np.hypot(qx,qy),1e6);return np.minimum(d,np.minimum(np.minimum(X,945-X),np.minimum(Y,1320-Y)))
d=tiefe(X,Y);neu,vor=E('neu'),L(VOR)
# Farben der Nahaufnahme an die gesetzte Karte angleichen (kaum benutzte Stufen einzeln, stark benutzte wie „wie neu“), damit Karte und Ecke gleich aussehen
f=lambda a:np.concatenate([a,a**2/255,np.ones(a.shape[:-1]+(1,))],-1)
def umrechnung(a):
    m=d>12;A=g(a,5)[m][::37];B=g(vor,5)[m][::37]
    return np.linalg.lstsq(np.vstack([f(A),12*np.eye(7)[:6]]),np.vstack([B,12*np.eye(6,3)]),rcond=None)[0]
W0=umrechnung(neu)
innen=nd.gaussian_filter((d>.6).astype('f4'),1.2)[...,None]
def ton(a,W=W0): return np.clip(a*(1-innen*.75)+np.clip(f(a)@W,0,255)*innen*.75,0,255)
neu,ex,gut=ton(neu),ton(E('sehr-gut'),umrechnung(E('sehr-gut'))),ton(E('gut'),umrechnung(E('gut')))
hell=lambda a:np.clip((g(a,.7).mean(-1)-g(neu,2).mean(-1)-14)/22,0,1)
rand=(d<50)&(d>-2)
fleck=(hell(ex)*rand)[...,None]
nm=neu*(1-(hell(gut)*rand*(np.hypot(X,Y-1320)<60))[...,None])+gut*(hell(gut)*rand*(np.hypot(X,Y-1320)<60))[...,None]
gd=gut*(1-fleck)+ex*fleck   # „Gut“ hat alles, was „Sehr gut“ hat, dazu Kanten und feine Kratzer
S={1:neu,2:nm,3:ex,4:gd,5:ton(E('leicht-bespielt')),6:ton(E('bespielt')),7:ton(E('stark-bespielt'))}
h0=round(234.2*k);sich=lambda a,p,s,q:Image.fromarray(np.clip(a,0,255).astype('u1')).resize(s,Image.LANCZOS).save(p,quality=q)
for i,a in S.items(): sich(a[n-h0:],f'{Z}/stufe-{i}.jpg',(900,765),84)
sich(ex[n-h0:],f'{Z}/corner-2.jpg',(1059,900),90)
# Uebrige Ecken: Tisch und Schnittkante aus derselben Aufnahme gespiegelt, Druck aus der gesetzten Karte, Papierkorn aus der Aufnahme
hi=Image.open(HI).convert('RGB');u=hi.width/945
korn=neu-g(neu,3)
rs=np.random.RandomState(2);kn=np.zeros((n,n),'f4')
glatt=korn[600:692,380:n-10].mean(-1);hh,ww=glatt.shape
for yy in range(0,n,hh):
    for xx in range(0,n,ww):
        t=glatt[::rs.choice([-1,1]),::rs.choice([-1,1])];kn[yy:yy+hh,xx:xx+ww]=t[:min(hh,n-yy),:min(ww,n-xx)]
for i in (0,1,3):
    a=neu.copy()
    if i%2: a=a[:,::-1]
    if i<2: a=a[::-1]
    OX=-37.8 if i%2==0 else 945+37.8-275.6;OY=-32.8 if i<2 else oy
    c=np.asarray(hi.transform((n*2,n*2),Image.AFFINE,(u/k/2,0,OX*u,0,u/k/2,OY*u),Image.BICUBIC).resize((n,n),Image.LANCZOS)).astype('f4')*.955+3
    D=tiefe(px/k+OX,py/k+OY);w=np.clip((D-2)/5,0,1)[...,None];o=a*(1-w)+(c+kn[...,None])*w
    sich(o[:h0] if i<2 else o[n-h0:],f'{Z}/corner-{i}.jpg',(1059,900),90)
# Ganze Karte: nur der Unterschied zwischen „sehr gut“ und „wie neu“ kommt auf die gesetzte Karte, darum gibt es keine Naht
b=np.asarray(hi.resize((945,1320),Image.LANCZOS)).astype('f4')
un=g(ex-neu,.8)*np.clip(nd.gaussian_filter(fleck[...,0],2)*2.2,0,1)[...,None];aus=d<1.4
ix=nd.distance_transform_edt(aus,return_distances=False,return_indices=True);un=un[tuple(ix)]
yy,xx=np.mgrid[0:1320,0:945].astype('f4');co=[(yy+.5-oy)*k-.5,(xx+.5-ox)*k-.5]
dazu=np.stack([nd.map_coordinates(nd.gaussian_filter(un[...,c],1.2),co,order=1,cval=0) for c in range(3)],-1)
# Klein und auf weissem Grund saehe die helle Stelle wie ein Loch aus: etwas grauer, und der Kartenumriss bleibt dunkel stehen
st=np.clip(dazu.mean(-1,keepdims=True)/60,0,1);D=np.maximum(tiefe(xx+.5,yy+.5),0)[...,None]
b=(b+dazu*.92)*(1-st*.62*np.exp(-(D/2.0)**2))
sich(b,f'{Z}/sample-1.jpg',(945,1320),91)
