"""Macht aus den erzeugten Vorlagen die Figuren-Bilder der App (Katalog Resources/Assets.xcassets/Figuren), hell und dunkel, mit Transparenz.
Vorlagen: Ordner `erzeugt` auf dem Zweig claude/freie-fotos (fig-<name>.png). Braucht numpy, scipy, Pillow.
  python3 tools/figuren/figuren.py <Ordner erzeugt> Resources/Assets.xcassets/Figuren [Name ...]
  python3 tools/figuren/figuren.py gelenke <Katalog-Ordner> <Ausgabe.png>     zeichnet die Gelenke aus BodyFigure.swift auf die Bilder
Wer eine Vorlage tauscht: Rahmen (RAHMEN), Masken und die Gelenke in Sources/Views/BodyFigure.swift neu pruefen."""
import math,os,re,sys
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as N
QUELLE=''
# Ausschnitt der Vorlage (x, y, Breite, Hoehe) und Groesse des fertigen Bildes; Seitenverhaeltnis und Boden passen zu BodyFigure
RAHMEN={'barbell_row-0':(106.0,45.4,802.0,939.6,580,680),
'barbell_row-1':(111.3,37.8,806.7,945.2,768,900),
'bench_press-0':(30.8,86.4,984.4,850.6,680,588),
'bench_press-1':(50.1,91.3,1443.8,849.1,900,529),
'check-deadlift':(85.8,32.7,860.0,954.2,613,680),
'check-lunge':(18.4,11.3,974.2,972.1,680,679),
'check-overhead_press':(274.8,55.0,480.8,1433.4,228,681),
'check-plank':(40.5,298.3,1459.4,428.6,680,200),
'check-pushup':(40.0,322.0,1467.4,384.3,680,178),
'check-squat':(56.0,111.7,917.5,1292.4,483,680),
'deadlift-0':(85.8,32.5,860.5,953.6,812,900),
'deadlift-1':(210.0,58.8,600.7,1421.8,287,680),
'example-squat-start':(181.0,18.4,659.2,1462.3,406,900),
'example-squat':(96.1,69.6,949.5,1406.2,844,1250),
'lat_pulldown-0':(122.3,60.0,783.6,1417.7,376,680),
'lat_pulldown-1':(102.0,60.0,815.6,1421.0,517,900),
'lunge-0':(229.2,4.9,547.0,1480.6,251,679),
'lunge-1':(16.3,14.1,979.7,976.6,900,897),
'muscle-abs':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-back':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-biceps':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-calves':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-chest':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-forearms':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-fullBody':(26.6,26.7,975.9,975.9,420,420),
'muscle-glutes':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-hamstrings':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-lowerBack':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-quadriceps':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-shoulders':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-traps':(0.0,0.0,1024.0,1024.0,420,420),
'muscle-triceps':(0.0,0.0,1024.0,1024.0,420,420),
'overhead_press-0':(205.5,78.1,619.4,1402.7,300,680),
'overhead_press-1':(275.4,60.0,478.1,1425.3,302,899),
'plank-0':(47.0,297.0,1453.0,427.8,900,265),
'push_up-0':(44.2,170.1,1450.6,687.8,680,322),
'push_up-1':(46.4,317.8,1462.2,383.9,900,236),
'squat-0':(175.0,18.3,659.5,1460.6,307,680),
'squat-1':(47.1,130.6,931.0,1271.0,659,900),
'stand':(28.7,29.7,968.7,968.7,420,420)}

# --- Freistellen und Masken
def load(n):
    a=np.array(Image.open(f'{QUELLE}/fig-{n}.png').convert('RGBA')).astype(np.float32)/255
    al=np.clip((a[...,3]-.12)/.84,0,1)
    l,k=N.label(al>.1)
    s=N.sum(al>.1,l,range(1,k+1)); keep=np.isin(l,[i+1 for i,v in enumerate(s) if v>400]); keep=N.binary_dilation(keep,iterations=2); al=al*keep
    core=N.binary_erosion(al>.97,iterations=2,border_value=1)
    i=N.distance_transform_edt(~core,return_distances=False,return_indices=True)
    rgb=a[...,:3]; rim=al<.97; rgb=np.where(rim[...,None],rgb[i[0],i[1]],rgb)
    return rgb,al
def masks(rgb,al):
    R,G,B=rgb[...,0],rgb[...,1],rgb[...,2]
    mx,mn=rgb.max(-1),rgb.min(-1);c=mx-mn
    s=lambda x:N.gaussian_filter(x,3)
    r,g,b=s(R),s(G),s(B); 
    blue=np.clip((b-np.maximum(r,g)-.16)/.12,0,1)*(al>0)
    navy=((b-r)>.05)&(b<.42)&(blue<.3)&(al>.1)
    m2=np.maximum(np.maximum(r,g),b);c2=m2-np.minimum(np.minimum(r,g),b)
    dark=(m2<.36)&(c2<.05)&(b-r>-.022)&(al>.1)
    def clean(m,o,k,mi):
        m=N.binary_opening(m,iterations=o);m=N.binary_closing(m,iterations=k)
        l,n=N.label(m);z=N.sum(m,l,range(1,n+1));return np.isin(l,[i+1 for i,v in enumerate(z) if v>mi])
    return blue,clean(navy,2,5,1500),clean(dark,3,5,1500)

# --- Beispiel-Kniebeuge: die Vorlage ist im Knie auf etwa 96 Grad gebeugt, fuer „fast tief genug“ wird sie um 14 Grad geoeffnet.
# Oberkoerper samt Oberschenkel drehen sich starr um das Knie, der Unterschenkel dagegen, die Fuesse bleiben flach.
K=np.array([539.,1012.]);AUF,AB,KNOECHEL=9.,-5.,1313.
def st(x):x=np.clip(x,0,1);return x*x*(3-2*x)
def rot(d,p):
    a=np.radians(d);c,s=np.cos(a),np.sin(a);return np.stack([c*p[0]-s*p[1],s*p[0]+c*p[1]])
def vor(p):
    r=p-K[:,None,None] if p.ndim==3 else p-K[:,None]
    g=np.degrees(np.arctan2(r[1],-r[0]))                  # 0 = links, positiv = nach unten
    links=1-st((g-18)/28); g2=np.degrees(np.arctan2(r[1],r[0])); rechts=1-st((g2+35)/70)
    w=np.where(r[0]<0,links,rechts);w=np.where((r[0]<0)&(g<0),1,w);w=np.where((r[0]<0)&(g>90),0,w)
    # nahe der Senkrechten unter und ueber dem Knie stimmen beide Seiten ueberein (0 bzw. 1)
    oben=rot(AUF,r);unten=rot(AB,r)
    fu=np.array([0.,KNOECHEL])-0;q=np.array([-120.,KNOECHEL-K[1]]);v=rot(AB,q[:,None])[:,0]-q
    f=st((p[1]-(KNOECHEL-50))/70);unten=unten*(1-f)+(r+v.reshape(2,*([1]*(p.ndim-1))))*f
    return oben*w+unten*(1-w)+(p-r)
def beuge(rgb,al):
    h,wd=al.shape;pad=60;yy,xx=np.mgrid[0:h+pad,0:wd].astype(float);p=np.stack([xx,yy]);q=p.copy()
    for _ in range(40):q=q+.7*(p-vor(q))
    g=lambda a:N.map_coordinates(a,[q[1],q[0]],order=3 if a.ndim==2 else 1,mode='nearest',prefilter=True)
    A=np.clip(N.map_coordinates(al,[q[1],q[0]],order=1,mode='constant'),0,1)
    return np.clip(np.stack([g(rgb[...,i]) for i in range(3)],-1),0,1).astype('f4'),A.astype('f4')

# --- Farben, Schatten, Ausgabe
G=lambda x,s:N.gaussian_filter(x.astype(np.float32),s)
def poly(sh,ps,soft):
    im=Image.new('L',(sh[1],sh[0]),0);d=ImageDraw.Draw(im)
    for p in ps:
        d.ellipse(p[1:],fill=255) if p[0]=='o' else d.polygon(p,fill=255)
    return G(np.array(im)/255.,soft)
lum=lambda c:c@np.array([.30,.59,.11],np.float32)
# HSV-Blau: Ton 220, wie Brand.muscle
def blue(v,sat):
    h=np.array([1.,.667,0.],np.float32) # Anteil der Saettigung je Kanal bei Ton 220
    return v[...,None]*(1-np.asarray(sat,np.float32)[...,None]*h)
SHORTS={'squat-1':[[(355,800),(430,803),(462,818),(505,838),(400,972),(335,945),(300,880)]],
'lunge-0':[[(450,790),(600,780),(600,955),(400,965),(400,900)]],
'lunge-1':[[(535,600),(600,555),(657,568),(614,715),(560,690),(525,650)],[(455,725),(572,725),(572,782),(445,782)]],
'muscle-quadriceps':[[(262,400),(300,300),(400,240),(520,280),(578,350),(520,572),(238,572)],[(612,300),(690,245),(765,310),(800,560),(535,560),(592,380)]],
'muscle-hamstrings':[[(235,400),(330,378),(440,375),(464,420),(474,510),(235,510)],[(480,420),(500,380),(620,372),(745,372),(800,420),(800,510),(480,510)]],
'muscle-glutes':[['o',246,122,455,388],['o',436,118,724,388]],
'muscle-fullBody':[[(300,400),(640,400),(640,650),(300,650)]]}
def tint(rgb,al,m,sat,v,amt):
    L=lum(rgb);ref=(L*m).sum()/m.sum();t=np.clip(v*(.45+.55*L/ref),0,.98)
    a=(m*amt)[...,None];return rgb*(1-a)+blue(t,sat)*a
def shorts_mask(navy,dark,al,gear):
    return G(N.binary_fill_holes(N.binary_closing((navy|dark)&~gear,iterations=6))&(al>.1)&~gear,1.2)
def okt(x0,y0,x1,y1):
    w,h=x1-x0,y1-y0;return[(x0+.14*w,y0),(x1-.12*w,y0),(x1,y0+.22*h),(x1,y1-.17*h),(x1-.1*w,y1),(x0+.18*w,y1),(x0,y1-.2*h),(x0,y0+.22*h)]
HANTELN={'lunge-0':[(342,802,416,914),(499,805,574,917),(614,773,691,891)],'lunge-1':[(412,659,474,756),(546,658,605,757),(619,688,677,733)],
'check-lunge':[(409,663,470,756),(530,663,594,756),(613,690,672,739)]}
def gearmask(n,rgb,al,dark):
    """Scheiben und Hanteln: dunkle graue Flaechen samt Kante"""
    out=np.zeros_like(dark)
    if n.startswith(('muscle','stand','push','plank','lat','check-pushup','check-plank')):return out
    mx,mn,d=rgb.max(-1),rgb.min(-1),rgb[...,2]-rgb[...,0]
    if n in HANTELN:
        m=poly(al.shape,[okt(*q) for q in HANTELN[n]],.3)>.5
        y=np.arange(al.shape[0])[:,None]
        return m&(mx<.62)&(d>-.05)&(al>.02)&~N.binary_dilation((d<-.12)&m,iterations=1)
    l,k=N.label(dark);z=N.sum(dark,l,range(1,k+1));c=N.center_of_mass(dark,l,range(1,k+1));bx=N.find_objects(l)
    g=min((i for i in range(k) if z[i]>8000),key=lambda i:c[i][0]) if 'bench' in n else int(np.argmax(z))
    H=bx[g][0].stop-bx[g][0].start;W=max(bx[g][1].stop-bx[g][1].start,.85*H)
    ok=[i for i in range(k) if z[i]>300 and abs(c[i][0]-c[g][0])<.62*H and abs(c[i][1]-c[g][1])<(1.7 if 'squat' in n else 1.05)*W]
    m=np.isin(l,[i+1 for i in ok])
    from scipy.spatial import ConvexHull
    ys,xs=np.nonzero(m);p=np.stack([xs,ys],1);h=p[ConvexHull(p).vertices]
    im=Image.new('L',(m.shape[1],m.shape[0]),0);ImageDraw.Draw(im).polygon([tuple(map(int,q)) for q in h],fill=1)
    hull=N.binary_dilation(np.array(im)>0,iterations=7)
    cand=hull&(mx<.5)&(d>-.018)&(d<.07)&(mx-mn<.09)
    return N.binary_opening(m|cand,iterations=1)&(al>.02)
def cloth(n,rgb,al,navy,dark,gear):
    """Hose, ohne Schuhe; dazu Polster von Bank und Sitz"""
    ys,xs=np.nonzero(al>.5);top,bot,le,ri=ys.min(),ys.max(),xs.min(),xs.max()
    l,k=N.label(navy&~gear);keep=np.zeros_like(navy)
    for i,q in enumerate(N.center_of_mass(navy&~gear,l,range(1,k+1))):
        shoe=q[1]<le+.2*(ri-le) if ('push' in n or 'plank' in n) else q[0]>bot-.13*(bot-top)
        if n.startswith('muscle') and n not in('muscle-fullBody','muscle-calves'):shoe=False
        if not shoe:keep|=l==i+1
    near=N.binary_dilation(keep,iterations=40);mx=rgb.max(-1);d=rgb[...,2]-rgb[...,0]
    m=(near&(mx<.40)&(d>-.012)&~gear&(al>.02))|keep|(near&(mx<.62)&(d>.06)&(d<.3)&(rgb[...,1]>rgb[...,0])&~gear&(al>.02))
    m=N.binary_opening(m,iterations=2);l,k=N.label(m);z=N.sum(m,l,range(1,k+1));m=np.isin(l,[i+1 for i,v in enumerate(z) if v>250])
    return N.binary_closing(m,iterations=5)&~gear&(al>.02)
def lift(L):return .10+.72*L/(L+.16)   # hebt dunklen Stoff, ohne helle Stellen auszubrennen
def cool(rgb,L,w,tone,lift):return rgb*(1-w[...,None])+np.clip(L[...,None]*np.array(tone)+lift,0,1)*w[...,None]
def paint(n,dark_mode):
    rgb,al=load(n)
    if n=='example-squat':rgb,al=beuge(rgb,al)
    rows=np.arange(al.shape[0])[:,None]
    if n=='muscle-glutes':   # gleiche Aufnahme ohne Blau auf der Hose
        q,qa=load('muscle-hamstrings');t=np.clip((492-rows)/8,0,1);rgb=rgb*(1-t[...,None])+q*t[...,None];al=al*(1-t)+qa*t
    if n=='muscle-hamstrings':al=np.where(rows>500,np.minimum(al,load('muscle-glutes')[1]),al)   # Keil zwischen den Beinen
    bl,navy,dk=masks(rgb,al)
    gear=gearmask(n,rgb,al,dk);cl=cloth(n,rgb,al,navy,dk,gear)
    if n=='muscle-traps':
        d=G(rgb[...,2]-rgb[...,0],3);w=np.clip((d-.045)/.05,0,1);w=np.clip(G(N.grey_dilation(w,size=(9,9)),4),0,1)*(rows>=365)
        L=G(rgb[...,2],1.5);ok=(al>.97)&(w<.02)&(rgb.max(-1)>.35)&(rgb.max(-1)-rgb.min(-1)<.12)
        ok=ok.astype(float);q=np.clip(N.gaussian_filter(ok,24)/.08,0,1);base=N.gaussian_filter(np.where(ok>0,rgb[...,1],0).astype(float),24)/np.maximum(N.gaussian_filter(ok,24),1e-9)*q+.74*(1-q)
        tex=L/np.maximum(G(np.where(al>.9,L,0),18)/np.maximum(G(al>.9,18),1e-3),.05)
        rgb=rgb*(1-w[...,None])+(base*np.clip(1+(tex-1)*1.3,.8,1.12))[...,None]*np.array([.985,.985,1.02])*w[...,None]
    if n=='muscle-shoulders':
        a,c=augen();rgb=rgb*(1-a[...,None])+c*a[...,None]
    # Uebergang Haut zu Blau ohne violetten Saum
    d=rgb[...,2]-rgb[...,0];sk=(d<-.12)&(al>.9)&(rgb.max(-1)>.3)
    if bl.max()>0 and sk.any():
        zone=G(N.binary_dilation(N.binary_dilation((bl>.5)&(d<.52),iterations=48)&N.binary_dilation(sk,iterations=60),iterations=2)&(rgb.max(-1)>.25),3)*(N.uniform_filter(sk.astype(float),141)>.02)
        ref=rgb[sk].mean(0);L=lum(rgb);t=np.clip((d+.22)/.42,0,1);shirt=np.clip((L-.54)/.06,0,1);bunt=np.clip((rgb.max(-1)-rgb.min(-1)-.06)/.04,0,1)
        mix=np.clip(ref*(L/lum(ref))[...,None],0,1)*(1-t[...,None])+blue(np.clip(L*1.78,0,.95),.6)*t[...,None]
        w=(zone*np.clip((t-.05)*5,0,1)*(1-shirt)*bunt*(bl<.98))[...,None];rgb=rgb*(1-w)+mix*w
    # ein Blau fuer alle Bilder (Ton 220 wie Brand.muscle)
    w=np.clip(bl*1.3,0,1);v=rgb.max(-1);s=np.clip(1-rgb.min(-1)/np.maximum(v,.01),0,.72);v2=v**.86
    fab=w*(rows<957) if n=='squat-0' else w*0      # hier faerbt schon das Bild die Hose
    v2=np.where(fab>0,v**.72*(1.12 if dark_mode else 1.),v2)
    if dark_mode:v2=np.clip(v2*1.06,0,1)
    rgb=rgb*(1-w[...,None])+blue(v2,s)*w[...,None]
    L=lum(rgb);g=np.clip(G(gear,1.),0,1);f=np.clip(G(cl,1.1),0,1)*(1-g)*(1-w)
    neutral=G(dk&~gear,1.5)
    if dark_mode:
        q=dk&~gear
        if n.startswith('lat'):q=q&(rows>700)
        p=np.clip(G(N.binary_closing(q,iterations=5)&(al>.1),1.6),0,1)*(1-f)*(1-g)*np.clip((.27-G(L,3))/.08,0,1)
        rgb=cool(rgb,lift(L),f,(.86,1.,1.22),0);rgb=cool(rgb,lift(L)*.92,p,(.92,1.,1.12),0)
        t=np.clip((L-.03)/.32,0,1.15);rgb=cool(rgb,.56+.30*t,g,(.945,.985,1.035),0)
        rgb=rgb+(np.clip(.30-lum(rgb),0,1)*(1-w)*.22)[...,None]
    else:
        f=G((dk&~gear&~navy)&((rows>700)|(not n.startswith('lat'))),1.2) if n.startswith(('bench','lat')) else f*0
        rgb=cool(rgb,L,f,(.92,1.,1.14),0);rgb=cool(rgb,L*1.12,g,(.86,1.,1.27),.006)
    if n=='muscle-traps':
        k=poly(al.shape,[[(452,372),(598,372),(650,432),(765,482),(690,570),(570,690),(466,900),(376,705),(265,580),(228,512),(392,432)]],12)*(rows>=367)*(al>.05)*.95
        t=np.clip(rgb[...,1]*1.27,0,.97)*(1.03 if dark_mode else 1);rgb=rgb*(1-k[...,None])+blue(np.clip(t,0,1),.60)*k[...,None]
    if n in SHORTS:
        m=poly(al.shape,SHORTS[n],12 if n!='muscle-fullBody' else 1)*np.clip(G(cl,1.1),0,1)*(1-g)
        ref=lum(rgb);t=ref/((ref*m).sum()/m.sum());v=np.clip((.80 if dark_mode else .72)*(.5+.5*t),0,.98)
        k=(m*.94)[...,None];rgb=rgb*(1-k)+blue(v,.70)*k
    if n=='muscle-fullBody':
        d=rgb[...,0]-rgb[...,2];m=np.clip(G((d>.08)&(rows>610)&(rows<930)&(al>.05),1.2)*1.2,0,1)*np.clip((925-rows)/20,0,1)
        rgb=tint(rgb,al,m,.60,.76,.92)
    if not dark_mode:   # weisses Hemd: feine Kante auf Weiss
        d=N.distance_transform_edt(np.pad(al>.5,1,constant_values=True))[1:-1,1:-1]
        shirt=G((rgb.min(-1)>.45)&(rgb.max(-1)-rgb.min(-1)<.12),2);rgb=rgb*(1-(.20*np.exp(-d/5)*shirt)[...,None])
    return np.clip(rgb,0,1),al
def shadow(al,dark_mode,u,upto):
    """weicher Schatten, wo etwas den Boden beruehrt; u = Koerpergroesse in Pixeln"""
    ys=np.nonzero((al>.8).sum(1)>3)[0];f=ys[-1]
    y=np.arange(al.shape[0])[:,None]
    band=(al>.5)*np.exp(-np.clip(f-y,0,None)/(.018*u))*(y<=f+1)
    col=band.max(0);col=G(col,.012*u)
    c=f-.010*u
    near=np.exp(-((y-c)/(.011*u))**2);far=np.exp(-((y-c)/(.024*u))**2)
    s=.30*near*col[None]+.13*far*G(col,.045*u)[None]
    return np.clip(s*(1.12 if dark_mode else 1.),0,.7)
def build(n,dark_mode,out=None):
    rgb,al=paint(n,dark_mode);x,y,b,h,*size=RAHMEN[n]
    pad=160;P=lambda a:np.pad(a,((pad,pad),(pad,pad))+((0,0),)*(a.ndim-2),mode='constant')
    whole=not n.startswith('muscle') or n in('muscle-fullBody','muscle-calves')
    pr=np.pad(rgb,((pad,pad),(pad,pad),(0,0)),mode='edge');pa=P(al)
    if whole:
        B=y+pad+h;s=shadow(pa,dark_mode,h if ('stand' in n or 'full' in n) else (b if b>h*1.6 else h)/1.15 if n!='muscle-calves' else 2300,h)
        s=s*np.clip((B-1-np.arange(pa.shape[0])[:,None])/(.022*min(b,h)+3),0,1);a=pa+(1-pa)*s;pr=np.where(a[...,None]>1e-4,pr*(pa/np.maximum(a,1e-4))[...,None]+np.array([.05,.06,.09])*(1-pa/np.maximum(a,1e-4))[...,None],pr);pa=a
    pre=np.dstack([pr*pa[...,None],pa]);box=(x+pad,y+pad,x+pad+b,y+pad+h)
    ch=[np.array(Image.fromarray(pre[...,i].astype(np.float32),'F').resize(size,Image.LANCZOS,box=box)) for i in range(4)]
    a=np.clip(ch[3],0,1);c=np.clip(np.dstack(ch[:3])/np.maximum(a,1e-3)[...,None],0,1);a[a<.012]=0;c[a==0]=0
    im=Image.fromarray((np.dstack([c,a])*255+.5).astype('uint8'),'RGBA');return im
def augen():
    """Offene Augen fuer „Schultern“: aus „Brust“, an Nase und Mund ausgerichtet"""
    s,_=load('muscle-shoulders');c,_=load('muscle-chest')
    ls,lc=s.mean(-1),c.mean(-1);best=[]
    T0=(100,190,560,690) # Nase/Mund im Brustbild
    hp=lambda a:a-N.gaussian_filter(a,6)
    t=hp(lc)[T0[0]:T0[1],T0[2]:T0[3]];H=hp(ls)
    for k in(.94,.97,1,1.03,1.06):
        tt=np.array(Image.fromarray(t).resize((round(t.shape[1]*k),round(t.shape[0]*k)),3));tt-=tt.mean()
        for dy in range(70,130):
            for dx in range(-60,40):
                y,x=T0[0]+dy,T0[2]+dx;w=H[y:y+tt.shape[0],x:x+tt.shape[1]]
                best.append(((w*tt).sum()/np.sqrt((w*w).sum()*(tt*tt).sum()),k,dy,dx))
    _,k,dy,dx=max(best)
    # c abbilden auf s: y_s = (y_c-100)*k+100+dy
    yy,xx=np.mgrid[0:1024,0:1024].astype(float);yc=(yy-T0[0]-dy)/k+T0[0];xc=(xx-T0[2]-dx)/k+T0[2]
    C=np.stack([N.map_coordinates(c[...,i],[yc,xc],order=1,mode='nearest') for i in range(3)],-1)
    a=poly((1024,1024),[[(555,112),(692,108),(692,172),(560,172)]],6)*(np.clip((yc-4)/8,0,1))
    g=lambda I:np.stack([N.gaussian_filter(I[...,i]*(a>.05),14)/np.maximum(N.gaussian_filter((a>.05)*1.,14),1e-3) for i in range(3)],-1)
    C=np.nan_to_num(np.clip(C*np.clip(np.nan_to_num(g(s)/np.maximum(g(C),1e-3),nan=1.),.8,1.25),0,1))
    return a.astype('f4'),C.astype('f4')
def gelenke(katalog,ziel):
    q=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../Sources/Views/BodyFigure.swift')).read()
    S=Image.new('RGB',(2200,1500),'white');x=y=0
    for n,p in re.findall(r'"figur-([^"]+)": spots\((.*?\))\)',q,re.S):
        i=Image.open(f'{katalog}/figur-{n}.imageset/{n}.png');k=min(740/i.height,540/i.width);i=i.resize((round(i.width*k),round(i.height*k)),1)
        P=[(float(a)*i.width,float(b)*i.height) for a,b in re.findall(r'\(([\d.]+), ([\d.]+)\)',p)];o=Image.new('RGBA',i.size,(255,)*4);o.alpha_composite(i);d=ImageDraw.Draw(o)
        d.line([P[j] for j in(6,5,4,1,2,3)],fill='red',width=3)
        for u,v in P:d.ellipse((u-5,v-5,u+5,v+5),outline='red',fill='white',width=2)
        w=lambda v,a,c:round(math.degrees(abs((math.atan2(P[a][1]-P[v][1],P[a][0]-P[v][0])-math.atan2(P[c][1]-P[v][1],P[c][0]-P[v][0])+math.pi)%(2*math.pi)-math.pi)),1)
        print(n,'Knie',w(5,4,6),'Huefte',w(4,1,5),'Ellbogen',w(2,1,3),'Neigung',round(math.degrees(math.atan2(P[1][0]-P[4][0],P[4][1]-P[1][1])),1))
        if x+o.width>2200:x=0;y+=750
        S.paste(o,(x,y));x+=o.width
    S.save(ziel)
def go(n):
    for d in(0,1):
        D=f'{sys.argv[2]}/figur-{n}.imageset';os.makedirs(D,exist_ok=True);build(n,d).save(f'{D}/{n}{"-dunkel" if d else ""}.png',optimize=True)
if __name__=='__main__':
    if sys.argv[1]=='gelenke':gelenke(*sys.argv[2:4]);sys.exit()
    from concurrent.futures import ProcessPoolExecutor
    QUELLE=sys.argv[1]
    with ProcessPoolExecutor(8) as p:list(p.map(go,sys.argv[3:] or RAHMEN))
