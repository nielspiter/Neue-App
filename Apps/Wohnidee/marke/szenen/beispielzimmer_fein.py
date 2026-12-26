"""Nacharbeit an den fertigen Beispielbildern von beispielzimmer.py, einmal anwenden: Sonnenfleck auf dem Teppich läuft weich aus, der Fleck auf den
Dielen entfällt, das Lampenkabel ist dunkel genug, die Palmwedel links sind einfarbig. Danach ist das fertige Zimmer auch das Bild des Stils
Japandi. Aufruf: python3 beispielzimmer_fein.py <Quellordner Assets.xcassets> <Zielordner> <Rohbild zimmer-schritt-5.png>. Braucht opencv, numpy, pillow."""
import cv2,os,sys,numpy as np
from PIL import Image,ImageCms
Q,Z,R=sys.argv[1:4]
N=['DemoBefore','DemoStep1','DemoProgress','DemoStep3','DemoStep4','DemoRoom']
load=lambda n:np.asarray(Image.open(os.path.join(Q,n+'.imageset',n+'.jpg')).convert('RGB')).astype(np.float32)
W,H=1536,1152
roh=np.asarray(Image.open(R).convert('RGB').resize((W,H))).astype(np.float32)
yy,xx=np.mgrid[:H,:W].astype(np.float32)
g=lambda a,s:cv2.GaussianBlur(a,(0,0),s)
smooth=lambda t:(lambda u:u*u*(3-2*u))(np.clip(t,0,1))
luma=lambda im:im@np.float32([.299,.587,.114])
def rug(im):
    "Rechts endete der Sonnenfleck an einer senkrechten Kante"
    zone=smooth((yy-860)/60)*smooth((xx-520-.25*(1150-yy))/190)*(1-smooth((xx-800)/60))
    l=luma(im); shade=np.median(l[960:1100,760:860])
    keep=(l>shade*.62).astype(np.float32); low=g(l*keep,9)/np.maximum(g(keep,9),.05)
    f=np.clip(shade/np.maximum(low,1),.45,1)
    return im*(1-zone*(1-f))[...,None]
def cord(im,end):
    "Gerades dunkles Kabel genau auf dem alten hellen, vom Baldachin bis zur Lampe"
    l=luma(im); rows=np.arange(100,end-4); mid=np.array([1004+np.argmax(l[y,1004:1016]-l[y,1000:1019].mean()) for y in rows])
    good=np.abs(mid-np.median(mid))<=2; k=np.polyfit(rows[good],mid[good],1)
    a=np.clip(2.3-np.abs(xx-(k[0]*yy+k[1])),0,1)*np.clip(yy-91,0,1)*np.clip(end-yy,0,1)
    round_=(1-.25*np.clip(1-np.abs(xx-(k[0]*yy+k[1])+.6)/1.2,0,1)*-1)[...,None]
    return im*(1-a[...,None])+np.float32([104,101,98])*round_*a[...,None]
def palm(im,src):
    "Die beiden überstrahlten Wedel neu aus dem Rohbild: gleiche Form, Farbe der übrigen Blätter"
    zone=g(((xx>1086)&(xx<1160)&(yy>474)&(yy<548)).astype(np.float32),2.5)[...,None]
    wall=np.dstack([g(im[...,c]*(xx<1090),25)/np.maximum(g((xx<1090).astype(np.float32),25),1e-3) for c in range(3)])
    sw=np.median(src[470:560,1060:1088],0); sw=np.median(sw,0) if sw.ndim>1 else sw
    d=np.abs(src-sw).max(2); a=np.clip((d-9)/34,0,1)[...,None]
    l=luma(src); leaf=np.float32([58,72,34])*(1+.3*np.clip((l-g(l,4))/40,-1,1))[...,None]
    return im*(1-zone)+(wall*(1-a)+leaf*a)*zone
# Neben Steckdose und Leiste, am orangen und am blauen Kissen, hinter dem Kästchen
FLECKEN=[(1122,782,46,34),(1050,618,52,30),(552,632,26,26),(1290,570,100,45)]
def wall(im,done):
    "Vier ausgeblichene Stellen der alten Wand im selben Ton wie daneben, damit „Farbe testen“ sie dort ganz erkennt; Licht und Schatten bleiben"
    lab=lambda a:cv2.cvtColor(np.clip(a,0,255)/255,cv2.COLOR_RGB2LAB)
    A,B=lab(im),lab(done); m=np.clip((A[...,1]-B[...,1]-4)/5,0,1)*np.clip((A[...,2]-11)/8,0,1)
    core=cv2.erode((m*(xx>296)*(xx<1350)*(yy>170)*(yy<815)>.9).astype(np.float32),np.ones((13,13)))
    near=sum((((xx-x)/a)**2+((yy-y)/b)**2<1).astype(np.float32) for x,y,a,b in FLECKEN); m=m*g(np.minimum(near,1),4)
    l=np.maximum(A[...,0],8); out=A.copy()
    for c in(1,2):
        n=A[...,c]/l; t=g(n*core,26)/np.maximum(g(core,26),1e-3); ok=g(core,26)>.004
        out[...,c]=np.where(ok,A[...,c]*(1-m)+t*l*m,A[...,c])
    # Die Wandecke links unten verblasst im Foto: Nachbarwand dort etwas weniger gelb
    side=smooth((xx-120)/90)*(xx<297.5)*smooth((yy-560)/90)*(1-smooth((yy-775)/25)); out[...,1:]*=(1-.3*side)[...,None]
    return np.clip(cv2.cvtColor(out,cv2.COLOR_LAB2RGB)*255,0,255)
pic={n:load(n) for n in N}
pic['DemoBefore']=wall(pic['DemoBefore'],pic['DemoStep1'])
spot=g((((xx-218)/46)**2+((yy-882)/26)**2<1).astype(np.float32),6)[...,None]
floor=pic['DemoStep1']
for n in N[2:]:
    ring=(spot[...,0]>.02)&(spot[...,0]<.3); k=np.median(pic[n][ring],0)/np.median(floor[ring],0)
    pic[n]=pic[n]*(1-spot)+floor*k*spot
ends=[226,226,226,226,189,189]
for n,e in zip(N,ends): pic[n]=cord(rug(pic[n]),e)
pic['DemoRoom']=palm(pic['DemoRoom'],roh)
prof=ImageCms.ImageCmsProfile(ImageCms.createProfile('sRGB')).tobytes()
def save(im,n,q=88):
    d=os.path.join(Z,n+'.imageset'); os.makedirs(d,exist_ok=True); im.save(os.path.join(d,n+'.jpg'),quality=q,icc_profile=prof,subsampling=2)
for n in N: save(Image.fromarray(np.clip(pic[n]+.5,0,255).astype(np.uint8)),n,94 if n=='DemoBefore' else 88)
room=Image.fromarray(np.clip(pic['DemoRoom']+.5,0,255).astype(np.uint8))
save(room.resize((1440,1080),Image.LANCZOS),'Stil-japandi',86); save(room.resize((372,279),Image.LANCZOS),'Stil-japandi-klein',86)
