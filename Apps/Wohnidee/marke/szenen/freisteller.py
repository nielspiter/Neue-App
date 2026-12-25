"""Stellt die vier Beispielstücke aus DemoRoom.jpg frei (weißer Rand, transparent) und schreibt sie in die Bildmappe der App.
Braucht numpy, opencv und Pillow; gibt die Lage je Stück in Prozent des Fotos aus (Maße in `Musterstueck.swift`)."""
import pathlib, cv2, numpy as np
from PIL import Image
A=str(pathlib.Path(__file__).resolve().parents[2]/'Resources/Assets.xcassets')+'/'
L=lambda n:np.asarray(Image.open(A+f'{n}.imageset/{n}.jpg').convert('RGB'))
a=L('DemoRoom')
H,W=a.shape[:2]
hsv=cv2.cvtColor(a,cv2.COLOR_RGB2HSV)
def poly(pts):
    m=np.zeros((H,W),np.uint8);cv2.fillPoly(m,[np.array(pts,np.int32)],1);return m>0
def ell(cx,cy,rx,ry,ang=0):
    m=np.zeros((H,W),np.uint8);cv2.ellipse(m,((cx,cy),(rx*2,ry*2),ang),1,-1);return m>0
# Tisch: Platte als Ellipse, Beine nach Farbe
top=ell(574.5,661.5,121,42.5)|poly([(613,625),(613,650),(635,650),(635,625)])
legs=(hsv[...,0]<=22)&(hsv[...,1]>75)&(hsv[...,2]>110)
box=np.zeros((H,W),bool);box[690:800,470:672]=1
legs&=box
table=top|poly([(485,688),(496,692),(480,769),(473,770)])|poly([(538,698),(544,698),(543,714),(538,714)])|poly([(607,697),(617,697),(623,796),(616,797)])|poly([(654,688),(661,686),(669,732),(662,733)])
lamp=ell(797.5,252,74.5,64.5,-6)|poly([(794,150),(797,150),(797,192),(794,192)])
g=np.zeros((H,W),bool);g[262:612,890:1068]=1
leaf=g&(hsv[...,0]>=32)&(hsv[...,0]<=85)&(hsv[...,1]>95)&(hsv[...,2]<150)
stem=g&poly([(950,340),(1000,340),(1000,592),(950,592)])&(hsv[...,0]<=24)&(hsv[...,2]<140)&(hsv[...,1]>70)
pot=poly([(935,596),(938,591),(950,589),(970,589),(990,591),(1005,595),(1014,602),(1015,606),(1010,664),(1004,670),(990,673),(970,671),(955,667),(945,662),(940,657),(936,625)])|poly([(957,545),(962,545),(961,592),(958,592)])|poly([(975,545),(981,545),(978,592),(973,592)])|poly([(981,560),(984,560),(987,592),(983,592)])
plant=leaf|stem|pot
curt=poly([(132,157),(146,161),(158,165),(168,168),(178,172),(189,176),(197,178),(200,210),(206,240),(211,480),(212,619),(204,620),(203,623),(192,624),(190,627),(185,631),(170,633),(168,637),(158,639),(157,643),(150,644),(149,647),(139,648),(138,480),(135,330)])
M=dict(Tisch=table,Leuchte=lamp,Pflanze=plant,Vorhang=curt)
OUT={}
for n,m in M.items():
    m=m.astype(np.uint8)
    m=cv2.morphologyEx(m,cv2.MORPH_OPEN if n=='Pflanze' else cv2.MORPH_CLOSE,np.ones((2,2) if n=='Pflanze' else (3,3),np.uint8))
    k,l,s,_=cv2.connectedComponentsWithStats(m)
    keep=np.isin(l,[i for i in range(1,k) if s[i,4]>=(60 if n=='Pflanze' else 300)]).astype(np.uint8)
    ys,xs=np.nonzero(keep);pad=8
    x0,x1,y0,y1=xs.min()-pad,xs.max()+pad+1,ys.min()-pad,ys.max()+pad+1
    S=3
    c=cv2.resize(a[y0:y1,x0:x1],None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC)
    al=cv2.GaussianBlur(cv2.resize(keep[y0:y1,x0:x1].astype(np.float32),None,fx=S,fy=S,interpolation=cv2.INTER_LINEAR),(0,0),S*.8)
    al=np.clip((al-.5)*2.2+.35,0,1)
    d=cv2.distanceTransform((al<.5).astype(np.uint8),cv2.DIST_L2,5)
    ring=np.clip(4.0*S-d+.5,0,1) # weisser Rand
    aa=np.maximum(ring,al)
    rgb=c*al[...,None]+255*(1-al[...,None])
    rgba=np.dstack([np.clip(rgb,0,255),aa*255]).astype(np.uint8)
    OUT[n]=(x0/W,y0/H,(x1-x0)/W,(y1-y0)/H)
    Image.fromarray(rgba).resize(((x1-x0)*2,(y1-y0)*2),Image.LANCZOS).save(f'{A}Muster-{n}.imageset/Muster-{n}.png',optimize=True)
print({k:tuple(round(float(z)*100,1) for z in v) for k,v in OUT.items()})
