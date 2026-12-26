# Schneidet die KI-Aufnahme der Muenze rund aus und legt sie auch auf das Einstiegsbild. Aufruf: python3 muenze_foto.py <Aufnahme.png> <bisheriges welcome.jpg> <Ziel>
import sys,numpy as np
from PIL import Image
from scipy import ndimage as nd
a=np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype('f4')
m=a.min(-1)<215;m=nd.binary_fill_holes(nd.binary_closing(np.pad(m,20),iterations=8));lab,_=nd.label(m);m=(lab==np.argmax(np.bincount(lab.ravel())[1:])+1);m=nd.binary_opening(m,iterations=6)
ys,xs=np.where(m);box=(xs.min()-20,ys.min()-20,xs.max()+1-20,ys.max()+1-20);print(box,a.shape)
# innere 0,3 % weglassen: dort mischt sich das Weiss des Hintergrunds
cx,cy=(box[0]+box[2])/2,(box[1]+box[3])/2;rx,ry=(box[2]-box[0])/2*.988,(box[3]-box[1])/2*.988
im=Image.fromarray(a.astype('u1')).transform((1520,1520),Image.AFFINE,(2*rx/1520,0,cx-rx,0,2*ry/1520,cy-ry),Image.BICUBIC)
y,x=np.mgrid[0:1520,0:1520];al=np.clip(759-np.hypot(x-759.5,y-759.5),0,1)*255
o=Image.fromarray(np.dstack([np.asarray(im),al]).astype('u1'),'RGBA').resize((760,760),Image.LANCZOS);o.save(sys.argv[3]+'/demo-coin.png',optimize=True)
w=Image.open(sys.argv[2]).convert('RGB').convert('RGBA');c=o.resize((343,343),Image.LANCZOS);w.alpha_composite(c,(954-171,1379-171));w.convert('RGB').save(sys.argv[3]+'/welcome.jpg',quality=91)
