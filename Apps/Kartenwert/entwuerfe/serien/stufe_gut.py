# Macht „Gut“ (stufe-4) deutlicher als „Sehr gut“ (stufe-3): dasselbe Bild, dazu ein Teil des Abriebs und der Kratzer von „Leicht bespielt“ (stufe-5).
# Aufruf nach spielerkarte_stufen.py, einmal: python3 stufe_gut.py <Ordner DemoPhotos>
import sys,numpy as np
from PIL import Image
from scipy import ndimage as nd
P=sys.argv[1];L=lambda i:np.asarray(Image.open(f'{P}/stufe-{i}.jpg').convert('RGB')).astype('f4')
gut,leicht=L(4),L(5);h,w=gut.shape[:2]
g=lambda a,s:nd.gaussian_filter(a,(s,s,0))
x0,y0,r=124,659,145   # linke und untere Kante der Karte, Radius der Ecke
y,x=np.mgrid[0:h,0:w].astype('f4')
qx,qy=np.maximum(x0+r-x,0),np.maximum(y-(y0-r),0)
d=np.where((qx>0)&(qy>0),r-np.hypot(qx,qy),np.minimum(x-x0,y0-y))
ecke=np.clip(1-np.hypot(x-x0-40,y-y0+40)/230,0,1)
# Kante: heller Karton, an der Ecke breiter
band=7+20*ecke
# mit Luecken, damit „Leicht bespielt“ mit durchgehend rauer Kante deutlich staerker bleibt
rs=np.random.RandomState(5);lu=nd.zoom(rs.rand(h//38+3,w//38+3),38,order=1)[:h,:w]
teil=np.clip((lu-.5)*7+ecke*3,0,1)
hell=np.clip((leicht.mean(-1)-g(gut,5).mean(-1)-22)/30,0,1)
kante=hell*np.clip((band-d)/6,0,1)*(d>-3)*teil
# Kratzer: nur das Feine, ohne den gelblichen Ton der staerker benutzten Karte
fein=leicht-g(leicht,5)-(gut-g(gut,5))
kratzer=fein*(np.clip((np.abs(fein).mean(-1)-7)/8,0,1)*np.clip((d-8)/6,0,1)*.4)[...,None]
m=nd.gaussian_filter(kante,.6)[...,None]
o=(gut+kratzer)*(1-m)+leicht*m
Image.fromarray(np.clip(o,0,255).astype('u1')).save(f'{P}/stufe-4.jpg',quality=88)
