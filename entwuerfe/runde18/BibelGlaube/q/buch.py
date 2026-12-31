import zlib,sys
import numpy as np
from PIL import Image,ImageFilter
R='/home/user/wt/bibel/Apps/BibelGlaube/Resources/Buch/'
raw=open(R+'mappe-30-karte.dat','rb').read()
n=np.frombuffer(zlib.decompress(raw,-15),np.uint8).reshape(768,1179)
L=lambda f:np.asarray(Image.open(R+f).convert('RGBA').resize((1179,768))).astype(float)
w,g,b,t=[L(f'mappe-30-{x}.webp') for x in('weiss','gold','blau')]+[L('mappe-text-de.webp')]
def mk(gold,blue,out):
    def m(c):
        a=np.isin(n,c)*255
        return np.asarray(Image.fromarray(a.astype('uint8')).filter(ImageFilter.GaussianBlur(.8))).astype(float)[...,None]/255
    G,B=m(gold),m(blue); o=w*(1-G-B).clip(0)+g*G+b*B
    a=t[...,3:]/255*(n==0)[...,None]; o[...,:3]=o[...,:3]*(1-a)+t[...,:3]*a
    Image.fromarray(o.clip(0,255).astype('uint8')).save(out)
mk([1,2,3,4],[5],'buch-5.png'); mk([],[1],'buch-1.png')
for i in (1,2,3,4,5,6,15,18,30):
    y,x=np.where(n==i); k=y.argmin(); print(i,'spitze',x[k]/3,y[k]/3,'x',x.min()/3,x.max()/3)
