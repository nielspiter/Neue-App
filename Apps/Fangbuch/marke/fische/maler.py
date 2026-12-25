import sys
import numpy as np
from PIL import Image
from scipy.interpolate import PchipInterpolator, CubicSpline, make_interp_spline
from scipy.ndimage import gaussian_filter as G, distance_transform_edt as EDT
from PIL import ImageDraw
S=30.0; PAD=4.0
def hx(c): return np.array([int(c[i:i+2],16) for i in (1,3,5)],float)/255
def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def mix(a,b,t): return a+(b-a)*np.asarray(t)[...,None]
def kurve(p,n=300,k=3):
    p=np.array(p,float); t=np.r_[0,np.cumsum(np.hypot(*np.diff(p,axis=0).T))]; t/=t[-1]
    if len(p)<4: k=len(p)-1
    return make_interp_spline(t,p,k=k)(np.linspace(0,1,n))
class Bild:
    def __init__(s,H,seed=3):
        s.W=int((100+2*PAD)*S); s.H=int(H*S); s.rng=np.random.default_rng(seed)
        s.X=(np.arange(s.W)+.5)/S-PAD; s.Y=(np.arange(s.H)+.5)/S
        s.XX,s.YY=np.meshgrid(s.X,s.Y); s.rgb=np.zeros((s.H,s.W,3)); s.a=np.zeros((s.H,s.W))
    def px(s,p): p=np.asarray(p,float); return [((x+PAD)*S,y*S) for x,y in p]
    def rausch(s,sy,sx):
        n=G(s.rng.standard_normal((s.H//2+1,s.W//2+1)),(sy*S/2,sx*S/2)); n=(n-n.mean())/n.std()
        return np.repeat(np.repeat(n,2,0),2,1)[:s.H,:s.W]
    def flaeche(s,pts):
        im=Image.new('L',(s.W,s.H)); ImageDraw.Draw(im).polygon(s.px(pts),fill=255); return np.array(im)>0
    def sd(s,pts):
        m=s.flaeche(pts); return (EDT(m)-EDT(~m))/S
    def strich(s,pts,w0,w1=None,n=400):
        """weicher Strich mit wechselnder Breite, Maske 0..1"""
        w1=w0 if w1 is None else w1; c=kurve(pts,n); im=Image.new('L',(s.W,s.H)); d=ImageDraw.Draw(im)
        for i,(x,y) in enumerate(s.px(c)):
            f=i/(n-1); r=(w0+(w1-w0)*f)*S/2; d.ellipse([x-r,y-r,x+r,y+r],fill=255)
        return np.array(im)/255.
    def ueber(s,rgb,a):
        a=np.clip(a,0,1); o=a+s.a*(1-a); s.rgb=np.where(o[...,None]>1e-6,(rgb*a[...,None]+s.rgb*(s.a*(1-a))[...,None])/np.maximum(o,1e-6)[...,None],0); s.a=o
    def flosse(s,basis,rand,farben,n,stachel=0,bieg=0,deck=(.98,.80),rang=None,strahl=.16,flecken=None,glanz=.10,teilung=True,saumw=.012,seed=1):
        """basis/rand: Kurven gleicher Laufrichtung. farben: [(t,farbe)]. Strahlen laufen von der Basis zum Rand."""
        NU,NT=2600,1300; u=np.linspace(0,1,NU); t=np.linspace(0,1,NT); r=np.random.default_rng(seed)
        B=kurve(basis,NU); O=kurve(rand,NU)
        # Strahlen leicht ungleich verteilt
        kn=np.linspace(0,1,n+1); kn[1:-1]+=r.uniform(-.13,.13,n-1)/n; ph=np.interp(u,kn,np.arange(n+1))
        f=ph%1
        if stachel:  # Haut haengt hinter jedem Stachel durch
            ein=stachel*np.clip(1-(1-f)**3.2,0,1)*(1-ss(.93,1.0,f)); 
        else: ein=saumw*np.sin(f*np.pi)**.7+np.interp(ph,np.arange(n+1),r.uniform(0,saumw*1.2,n+1))
        O=O+(B-O)*ein[:,None]; d=O-B
        L=np.hypot(d[:,0],d[:,1])[:,None]; q=np.c_[-d[:,1],d[:,0]]/np.maximum(L,1e-6)
        P=B[None]+d[None]*t[:,None,None]+q[None]*L[None]*(bieg*np.sin(np.pi*t))[:,None,None]
        T=np.repeat(t[:,None],NU,1); 
        col=np.zeros((NT,NU,3)); ks=[k for k,_ in farben]; cs=np.array([hx(c) for _,c in farben])
        for i in range(3): col[...,i]=np.interp(T,ks,cs[:,i])
        # Strahl: Profil, aussen gegabelt
        d0=np.minimum(f,1-f); breit=.17*(1-.45*T)+.03
        st=np.exp(-(d0[None]/breit)**2)
        rel=-np.sign(f-.5)[None]*np.exp(-((d0[None]-breit)/(.10))**2)
        if teilung and not stachel:
            g=ss(.38,.62,T); sp=.10+.13*ss(.4,1,T); d1=np.abs(d0[None]-sp); st2=np.exp(-(d1/.075)**2)
            st=st*(1-g)+st2*g*.9; rel=rel*(1-.6*g)
            glied=.5+.5*np.sin(T*L.T*S*.42+ph[None]//1*1.7); st=st*(1-.10*g*glied)
        tone=np.interp(ph,np.arange(n+1),r.uniform(.93,1.06,n+1))
        col=col*tone[None,:,None]
        col=col*(1-strahl*st)[...,None]*(1+glanz*rel)[...,None]
        faser=G(r.standard_normal((NT//10,NU)),(6,1.6)); faser/=faser.std(); faser=np.repeat(faser,10,0)
        col=col*(1+.028*faser)[...,None]
        if flecken: col=flecken(col,T,ph,f,r)
        al=deck[0]+(deck[1]-deck[0])*ss(.15,1,T); al=al+(1-al)*st*.6
        al=al*(1-ss(.975,1.0,T)*.22)
        ix=((P[...,0]+PAD)*S).astype(int).ravel(); iy=(P[...,1]*S).astype(int).ravel(); ok=(ix>=0)&(ix<s.W)&(iy>=0)&(iy<s.H)
        id=iy[ok]*s.W+ix[ok]; N=s.W*s.H; w=np.bincount(id,minlength=N).astype(float)
        out=np.stack([np.bincount(id,col[...,i].ravel()[ok],N) for i in range(3)],-1)/np.maximum(w,1)[:,None]
        A=np.bincount(id,al.ravel()[ok],N)/np.maximum(w,1)
        out=out.reshape(s.H,s.W,3); A=A.reshape(s.H,s.W); w=w.reshape(s.H,s.W)
        # Loecher schliessen
        m=(w>0).astype(float); g=G(m,1.1); 
        for i in range(3): out[...,i]=np.where(w>0,out[...,i],G(out[...,i]*m,1.1)/np.maximum(g,1e-3))
        A=np.where(w>0,A,np.where(g>.5,G(A*m,1.1)/np.maximum(g,1e-3),0)); A=G(A,.7)
        return np.clip(out,0,1),A
def schuppen(B,sco,tro,kurs=.5,tief=.62):
    """sco: laufende Lage laengs (in Kachelbreiten), tro: quer. Gibt Kante, Abstand hinter der Vorderkante, Kachelnummern."""
    c0=np.floor((sco-tief)/kurs)-1; best=np.full(sco.shape,1e9); vis=np.zeros(sco.shape,int); kach=np.zeros(sco.shape,int); d=np.zeros(sco.shape); front=np.full(sco.shape,-1e9)
    done=np.zeros(sco.shape,bool)
    for k in range(5):
        c=c0+k; off=np.where(c%2==0,0,.5); ti=np.round(tro-off); dt=tro-off-ti
        e=c*kurs+tief*np.sqrt(np.clip(1-(2*dt)**2*.86,0,1)); hit=(sco<=e)&~done
        vis[hit]=c[hit]; kach[hit]=ti[hit]; d[hit]=(e-sco)[hit]
        front=np.where(~done&~hit,np.maximum(front,e),front); done|=hit
    return d,sco-front,vis,kach
def zufall(a,b,s=0):
    x=np.sin(a*127.1+b*311.7+s*74.7)*43758.5453; return x-np.floor(x)
def speichern(B,datei,breite):
    a=np.dstack([B.rgb*B.a[...,None],B.a]); k=3; H=B.H//k*k; W=B.W//k*k
    # Schon der weiche Rand gehoert zum Fisch: Hoeher angesetzt, saehen Maul und Schwanz angeschnitten aus.
    ys,xs=np.where(B.a>.03); x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1
    a=a[max(y0-1,0):y1+1,x0:x1]
    h=round(breite*a.shape[0]/a.shape[1]); ch=[np.array(Image.fromarray(a[...,i].astype('f4')).resize((breite,h),Image.LANCZOS)) for i in range(4)]
    al=np.clip(ch[3],0,1); rgb=np.stack(ch[:3],-1)/np.maximum(al,1e-3)[...,None]
    # leichte Schaerfe
    im=(np.dstack([np.clip(rgb,0,1),al])*255+.5).astype('u1'); im[al<.004]=0
    Image.fromarray(im,'RGBA').save(datei,optimize=True); print(datei,im.shape,h/breite)
