import sys,math,os; sys.path.insert(0,'/tmp/entwurf/Lichtprobe/arbeit')
import numpy as np
from bilder import lad,ev,roh,dreh,lin
from PIL import Image
def klein(im,k):
    s=min(1,k/max(im.size)); return im.resize((round(im.width*s),round(im.height*s)),Image.LANCZOS)
def mass(im):
    a=lin(np.asarray(klein(im,256),float)/255); L=np.sort(a.max(2).ravel())[int((a.shape[0]*a.shape[1]-1)*.995+.5)]
    med=np.median(a@np.array([.2126,.7152,.0722])); raw=math.log2(.9/L)
    return L,med,(min(4,max(1,round(raw*2)/2)) if L<.3 and med>=.003 else 0),raw
Z='/home/user/wt/bild/Apps/Lichtprobe/Resources/Beispiele/'
bl=[]
for n,d,g in [('berge',-2,0),('stadt',-2.2,0),('wiese',-2,0),('garten',-2,0),('kueste',0,2.5)]:
    o=roh(lad(n),d) if d else lad(n); L,m,s,raw=mass(o); print(n,o.size,round(L,3),round(m,4),s,round(raw,2))
    v=o; f=ev(dreh(v,-g),s)
    H=800 if n=='kueste' else 480
    for x,t in((v,'vorher'),(f,'nachher')):
        y=x.resize((round(x.width*H/x.height),H),Image.LANCZOS) if x.height>H else x
        y.save(Z+f'paar-{n}-{t}.jpg',quality=86,optimize=True,progressive=True); bl.append(y.resize((round(y.width*240/y.height),240)))
def streifen(k,n,grad):
    s=mass(k)[2]; print(n,mass(k)); w,h=k.size; aus=Image.new('RGB',k.size)
    for i in range(5):
        t=i/4; f=ev(dreh(k,-grad*t),s*t); a,b=round(w*i/5),round(w*(i+1)/5); aus.paste(f.crop((a,0,b,h)),(a,0))
    aus.save(Z+f'streifen-{n}.jpg',quality=88,optimize=True,progressive=True)
streifen(lad('kueste-hoch'),'kueste-hoch',2.4)   # Start
streifen(roh(lad('garten'),-2),'garten',0)       # Serie vor der Auswahl
