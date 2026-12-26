"""Rechnet Resources/Beispiele/raster-serie.jpg: 5 x 4 mitgelieferte Beispielfotos, jede Spalte eine halbe Blende heller, rechts wie aufgenommen.
Die Liste steht in Sources/Werkstatt.swift (`Bildwerk.serienRaster`) und wird dort gelesen, damit App, Test und Bild dasselbe meinen."""
import os,re
import numpy as np
from PIL import Image
hier=os.path.dirname(os.path.abspath(__file__)); Z=os.path.join(hier,'../Resources/Beispiele/')
lin=lambda v:np.where(v<=.04045,v/12.92,((v+.055)/1.055)**2.4)
gam=lambda v:np.where(v<=.0031308,v*12.92,1.055*np.clip(v,0,None)**(1/2.4)-.055)
B,H=210,280
quelle=open(os.path.join(hier,'../Sources/Werkstatt.swift'),encoding='utf-8').read()
liste=re.findall(r'RasterFeld\("([\w-]+)", x: ([\d.]+), y: ([\d.]+), breite: ([\d.]+), licht: (-?[\d.]+)\)',quelle)
assert len(liste)==20,len(liste)
aus=Image.new('RGB',(5*B,4*H))
for i,(n,x,y,b,l) in enumerate(liste):
    im=Image.open(Z+f'beispiel-{n}.jpg').convert('RGB'); x,y,b,l=map(float,(x,y,b,l))
    w=b*im.width; h=w*4/3; u,v=x*im.width,y*im.height
    assert u+w<=im.width+1 and v+h<=im.height+1,(n,u+w,v+h,im.size)
    k=im.resize((B,H),Image.LANCZOS,box=(u,v,min(im.width,u+w),min(im.height,v+h)))
    a=np.clip(lin(np.asarray(k,float)/255)*2**l,0,1)
    aus.paste(Image.fromarray((gam(a)*255).round().astype('uint8')),(i%5*B,i//5*H))
aus.save(Z+'raster-serie.jpg',quality=88,optimize=True,progressive=True)
