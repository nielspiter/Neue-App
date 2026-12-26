"""Die 16 Stil-Räume aus den mit KI erzeugten Rohbildern (OpenAI, Dezember 2026): Dübellöcher und einen doppelten Tassenhenkel entfernen,
groß und als Kachel sichern. Aufruf: python3 stilbilder.py <Ordner mit stil-*.png> <Assets.xcassets>. Braucht opencv, numpy, pillow."""
import cv2,glob,json,os,sys,numpy as np
from PIL import Image,ImageCms
prof=ImageCms.ImageCmsProfile(ImageCms.createProfile('sRGB')).tobytes()
for p in sorted(glob.glob(os.path.join(sys.argv[1],'stil-*.png'))):
    n=os.path.basename(p)[5:-4]; a=cv2.imread(p)
    if n!='industrial':
        # Dübelloch an der Rückwand: kleiner dunkler Punkt (die Ziegelwand hat keins)
        g=cv2.cvtColor(a[340:450,440:580],cv2.COLOR_BGR2GRAY); z=np.zeros(a.shape[:2],np.uint8)
        k,_,st,_=cv2.connectedComponentsWithStats(((cv2.medianBlur(g,15).astype(int)-g)>22).astype(np.uint8))
        for x,y,w,h,f in st[1:]:
            if w<9 and h<9: cv2.circle(z,(440+int(x)+int(w)//2,340+int(y)+int(h)//2),8,255,-1)
        if z.any(): a=cv2.inpaint(a,z,5,cv2.INPAINT_TELEA)
    if n=='natural':
        # zweiter Henkel links: Tisch und Sofa von daneben
        w=np.zeros(a.shape[:2]); w[801:838,801:821]=1; w=cv2.GaussianBlur(w,(3,3),0); w[:,821:]=0; w=w[...,None]
        a=(a*(1-w)+np.roll(a,19,axis=1)*w).round().astype(np.uint8)
    im=Image.fromarray(cv2.cvtColor(a,cv2.COLOR_BGR2RGB))
    for s,size in (('',(1440,1080)),('-klein',(372,279))):
        d=os.path.join(sys.argv[2],f'Stil-{n}{s}.imageset'); os.makedirs(d,exist_ok=True); f=f'Stil-{n}{s}.jpg'
        im.resize(size,Image.LANCZOS).save(os.path.join(d,f),quality=84,optimize=True,icc_profile=prof)
        with open(os.path.join(d,'Contents.json'),'w') as o: json.dump({'images':[{'filename':f,'idiom':'universal'}],'info':{'author':'xcode','version':1}},o,indent=2); o.write('\n')
