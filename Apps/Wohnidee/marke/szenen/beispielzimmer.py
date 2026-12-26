"""Beispielzimmer aus den mit KI erzeugten Rohbildern (OpenAI, Dezember 2026) zusammensetzen: Jeder Schritt übernimmt alles Unveränderte
aus dem vorigen Bild. Aufruf: python3 beispielzimmer.py <Ordner mit zimmer-*.png> <Zielordner>. Braucht opencv, numpy, pillow."""
import cv2,os,sys,numpy as np
from PIL import Image,ImageCms
E=os.path.join(sys.argv[1],'zimmer-'); Z=sys.argv[2]
L=lambda n:cv2.imread(E+n+'.png').astype(np.float32)
W,H=1536,1152
def poly(pts,f):
    m=np.zeros((H,W),np.float32); cv2.fillPoly(m,[np.int32(pts)],1.); return cv2.GaussianBlur(m,(0,0),f)
def flowalign(src,dst):
    "src an dst anlegen, kleiner geglätteter Versatz"
    f=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM)
    g=[cv2.cvtColor(np.clip(x,0,255).astype(np.uint8),cv2.COLOR_BGR2GRAY) for x in(dst,src)]
    fl=np.clip(f.calc(g[0],g[1],None),-4,4); fl=np.dstack([cv2.GaussianBlur(cv2.medianBlur(fl[...,i],5),(0,0),25) for i in(0,1)])
    y,x=np.mgrid[:H,:W].astype(np.float32); return cv2.remap(src,x+fl[...,0],y+fl[...,1],cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
def match(src,dst,core,s=30,t=28):
    "Licht und Farbe von src an dst angleichen; gemessen außerhalb von core, wo beide dasselbe zeigen"
    d=np.abs(cv2.GaussianBlur(src-dst,(0,0),3)).max(2); w=((core<.02)&(d<t)).astype(np.float32)
    w=cv2.erode(w,np.ones((5,5))); g=lambda a:cv2.GaussianBlur(a,(0,0),s)
    r=[]
    for c in range(3):
        n=g(dst[...,c]*w)+.004*g(dst[...,c]*w+0).mean(); q=g(src[...,c]*w)+.004*g(src[...,c]*w).mean()
        r.append(n/np.maximum(q,1e-3))
    return src*np.clip(np.dstack(r),.75,1.33)
def put(base,src,m): return base*(1-m[...,None])+src*m[...,None]
lab=lambda x:cv2.cvtColor(np.clip(x,0,255).astype(np.uint8),cv2.COLOR_BGR2LAB).astype(np.float32)
def inp(im,boxes,r=5):
    m=np.zeros((H,W),np.uint8)
    for x,y,w,h in boxes: m[y:y+h,x:x+w]=255
    return cv2.inpaint(np.clip(im,0,255).astype(np.uint8),m,r,cv2.INPAINT_TELEA).astype(np.float32)
z=inp(L('0'),[(493,390,14,15)])
# Decke auf dem Sofa und die Ecke der weißen Wand weniger gelbstichig, damit sie sich von der Wandfarbe abheben
gz=cv2.cvtColor(np.clip(z,0,255).astype(np.uint8),cv2.COLOR_BGR2GRAY).astype(np.float32)[...,None]
for pp,q in (([(480,680),(500,655),(560,640),(588,665),(590,705),(565,780),(540,775),(545,700),(505,690),(498,800),(478,800)],.45),([(200,165),(298,222),(300,330),(230,330),(170,200)],.4)):
    mm=poly(pp,3 if q==.45 else 32); mm=(mm*cv2.GaussianBlur((cv2.GaussianBlur(lab(z)[...,2],(0,0),1.5)-128<26).astype(np.float32),(0,0),1))[...,None]; z=z*(1-mm*q)+gz*mm*q*np.float32([.98,1,1.02])
# 1 Wand
a=flowalign(L('nur-wand'),z)
d=lab(a)[...,1]-lab(z)[...,1]            # rot-grün: Wand wird grüner
dd=-cv2.GaussianBlur(d,(0,0),.8)
wall=poly([(299,216),(1347,176),(1347,800),(299,775)],.6)
hard=((dd>3.5)&(wall>.5)).astype(np.uint8)
hard=cv2.morphologyEx(hard,cv2.MORPH_CLOSE,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(7,7)))
hard=cv2.morphologyEx(hard,cv2.MORPH_OPEN,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(5,5)))
n,l,st,_=cv2.connectedComponentsWithStats(1-hard); 
for i in range(1,n):
    if st[i,4]<400: hard[l==i]=1
n,l,st,_=cv2.connectedComponentsWithStats(hard)
for i in range(1,n):
    if st[i,4]<400: hard[l==i]=0
m=cv2.GaussianBlur(cv2.dilate(hard,np.ones((3,3))).astype(np.float32),(0,0),.9)
a=np.clip(a*np.float32([1.12,1.07,1.025]),0,255)  # Farbton der Farbprobe (#9DAA8F)
s1=put(z,a,m)
for bx in [(586,588,226,16),(806,590,226,14)]:
    x,y,w,h=bx; s1=put(s1,flowalign(L('nur-wand'),z)*np.float32([1.06,1.035,1.01]),poly([(x,y),(x+w,y),(x+w,y+h),(x,y+h)],1.5))
# Fehlstellen, die nach dem Streichen weg wären: Abdruck eines Bildes, Punkt, Risse
clean=s1.copy(); low=cv2.GaussianBlur(cv2.medianBlur(np.clip(s1,0,255).astype(np.uint8),5).astype(np.float32),(0,0),28)
rng=np.random.default_rng(1); 
grain=s1-cv2.GaussianBlur(s1,(0,0),2)
for box in [(1010,355,90,110),(485,385,30,28),(895,490,60,28),(835,530,22,40),(930,430,25,20),(1220,488,60,24)]:
    x,y,w,h=box; mm=poly([(x,y),(x+w,y),(x+w,y+h),(x,y+h)],5)
    ring=cv2.dilate((mm>.02).astype(np.uint8),np.ones((41,41)))*(mm<=.02)*(m>.95); f=np.zeros_like(s1)
    ys,xs=np.nonzero(ring); A=np.c_[xs,ys,np.ones(len(xs))]
    yy,xx=np.mgrid[:H,:W]
    for c in range(3):
        k=np.linalg.lstsq(A,s1[ys,xs,c],rcond=None)[0]; f[...,c]=k[0]*xx+k[1]*yy+k[2]
    tex=np.roll(grain,(0,140 if x>1200 else (60 if x<600 else -140)),(0,1))
    clean=put(clean,f+tex,mm)
s1=clean
def step(base,name,pts,f,s=30,t=28):
    core=poly(pts,f); src=flowalign(L(name),base); src=match(src,base,core,s,t); return put(base,src,core)
s2=step(s1,'nur-vorhang',[(-60,40),(120,80),(262,178),(282,860),(200,905),(120,960),(-60,1010)],7)
s3=step(s2,'nur-tisch',[(515,800),(575,752),(850,748),(905,820),(905,1010),(850,1075),(560,1075),(500,1010)],10)
src=flowalign(L('schritt-4'),s3)
mp=np.zeros((H,W),np.float32); cv2.ellipse(mp,(int(1009.3*8),int(301.0*8)),(int(112.6*8),int(112.4*8)),0,0,360,1.,-1,cv2.LINE_AA,3); mp=cv2.GaussianBlur(mp,(0,0),.9)
gain=[1.03,1.03,1.03]
s4=put(s3,src*np.float32(gain),mp)
s5=step(s4,'schritt-5',[(1085,470),(1150,400),(1165,350),(1260,310),(1420,310),(1490,420),(1480,640),(1465,900),(1140,900),(1135,700),(1075,560)],7,40,60)
b0=L('balkon'); bn=flowalign(L('balkon-nachher'),b0); mb=poly([(-90,470),(250,470),(300,405),(1650,340),(1650,1300),(-90,1300)],8); bn=put(b0,match(bn,b0,mb,60),mb)
out={'DemoBefore':z,'DemoStep1':s1,'DemoProgress':s2,'DemoStep3':s3,'DemoStep4':s4,'DemoRoom':s5,'DemoBedroom':L('schlaf'),'DemoKitchen':L('kueche'),'DemoBalcony':b0,'DemoBalconyDone':bn}
prof=ImageCms.ImageCmsProfile(ImageCms.createProfile('sRGB')).tobytes(); os.makedirs(Z,exist_ok=True)
for n,i in out.items():
    Image.fromarray(cv2.cvtColor(np.clip(i+.5,0,255).astype(np.uint8),cv2.COLOR_BGR2RGB)).save(os.path.join(Z,n+'.jpg'),quality=86,icc_profile=prof,subsampling=2)
