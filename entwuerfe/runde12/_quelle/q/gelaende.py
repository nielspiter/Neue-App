# Rechnet das Kartenbild (hell, gedämpft wie Apple Karten) aus Höhe, Wald und Feldern. Einheiten: Meter, x Ost, y Nord.
import numpy as np,json,re,subprocess,sys
from PIL import Image,ImageDraw
from scipy.ndimage import distance_transform_edt as edt,gaussian_filter as gf,map_coordinates as mc
from scipy.spatial import cKDTree
X0,X1,Y0,Y1,R=-2300,3500,-2700,2700,2.0  # 2 m Raster
nx,ny=int((X1-X0)/R),int((Y1-Y0)/R);rng=np.random.default_rng(7)
def noise(size,seed):
    g=np.random.default_rng(seed).normal(size=(int((Y1-Y0)/size)+4,int((X1-X0)/size)+4))
    yy,xx=np.mgrid[0:ny,0:nx]*R/size+1
    n=mc(g,[yy,xx],order=3);return n
def fbm(size,seed,o=5):
    return sum(noise(size/2**i,seed+i)*.5**i for i in range(o))
src=open(sys.argv[1]).read()
world=json.loads(subprocess.check_output(['node','-e',open('welt.js').read()+';console.log(JSON.stringify(WELT))']))
def mask(poly):
    im=Image.new('L',(nx,ny));ImageDraw.Draw(im).polygon([((x-X0)/R,(Y1-y)/R) for x,y in poly],fill=1);return np.array(im,bool)
def sd(m): return (edt(m)-edt(~m))*R
f=np.full((ny,nx),-9999.)
for p in world['wald']: f=np.maximum(f,sd(mask(p)))
yy,xx=np.mgrid[0:ny,0:nx];wx=X0+xx*R;wy=Y1-yy*R
far=np.clip((np.hypot(np.maximum(abs(wx-900)-2000,0),np.maximum(abs(wy)-1050,0)))/300,0,1)
extra=fbm(620,40,4)*190-170-(1-far)*600
rough=fbm(150,11,5)*34
wald=np.maximum(gf(f,14)+rough,extra+rough)
for p in world['lichtung']: wald=np.minimum(wald,-(gf(sd(mask(p)),10)+rough*.6))
# Täler am Bach
l=Image.new('L',(nx,ny));d=ImageDraw.Draw(l)
for s in world['bach']: d.line([((x-X0)/R,(Y1-y)/R) for x,y in s],fill=1,width=2)
db=edt(np.array(l)==0)*R
h=fbm(900,70,6)*46+np.minimum(db,700)*.11
gy,gx=np.gradient(gf(h,16),R);sh=(-gx*.7+gy*.7);sh=np.clip(sh/.13,-1,1)
# Felder: Schläge, gedrehtes, gestrecktes Zellmuster
a=.45;pts=rng.uniform([X0,Y0],[X1,Y1],(330,2));T=lambda x,y:np.stack([(x*np.cos(a)+y*np.sin(a))/1.9,(-x*np.sin(a)+y*np.cos(a))],-1)
t=cKDTree(T(pts[:,0],pts[:,1]));dd,ii=t.query(T(wx+gf(rough,8)*.4,wy).reshape(-1,2),k=2)
ton=rng.integers(0,4,330)[ii[:,0]].reshape(ny,nx);rand=(dd[:,1]-dd[:,0]).reshape(ny,nx)
F=np.array([[243,246,242],[236,243,233],[240,245,240],[231,241,229]],float)
FN=np.array([[21,24,27],[23,26,29],[20,23,26],[24,27,30]],float)
np.savez_compressed('/tmp/gel.npz',wald=wald.astype('f4'),sh=sh.astype('f4'))
def view(name,cx,cy,s,w,h,oy=None,dpr=2,nacht=False):
    oy=h/2 if oy is None else oy;W,H=int(w*dpr),int(h*dpr)
    py,px=np.mgrid[0:H,0:W];mx=cx+(px/dpr-w/2)/s;my=cy-(py/dpr-oy)/s
    c=[(Y1-my)/R,(mx-X0)/R];S=lambda A,o=1:mc(A,c,order=o,mode='nearest')
    m=R/2;wv=S(wald,1);pxm=1/(s*dpr);aw=np.clip(wv/(1.2*pxm)+.5,0,1)[...,None]
    base=(FN if nacht else F)[S(ton.astype('f4'),0).astype(int)];rn=np.clip(S(rand.astype('f4'))/max(3.5,1.3*pxm),0,1)[...,None]
    base=base*rn+np.array([33,37,41] if nacht else [249,251,249])*(1-rn)
    # Wald: Rand etwas dunkler, innen leichte Kronenstruktur
    k=S(krone);forest=np.array([201,227,194])+k[...,None]*np.array([3,2.5,3]);edge=np.clip(1-wv/ (3*pxm),0,1)[...,None];forest=forest-edge*np.array([14,9,14])
    if nacht: forest=np.array([38,62,46])+k[...,None]*np.array([1.5,2,1.5])+edge*np.array([10,14,11])
    im=base*(1-aw)+forest*aw
    sc=S(sh)[...,None];im=im+np.where(sc>0,sc*4,sc*8)*(.45 if nacht else 1)*(.75+.35*aw)
    Image.fromarray(np.clip(im,0,255).astype('u1')).save(name)
krone=np.clip(fbm(26,90,3),-2,2)
for v in json.load(open('ansichten.json')): view('../bild-'+v[0]+'.png',*v[1:]);print(v[0])
