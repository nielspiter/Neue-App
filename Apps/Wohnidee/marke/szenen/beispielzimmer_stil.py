"""Letzte Nacharbeit nach beispielzimmer_fein.py, einmal anwenden: Kissen ab Schritt 2 in Leinen und Tinte, ein einzelnes schmales Lampenkabel,
Steckdose im fertigen Zimmer ohne loses Kabel, klarerer Blick aus dem Küchenfenster. Das fertige Zimmer
wird danach das Bild zum Stil Japandi. Aufruf: python3 beispielzimmer_stil.py <Quelle Assets.xcassets> <Ziel>. Braucht opencv, numpy, pillow."""
import cv2,os,sys,numpy as np
from PIL import Image,ImageCms
Q,Z=sys.argv[1:3]; W,H=1536,1152
N=['DemoBefore','DemoStep1','DemoProgress','DemoStep3','DemoStep4','DemoRoom']
load=lambda n:np.asarray(Image.open(os.path.join(Q,n+'.imageset',n+'.jpg')).convert('RGB')).astype(np.float32)
g=lambda a,s:cv2.GaussianBlur(a,(0,0),s)
lab=lambda a:cv2.cvtColor(np.clip(a,0,255)/255,cv2.COLOR_RGB2LAB)
rgb=lambda a:cv2.cvtColor(a,cv2.COLOR_LAB2RGB)*255
yy,xx=np.mgrid[:H,:W].astype(np.float32)
pic={n:load(n) for n in N}
def shape(ref,pts):
    "Umriss eines Kissens: grobe Ecken, die genaue Kante sucht GrabCut"
    p=np.zeros((H,W),np.uint8); cv2.fillPoly(p,[np.int32(pts)],1); k=np.ones((3,3),np.uint8)
    m=np.full((H,W),cv2.GC_BGD,np.uint8); m[cv2.dilate(p,k,iterations=7)>0]=cv2.GC_PR_BGD; m[p>0]=cv2.GC_PR_FGD; m[cv2.erode(p,k,iterations=9)>0]=cv2.GC_FGD
    cv2.grabCut(cv2.cvtColor(np.clip(ref,0,255).astype(np.uint8),cv2.COLOR_RGB2BGR),m,None,np.zeros((1,65)),np.zeros((1,65)),6,cv2.GC_INIT_WITH_MASK)
    f=((m==1)|(m==3)).astype(np.uint8); f=cv2.morphologyEx(cv2.morphologyEx(f,cv2.MORPH_CLOSE,np.ones((7,7))),cv2.MORPH_OPEN,np.ones((5,5)))
    n,l,st,_=cv2.connectedComponentsWithStats(f); f=(l==1+st[1:,4].argmax()).astype(np.uint8)
    c,_=cv2.findContours(f,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(f,c,-1,1,-1); return f
def pillow(im,ref,full,to,scale,cast):
    "Stoff und Falten bleiben, nur Farbe und Helligkeit wechseln; der Farbschein des alten Kissens auf dem Sofa verschwindet"
    A=lab(im); m=g(cv2.dilate(full,np.ones((3,3))).astype(np.float32),.8); mean=np.median(lab(ref)[...,0][full>0]); out=A.copy()
    out[...,0]=np.clip(to[0]+(A[...,0]-mean)*scale,4,96); out[...,1]=to[1]; out[...,2]=to[2]
    near=g(cv2.dilate(full,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(61,61))).astype(np.float32),9)
    glow=near*np.clip((A[...,2]*cast-(5 if cast>0 else 1))/4,0,1)*(A[...,1]>-3.5)
    A[...,1]=A[...,1]*(1-glow)+1*glow; A[...,2]=A[...,2]*(1-glow)+4*glow
    return rgb(A*(1-m[...,None])+out*m[...,None])
ref=pic['DemoProgress'].copy()
links=shape(ref,[(555,619),(661,602),(699,702),(592,712),(577,665)]); rechts=shape(ref,[(943,612),(1063,628),(1031,723),(908,712)])
for n in N[2:]:
    pic[n]=pillow(pic[n],ref,links,(68,1.5,9),.95,-1); pic[n]=pillow(pic[n],ref,rechts,(34,-1.5,-1),.8,1)
for n,e in zip(N,[227,227,227,227,190,190]):
    im=pic[n]; out=im.copy()
    for y in range(94,e):
        l,r=im[y,992:998].mean(0),im[y,1020:1026].mean(0); t=((np.arange(998,1020)-998)/21)[:,None]
        out[y,998:1020]=l*(1-t)+r*t
    grain=np.roll(im-g(im,2),34,1); s=np.zeros((H,W),np.float32); s[94:e,1000:1018]=1; s=g(s,1)[...,None]
    out=out+grain*s; k=np.clip(1.9-np.abs(xx-1009.6),0,1)*(yy>=93)*(yy<e); pic[n]=out*(1-k[...,None])+np.float32([78,76,74])*k[...,None]
# Loses Kabel weg: Zeile für Zeile aus der Wand links und rechts davon
im=pic['DemoRoom']; out=im.copy(); grain=np.roll(im-g(im,2),-40,1)
for y in range(737,830):
    c=1136.5+(y-737)*.14  if y<800 else 1145.3+(y-800)*.4
    a,b=(int(c-7),int(c+8)) if y>744 else (1129,1146)
    l,r=im[y,a-4:a].mean(0),im[y,b:b+4].mean(0); t=((np.arange(a,b)-a)/(b-a-1))[:,None]; out[y,a:b]=l*(1-t)+r*t+grain[y,a:b]*.8
pic['DemoRoom']=out
k=load('DemoKitchen'); w=np.zeros((H,W),np.float32); cv2.fillPoly(w,[np.int32([(286,92),(633,118),(633,300),(287,300)])],1.); w=g(w,1.5)[...,None]
clear=255*(k/255)**1.45; clear=clear+.8*(clear-g(clear,2)); pic['DemoKitchen']=k*(1-w)+clear*w
prof=ImageCms.ImageCmsProfile(ImageCms.createProfile('sRGB')).tobytes()
def save(im,n,q=88):
    p=os.path.join(Z,n+'.imageset'); os.makedirs(p,exist_ok=True); im.save(os.path.join(p,n+'.jpg'),quality=q,icc_profile=prof,subsampling=2,optimize=True)
bild=lambda n:Image.fromarray(np.clip(pic[n]+.5,0,255).astype(np.uint8))
for n in pic: save(bild(n),n,94 if n=='DemoBefore' else 88)
save(bild('DemoRoom').resize((1440,1080),Image.LANCZOS),'Stil-japandi',84); save(bild('DemoRoom').resize((372,279),Image.LANCZOS),'Stil-japandi-klein',84)
