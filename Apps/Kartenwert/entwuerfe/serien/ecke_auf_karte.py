# Die helle Stelle aus der Nahaufnahme (ecke-2) an dieselbe Stelle des Kartenbilds setzen: beide zeigen dieselbe Karte
from PIL import Image,ImageFilter
import numpy as np
N='/tmp/entwurf/Kartenwert/neun/karten/'
k=230/47 # Eckradius im Nahbild 230, im Kartenbild 47
e=np.asarray(Image.open(N+'ecke-2.jpg').convert('RGB')).astype(float); y,x=np.mgrid[:e.shape[0],:e.shape[1]]
m=(e.mean(2)>95)&(x<300)&(y>600); ys,xs=np.nonzero(m); print('Stelle',xs.min(),xs.max(),ys.min(),ys.max())
a=Image.open('/tmp/entwurf/Kartenwert/neun/arbeit/sample-1-ohne.jpg').convert('RGB'); W,H=a.size
M=Image.fromarray((m*255).astype('uint8')).filter(ImageFilter.MaxFilter(5))
s=lambda im:im.resize((round(im.width*1.25/k),round(im.height*1.25/k)),Image.LANCZOS)
q=1.25; ox=3-138*q/k+0; oy=H-3-771*q/k # Spur einen Hauch groesser, sonst ist sie in der Kartenansicht nicht zu sehen
a.paste(s(Image.open(N+'ecke-2.jpg').convert('RGB')),(round(ox),round(oy)),s(M))
a.save('sample-1.jpg',quality=93)
