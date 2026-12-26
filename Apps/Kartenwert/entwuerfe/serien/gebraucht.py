# Macht aus den gezeichneten Karten (hi-*.png aus serien.js) gebrauchte: gemalte Licht- und Schattenseiten, Druckraster, Karton, weiche Randspuren,
# feine Kratzer, Fensterglanz; Karte 1 bekommt Folienglanz. Aufruf: python3 gebraucht.py <Ordner mit hi-*.png> <Ziel>
import sys,numpy as np
from PIL import Image,ImageDraw,ImageFilter
from scipy import ndimage as nd
AUS,ZIEL=sys.argv[1:3]; W,H=945,1320
def gross(a,s,order=1): return np.asarray(Image.fromarray(a.astype('f4')).resize(s,Image.BICUBIC if order else Image.NEAREST))
def rausch(rs,w,h,s):
    a=rs.rand(int(h/s)+3,int(w/s)+3).astype('f4');return gross(a,(w,h))-.5
def weich(a,s): return nd.gaussian_filter(a,s,mode='nearest')
def malen(im,rs):
    """Je Farbflaeche: Licht von links oben, dunkler zur abgewandten Seite, mit Korn. Schrift und Kleines bleiben glatt."""
    a=np.asarray(im.resize((W,H),Image.LANCZOS)).astype(int);code=(a//10)@np.array([1,40,1600])
    feld=np.zeros((H,W),'f4');flaeche=np.zeros((H,W),'i4');n=0
    for c in [c for c,z in zip(*np.unique(code,return_counts=True)) if z>1500]:
        lab,k=nd.label(code==c)
        for i,sl in enumerate(nd.find_objects(lab),1):
            m=lab[sl]==i;A=m.sum()
            if A<1500: continue
            n+=1;h,w=m.shape;t=flaeche[sl];t[m]=n;flaeche[sl]=t
            if A<4200: continue
            r=float(np.clip(np.sqrt(A)*.11,4,34));p=int(r*2)
            q=weich(np.pad(m.astype('f4'),p),r);o=max(int(r*.8),2)
            rel=(np.roll(q,(-o,-o),(0,1))-np.roll(q,(o,o),(0,1)))[p:-p,p:-p]
            y,x=np.mgrid[0:h,0:w];lauf=.5-(x/max(w,1)*.35+y/max(h,1)*.65)
            f=feld[sl];f[m]=(rel*.27+lauf*.20)[m];feld[sl]=f
    ix=nd.distance_transform_edt(flaeche==0,return_distances=False,return_indices=True)
    return feld[tuple(ix)],a
def rand(w,h):
    u=w/W;y,x=np.mgrid[0:h,0:w].astype('f4');r=47*u;qx=np.maximum(np.abs(x-w/2+.5)-(w/2-r),0);qy=np.maximum(np.abs(y-h/2+.5)-(h/2-r),0)
    d=np.where((qx>0)|(qy>0),r-np.hypot(qx,qy),1e6);d=np.minimum(d,np.minimum(np.minimum(x,w-1-x),np.minimum(y,h-1-y)))
    ecke=np.exp(-((np.minimum(x,w-x)+np.minimum(y,h-y))/(105*u))**2);return d/u,ecke
def muenze(quelle):
    """Patina in den Vertiefungen, blanke Hoehen, Umlaufspuren und kleine Kerben am Rand."""
    im=Image.open(quelle).convert('RGBA');w,h=im.size;rs=np.random.RandomState(41);a=np.asarray(im).astype('f4')/255;g=a[...,:3].mean(-1);al=a[...,3]
    R=lambda s:rausch(rs,w,h,s);y,x=np.mgrid[0:h,0:w].astype('f4');r=np.hypot(x-w/2,y-h/2)/(w/2)
    zeich=np.sqrt(weich((g-weich(g,9))**2,3.2));tal=np.clip(zeich*7,0,1)*np.clip((weich(g,5)-g)*9+.42,0,1)
    fleck=np.clip(R(120)*1.5+R(45)*.9+.42,0,1);dunkel=np.clip(tal*.62+fleck*.20*(r<.93)+np.exp(-((r-.905)/.022)**2)*.34,0,.8)
    v=weich(g,.6);v=v*(1-dunkel);v=.06+v*.98+(g-weich(g,2.2))*.5
    ton=np.array([1.0,.982,.940])[None,None]*(1-fleck[...,None]*np.array([.0,.018,.05]))-dunkel[...,None]*np.array([.02,.05,.10])
    k=4;z=Image.new('L',(w*k//2,h*k//2),0);dr=ImageDraw.Draw(z);t=Image.new('L',z.size,0);dt=ImageDraw.Draw(t);q=k/2
    for i in range(210):
        px,py=rs.uniform(0,w),rs.uniform(0,h);wi=rs.uniform(0,np.pi);L=rs.exponential(20)+4;p=[((px+np.cos(wi)*L*u)*q,(py+np.sin(wi)*L*u+rs.normal(0,.2))*q) for u in np.linspace(0,1,6)]
        f=int(rs.uniform(35,150));b=int(rs.choice([1,1,1,2,3]));dr.line(p,fill=f,width=b);dt.line([(X+1.4,Y+1.6) for X,Y in p],fill=f,width=b)
    for i in range(46): # Schlagstellen
        px,py=rs.uniform(0,w)*q,rs.uniform(0,h)*q;m=rs.uniform(1.2,4);f=int(rs.uniform(70,170));dr.ellipse((px-m,py-m*.7,px+m,py+m*.7),fill=f);dt.ellipse((px-m-1.5,py-m*.7-1.5,px+m-1.5,py+m*.7-1.5),fill=f)
    hell,tief=[np.asarray(o.resize((w,h),Image.LANCZOS)).astype('f4')/255 for o in (z,t)]
    v=v+(1-v)*hell*.62-tief*.36*v;v*=1+R(1.2)*.07+R(3)*.05
    wk=np.arctan2(y-h/2,x-w/2);kerb=np.interp((wk+np.pi)/(2*np.pi)*150,np.arange(151),np.clip(rs.rand(151)-.80,0,1)*5);rl=np.exp(-((r-.975)/.018)**2)*kerb
    v*=1-.22*rl;v*=1-.42*np.exp(-((r-.992)/.013)**2);v=np.where(v>.7,.7+.25*(1-np.exp(-(v-.7)/.25)),v)
    c=np.clip(v[...,None]*ton,0,1);Image.fromarray((np.dstack([c,al])*255).astype('u1'),'RGBA').save(f'{ZIEL}/demo-coin.png',optimize=True)
def weicher_abrieb(w,h,n):
    """Deckung des Kartonkerns, 0 bis 1. Verlauf statt harter Kante, damit die Stelle auch stark vergroessert wie fotografiert aussieht."""
    if n not in SPUR: return np.zeros((h,w),'f4')
    u=w/W;rs=np.random.RandomState(700+n);R=lambda s:weich(rausch(rs,w,h,s*u),s*u*.22);d,_=rand(w,h);y,x=np.mgrid[0:h,0:w].astype('f4');x/=u;y/=u
    ort=np.zeros((h,w),'f4')
    for (ex,ey),reich,tief in SPUR[n]['ecken']: # Tiefe an der Ecke, laeuft nach beiden Seiten aus
        ort=np.maximum(ort,tief*np.clip(1.25-np.hypot(x-ex,y-ey)/reich,0,1)**1.3)
    lang=np.clip(R(120)*1.8+R(36)*1.1+.2,0,1)**1.5;ort=np.maximum(ort,SPUR[n]['kante']*lang)
    t=ort*np.clip(1+R(15)*1.5+R(6)*1.1+R(2.8)*.55,.05,2.2)
    kern=np.clip((t-d)/(1.6+t*.48)+.12,0,1)*np.clip(t*1.4,0,1);kern=kern*kern*(3-2*kern)*(.93+R(3.5)*.16+R(1.4)*.12)
    # dahinter einzelne geloeste Fasern, nach innen immer weniger
    faser=np.clip((R(2.6)*.8+R(1.5)*.7-.13)*4,0,1)*np.exp(-np.maximum(d-t,0)/(ort*.55+.4))*np.clip(ort/3,0,1)*.6
    return np.clip(weich(np.maximum(kern,faser),.35*u),0,.95)
def karte(n,abrieb=1.,kratzer=1.,knick=None,folie=(),glanz=.5):
    im=Image.open(f'{AUS}/hi-{n}.png').convert('RGB');w,h=im.size;u=w/W;rs=np.random.RandomState(100+(n if n!='back' else 50));R=lambda s:rausch(rs,w,h,s*u)
    c=np.asarray(im).astype('f4')/255;f,klein=malen(im,rs) if n!='back' else (np.zeros((H,W),'f4'),None);s=gross(f,(w,h));y,x=np.mgrid[0:h,0:w].astype('f4');y/=u;x/=u
    korn=R(.9)*.6+R(1.9)*.6
    s=s+korn*(.035+.55*np.abs(s));c=np.where((s>0)[...,None],c+(1-c)*np.clip(s,0,1)[...,None]*.75,c*(1+np.clip(s,-.8,0))[...,None])
    # Druckraster: je Farbe eigener Winkel, nur in Mitteltoenen
    for k,g in enumerate((15,75,45)):
        g=np.radians(g);p=2*np.pi/4.2;ra=np.cos((x*np.cos(g)+y*np.sin(g))*p)*np.cos((-x*np.sin(g)+y*np.cos(g))*p)
        c[...,k]+=ra*.16*c[...,k]*(1-c[...,k])
    if folie:
        ton=klein.astype('f4');grund=sum(k*np.exp(-((ton-np.array(f))**2).sum(-1)/1300) for f,k in folie)
        m=gross(np.clip(grund,0,1),(w,h))
        lage=(x*.72+y*.42)/235+weich(R(120),9*u)*.55
        far=np.stack([.5+.5*np.cos(2*np.pi*(lage+o)) for o in (0,.36,.68)],-1)
        band=np.clip(np.sin((x*.9+y*.38)/118+.6)*.5+.5,0,1)**2.2*.75+.16
        gl=np.zeros((h,w),'f4');z=Image.new('L',(w,h),0);dr=ImageDraw.Draw(z)
        for _ in range(620):
            px,py=rs.uniform(0,w),rs.uniform(0,h);r=rs.exponential(1.)*3.2*u+.8*u;v=int(rs.uniform(50,210));dr.ellipse((px-r,py-r,px+r,py+r),fill=v)
            if r>6*u: dr.ellipse((px-r*.7,py-r*.7,px+r*.7,py+r*.7),fill=v//3)
        gl=np.asarray(z.filter(ImageFilter.GaussianBlur(.6*u))).astype('f4')/255
        st=(m*(band*.62+gl*(.25+.6*band)))[...,None];c=1-(1-c)*(1-far*st*.74)
    # Karton und Alter: Schwarz wird weich, das Papier warm
    alt=np.clip(1-rand(w,h)[0]/90,0,1);c=.030+c*.945;c*=np.array([1,.988,.958])-alt[...,None]*np.array([.0,.012,.04])
    c*=1+(R(3)*.028+R(1)*.03+R(200)*.05)[...,None]
    # Fensterglanz, leicht gewellt; darin sieht man die Kratzer
    q=(x*.80+y*.60)+R(420)*70
    def fenster(a,b,sa,sb): return 1/((1+np.exp(np.clip((a-q)/sa,-50,50)))*(1+np.exp(np.clip((q-b)/sb,-50,50))))
    g=(fenster(300,470,7,16)+.55*fenster(505,560,6,10))*glanz*(1-y/H*.45)
    lin=Image.new('L',(w,h),0);dr=ImageDraw.Draw(lin)
    for _ in range(int(85*kratzer)):
        px,py=rs.uniform(0,w),rs.uniform(0,h);wi=rs.normal(.55,.5);L=rs.exponential(75)*u+15*u;b=rs.normal(0,.35);p=[]
        for t in np.linspace(0,1,14): p.append((px+np.cos(wi+b*t)*L*t,py+np.sin(wi+b*t)*L*t))
        dr.line(p,fill=int(rs.uniform(40,190)),width=int(max(1,rs.uniform(.3,1.)*u)))
    lin=np.asarray(lin.filter(ImageFilter.GaussianBlur(.35*u))).astype('f4')/255
    lin*=np.clip(R(26)*2.4+.75,0,1)
    c=c+(1-c)*(g*.36)[...,None]*np.array([.96,.98,1.])
    c=c+(1-c)*(lin*(.10+.75*g))[...,None]
    # Knick: helle, aufgebrochene Linie mit weichem Schatten daneben
    if knick:
        (x0,y0),(x1,y1)=knick;L=np.hypot(x1-x0,y1-y0);t=((x-x0)*(x1-x0)+(y-y0)*(y1-y0))/L;e=((x-x0)*(y1-y0)-(y-y0)*(x1-x0))/L+R(34)*5+R(7)*1.8
        ein=np.clip(t/30,0,1)*np.clip((L-t)/70,0,1);c*=(1-.20*np.exp(-((e-7)/8)**2)*ein)[...,None];c+=(1-c)*(.10*np.exp(-((e+8)/9)**2)*ein)[...,None]
        ri=np.exp(-(e/1.3)**2)*ein*np.clip(R(9)*3+.75,0,1);c=c*(1-ri[...,None]*.8)+np.array([.87,.84,.79])*ri[...,None]*.8
    # Raender: der helle Kartonkern kommt weich und ungleich durch; `spur` sagt, wo und wie tief. Ohne Eintrag bleibt die Karte sauber.
    kern=weicher_abrieb(w,h,n)
    c=c*(1-kern[...,None])+np.array([.855,.835,.795])*(1+R(2.2)*.06+R(7)*.05)[...,None]*kern[...,None]
    c*=(1-.16*np.exp(-np.maximum(rand(w,h)[0],0)/1.6))[...,None]
    out=Image.fromarray((np.clip(c,0,1)*255).astype('u1'));out.save(f'{ZIEL}/hi-{n}.png');gr=(1145,1600) if n==9 else (W,H);out.resize(gr,Image.LANCZOS).save(f'{ZIEL}/sample-{n}.jpg',quality=88) # 9: Die Nummer wird stark vergroessert gezeigt;print(n)
# Pharos Ignis (1): nur die Ecke unten links und ein kurzes Stueck Kante daneben. N° 1 (9): ringsum bespielt. Vulcanus (7): keine.
SPUR={1:dict(ecken=[((12,1308),62,6.2),((150,1320),60,1.3)],kante=0),9:dict(ecken=[((12,1308),95,8),((12,12),80,6),((933,1308),85,7),((933,12),75,6)],kante=3.0)}
ALLE={'back':dict(abrieb=.8,kratzer=1.,glanz=.35),1:dict(abrieb=.38,kratzer=.6,folie=(((42,36,119),1),((255,217,79),.7),((247,184,44),.7),((24,151,203),.6)),glanz=.30),2:dict(abrieb=1.1,kratzer=1.1,glanz=.5),3:dict(abrieb=1.35,kratzer=1.5,glanz=.55,knick=((772,1322),(948,1130))),
 7:dict(folie=(((217,31,69),.42),((255,183,155),.5),((174,17,51),.4)),abrieb=.7,kratzer=.8,glanz=.55),9:dict(abrieb=1.35,kratzer=1.4,glanz=.5,knick=((770,-4),(950,170)))}
if __name__=='__main__':
    for z in sys.argv[3:] or [*map(str,ALLE),'muenze']:
        if z=='muenze': muenze(f'{AUS}/demo-coin.png')
        else: karte(z if z=='back' else int(z),**ALLE.get(z if z=='back' else int(z)))
