# Untere linke Ecke von sample-1: heller Karton mit glattem statt ausgefranstem Rand. Danach dieselbe Aenderung in corner-2.
import sys,numpy as np
from PIL import Image
from scipy import ndimage as nd
hi,fotos,ziel,rezept=sys.argv[1:5]
im=Image.open(hi).convert('RGB');W,H=im.size;u=W/945
a=np.asarray(im).astype('f4');n=int(210*u);t=a[H-n:,:n].copy()
y,x=np.mgrid[0:n,0:n]/u;y=y+1320-n/u
hell=t.min(-1)>95
rand=(x<34)|(y>1320-34);rand&=(x<200)&(y>1320-200)
lab,_=nd.label(hell&rand);am=set(np.unique(lab[-3:,:]))|set(np.unique(lab[:,:3]));am.discard(0)
fleck=nd.binary_dilation((np.isin(lab,list(am))|(t.min(-1)>74))&rand,iterations=int(3*u))
# glatte Form: kreisrunder Bogen an der Ecke, nach aussen sanft auslaufend
r=np.hypot(np.maximum(x,0),np.maximum(1320-y,0))
glatt=nd.gaussian_filter(nd.binary_opening(np.isin(lab,list(am)),iterations=int(4*u)).astype('f4'),7*u,mode='nearest')
form=np.clip((glatt-.5)*9+.5,0,1);form=nd.gaussian_filter(form,.7*u)
kern=nd.binary_erosion(np.isin(lab,list(am)),iterations=int(3*u))
def fuell(maske):
    ix=nd.distance_transform_edt(~maske,return_distances=False,return_indices=True)
    g=np.stack([nd.gaussian_filter(t[...,k],2.2*u) for k in range(3)],-1)
    return g[tuple(ix)]
weiss=fuell(kern);tinte=fuell(~nd.binary_dilation(fleck,iterations=int(3*u)))
weiss=np.stack([nd.gaussian_filter(weiss[...,k],2*u) for k in range(3)],-1);tinte=np.stack([nd.gaussian_filter(tinte[...,k],2*u) for k in range(3)],-1)
korn=np.random.RandomState(3).normal(0,2.2,(n,n,1))
neu=weiss*form[...,None]+tinte*(1-form[...,None])+korn
w=nd.gaussian_filter((fleck|(form>.02)).astype('f4'),1.2*u);w=np.where(fleck|(form>.02),1,w)*np.clip((205-x)/90,0,1);w=w[...,None]
t2=t*(1-w)+neu*w
b=a.copy();b[H-n:,:n]=t2;neuim=Image.fromarray(np.clip(b,0,255).astype('u1'))
al=np.asarray(im.resize((945,1320),Image.LANCZOS)).astype('f4');ne=np.asarray(neuim.resize((945,1320),Image.LANCZOS)).astype('f4')
s=np.asarray(Image.open(f'{fotos}/sample-1.jpg').convert('RGB')).astype('f4');print('sample passt',np.abs(s-al).mean())
Image.fromarray(np.clip(s+ne-al,0,255).astype('u1')).save(f'{ziel}/sample-1.jpg',quality=93)
q=open(rezept).read().split('V,P=hoch')[0].replace('sys.argv[1:3]','("","")')
ns={};exec(q,ns)
w0,h0=1059,900;k=w0/275.6;ox,oy=-37.8,1320+32.8-234.2;f=lambda x,y:((x-ox)*k,(y-oy)*k);e=[f(0,0),f(945,0),f(945,1320),f(0,1320)]
def bild(c):
    ns['rs'].seed(9);return ns['legen'](np.full((h0,w0,3),58.,'f4'),c,e,.12,k=k)
d=bild(neuim)-bild(im);c=np.asarray(Image.open(f'{fotos}/corner-2.jpg').convert('RGB')).astype('f4')
Image.fromarray(np.clip(c+d,0,255).astype('u1')).save(f'{ziel}/corner-2.jpg',quality=93)
