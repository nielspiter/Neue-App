# Druckbild der Fotokarte (Raster, Papierkorn, Glanz) und Vorlage fuer die Nahaufnahme. In diesem Ordner starten: python3 spielerkarte_druck.py <roh.png>
import sys,numpy as np
from PIL import Image
from scipy import ndimage as nd
a=np.asarray(Image.open(sys.argv[1]).convert('RGB').resize((2835,3960),Image.LANCZOS)).astype('f4')/255;h,w=a.shape[:2]
y,x=np.mgrid[0:h,0:w].astype('f4');rs=np.random.RandomState(4)
for k,g in enumerate((15,75,45)): # feines Druckraster, nur Mitteltoene
    g=np.radians(g);p=2*np.pi/8.4;ra=np.cos((x*np.cos(g)+y*np.sin(g))*p)*np.cos((-x*np.sin(g)+y*np.cos(g))*p);a[...,k]+=ra*.13*a[...,k]*(1-a[...,k])
a=.028+a*.945;a*=1+nd.gaussian_filter(rs.randn(h,w),1.2)[...,None]*.05
q=x/3*.8+y/3*.6;gl=np.exp(-((q-420)/95)**2)*.07+np.exp(-((q-640)/40)**2)*.04;a+=(1-a)*(gl*(1-y/h*.5))[...,None]
Image.fromarray((np.clip(a,0,1)*255).astype('u1')).save('hi-1.png')
R=open('fotos.py').read().split('V,P=hoch')[0].replace('sys.argv[1:3]','("","")').replace('ci=ci+e*30','ci=ci+e*6')
ns={};exec(R,ns);c=Image.open('hi-1.png').convert('RGB')
def ecke(i,w0,h0,k,ue,uo):
    U=w0/k;V=h0/k;ox=-37.8 if i%2==0 else 945+37.8-U;oy=-32.8 if i<2 else 1320+32.8-V;f=lambda X,Y:((X-ox)*k,(Y-oy)*k)
    return ns['legen'](ns['tisch'](w0,h0,k,.1),c,[f(0,0),f(945,0),f(945,1320),f(0,1320)],.12,k=k)
k=1024/275.6
Image.fromarray(np.clip(ecke(2,1024,1024,k,0,0),0,255).astype('u1')).save('vorlage-ecke.png')
