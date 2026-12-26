# Glatte Kante: der ausgefranste helle Rand wird durch die Kartenfarbe direkt daneben ersetzt (Karte im Dunkeln wirkte schlecht freigestellt).
import sys,numpy as np
from PIL import Image
from scipy import ndimage as nd
W,H=945,1320
def abstand():
    y,x=np.mgrid[0:H,0:W].astype('f4');r=47;qx=np.maximum(np.abs(x-W/2+.5)-(W/2-r),0);qy=np.maximum(np.abs(y-H/2+.5)-(H/2-r),0)
    d=np.where((qx>0)|(qy>0),r-np.hypot(qx,qy),1e6);return np.minimum(d,np.minimum(np.minimum(x,W-1-x),np.minimum(y,H-1-y))),x,y
def glatt(quelle,ziel,tiefe=11,ecke=None):
    a=np.asarray(Image.open(quelle).convert('RGB')).astype('f4');assert a.shape[:2]==(H,W);d,x,y=abstand()
    # tiefer greifen, wo der helle Karton weiter hineinreicht: helle Flecken mit Anschluss an den Rand
    sauber=np.stack([nd.gaussian_filter(a[...,k],2.2) for k in range(3)],-1);hell=(a.min(-1)>120)&(d<24);
    if tiefe>11: pass
    lab,n=nd.label(hell);am=np.unique(lab[(d<3)&(lab>0)]);maske=(d<tiefe)|nd.binary_dilation(np.isin(lab,am)&(d<24)&(tiefe<=14),iterations=2)
    ix=nd.distance_transform_edt(maske,return_distances=False,return_indices=True);fl=sauber[tuple(ix)]
    korn=(a-sauber);korn=np.roll(korn,(37,37),(0,1));korn[np.abs(korn).max(-1)>14]=0
    neu=fl+korn;neu*=(1-.18*np.exp(-np.maximum(d,0)/2.2))[...,None];w=nd.gaussian_filter(maske.astype('f4'),.8);w[maske]=1
    if ecke:  # dort bleiben die Spuren stehen
        ex,ey,r=ecke;b=np.clip((np.hypot(x-ex,y-ey)-r*.55)/(r*.45),0,1);w=w*b
    out=a*(1-w[...,None])+neu*w[...,None];Image.fromarray(np.clip(out,0,255).astype('u1')).save(ziel,quality=91)
Q,Z=sys.argv[1:3]
for n in ('2','3','7','back'): glatt(f'{Q}/sample-{n}.jpg',f'{Z}/sample-{n}.jpg')
glatt(f'{Q}/sample-3.jpg',f'{Z}/sample-3.jpg',tiefe=17)
glatt(f'{Q}/sample-1.jpg',f'{Z}/sample-1.jpg',ecke=(0,H,330))
