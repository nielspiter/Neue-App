"""Nachbearbeitung: leichtes Korn und Randabfall, JPG. Eigene Bilder."""
import numpy as np, glob, os
from PIL import Image, ImageFilter
import sys
R,O=sys.argv[1].rstrip('/')+'/',sys.argv[2].rstrip('/')+'/'
NAMEN=dict(vorher='DemoBefore',nachher='DemoRoom',zwischenstand='DemoProgress',bett='DemoBedroom')
def load(p): return np.asarray(Image.open(p).convert('RGB')).astype(np.float32)/255
lin=lambda x: np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4); gam=lambda x: np.where(x<=.0031308,x*12.92,1.055*np.clip(x,0,None)**(1/2.4)-.055)
def tone(a):
    a=np.clip(a*np.array([1.075,1.06,1.035]),0,1.2); a=np.where(a>.9,.9+(1-np.exp(-(a-.9)*9))*.1,a); a=a-.045*np.sin(2*np.pi*np.clip(a,0,1))*(a<1); return a
def finish(a,name,q=88,w=None,seed=1,t=True):
    a=tone(a) if t else a; h,W=a.shape[:2]; y,x=np.mgrid[0:h,0:W]; r=((x/W-.5)**2+(y/h-.5)**2); a=a*(1-.18*r[...,None])
    n=np.random.default_rng(seed).normal(0,.011,(h,W,1)); a=np.clip(a+n,0,1); im=Image.fromarray((a*255+.5).astype(np.uint8))
    if w: im=im.resize((w,round(h*w/W)),Image.LANCZOS)
    im.save(O+name+'.jpg',quality=q,subsampling=0)
if __name__=='__main__':
    # python post.py <Ordner mit gerechneten PNG> <Zielordner>; die JPG kommen danach in Resources/Assets.xcassets.
    for p in sorted(glob.glob(R+'*.png')):
        n=os.path.basename(p)[:-4]
        if n in('maske','bettmaske','vorher_weiss'): continue
        if n in NAMEN: finish(load(p),NAMEN[n],w=1200)
        else: finish(load(p),'Stil-'+n,86)
