"""Macht aus den erzeugten Vorlagen die Figuren-Bilder der App (Katalog Resources/Assets.xcassets/Figuren), hell und dunkel, mit Transparenz.
Vorlagen: Ordner `erzeugt` auf dem Zweig claude/freie-fotos (fig-<name>.png, setfolio-koerper-<name>.png, hantel-check-squat.png). Braucht numpy, scipy, Pillow.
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
'lunge-1':[[(535,600),(600,555),(657,568),(614,715),(560,690),(525,650)],[(455,725),(572,725),(572,782),(445,782)]]}
def okt(x0,y0,x1,y1):
    w,h=x1-x0,y1-y0;return[(x0+.14*w,y0),(x1-.12*w,y0),(x1,y0+.22*h),(x1,y1-.17*h),(x1-.1*w,y1),(x0+.18*w,y1),(x0,y1-.2*h),(x0,y0+.22*h)]
HANTELN={'lunge-0':[(342,802,416,914),(499,805,574,917),(614,773,691,891)],'lunge-1':[(412,659,474,756),(546,658,605,757),(619,688,677,733)],
'check-lunge':[(409,663,470,756),(530,663,594,756),(613,690,672,739)]}
# Mitte und halbe Hoehe der hinteren Scheibe, wo Kopf und Rumpf sie in Stuecke teilen
HINTEN={'squat-0':(572,357,192),'squat-1':(611,434,194),'check-squat':(611,434,194),'example-squat-start':(582,355,192),'example-squat':(679,458,200)}
def gearmask(n,rgb,al,dark):
    """Scheiben und Hanteln: dunkle graue Flaechen samt Kante"""
    out=np.zeros_like(dark)
    if n.startswith(('stand','push','plank','lat','check-pushup','check-plank')):return out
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
    out=N.binary_opening(m|cand,iterations=1)
    if n in HINTEN:
        x,y,r=HINTEN[n];Y,X=np.mgrid[0:al.shape[0],0:al.shape[1]]
        teil=N.binary_opening((np.hypot(X-x,Y-y)<r)&(mx<.36)&(np.abs(d)<.05)&(X>x+20),iterations=2);l,k=N.label(teil);z=N.sum(teil,l,range(1,k+1))
        out|=N.binary_dilation(np.isin(l,[i+1 for i,v in enumerate(z) if v>1500 and N.center_of_mass(l==i+1)[0]>y+20]),iterations=2)&(mx<.45)
    return out&(al>.02)
def cloth(n,rgb,al,navy,dark,gear):
    """Hose, ohne Schuhe; dazu Polster von Bank und Sitz"""
    ys,xs=np.nonzero(al>.5);top,bot,le,ri=ys.min(),ys.max(),xs.min(),xs.max()
    l,k=N.label(navy&~gear);keep=np.zeros_like(navy)
    for i,q in enumerate(N.center_of_mass(navy&~gear,l,range(1,k+1))):
        shoe=q[1]<le+.2*(ri-le) if ('push' in n or 'plank' in n) else q[0]>bot-.13*(bot-top)
        if not shoe:keep|=l==i+1
    near=N.binary_dilation(keep,iterations=40);mx=rgb.max(-1);d=rgb[...,2]-rgb[...,0]
    m=(near&(mx<.40)&(d>-.012)&~gear&(al>.02))|keep|(near&(mx<.62)&(d>.06)&(d<.3)&(rgb[...,1]>rgb[...,0])&~gear&(al>.02))
    m=N.binary_opening(m,iterations=2);l,k=N.label(m);z=N.sum(m,l,range(1,k+1));m=np.isin(l,[i+1 for i,v in enumerate(z) if v>250])
    return N.binary_closing(m,iterations=5)&~gear&(al>.02)
def lift(L):return .10+.72*L/(L+.16)   # hebt dunklen Stoff, ohne helle Stellen auszubrennen
def cool(rgb,L,w,tone,lift):return rgb*(1-w[...,None])+np.clip(L[...,None]*np.array(tone)+lift,0,1)*w[...,None]
# --- Vordere Scheibe: Die Vorlagen zeigen nur die hintere, vorn waere die Stange leer. Gesetzt wird die Scheibe aus „hantel-check-squat“,
# so beladen wie ueberall in der App: innen die grosse dunkle (20), davor eine kleine dunkle und eine gleich grosse orange (2,5 und 2,5 fuer den Zuwachs), also 70 kg. Mitte (x, y) und halbe Hoehe im Bild
# der Vorlage. Beim Bankdruecken und Schulterdruecken laege sie genau vor Gesicht und Muskel, dort bleibt das Ende frei.
SCHEIBE={'squat-0':(346,512,172),'squat-1':(312,522,184),'check-squat':(312,522,184),'example-squat':(328,452,184),'example-squat-start':(352,503,176),
'deadlift-0':(362,816,141),'check-deadlift':(362,816,141),'deadlift-1':(372,899,163),'barbell_row-0':(486,782,146),'barbell_row-1':(306,526,150)}
def teller():
    """grosse Scheibe als (Helligkeit 0..1, Maske Gummi, Farbe Stahl, Deckung), Mitte in der Mitte"""
    a=np.array(Image.open(f'{QUELLE}/hantel-check-squat.png').convert('RGBA')).astype(np.float32)[317:661,136:480]/255
    r,g,b=a[...,0],a[...,1],a[...,2]
    y,x=np.mgrid[0:344,0:344];gummi=(r-b>.30)&(r>.35)&(a[...,3]>.9)&(((x-172)/151)**2+((y-172)/161)**2<1)
    l,k=N.label(gummi);z=N.sum(gummi,l,range(1,k+1));m=N.binary_fill_holes(l==int(np.argmax(z))+1)
    # Rand in Polarform glaetten, sonst traegt er die Kerben der Vorlage
    w=np.degrees(np.arctan2(y-172,x-172))%360;d=np.hypot(x-172,y-172);R=np.array([d[m&(np.abs((w-g+180)%360-180)<1)].max() for g in range(360)])
    R=N.gaussian_filter1d(N.median_filter(R,15,mode='wrap'),7,mode='wrap')-1.5;al=np.clip(np.interp(w,np.arange(361),np.append(R,R[0]))-d+.5,0,1)
    return a[...,:3],np.clip(G(gummi&m|(d>120),.8),0,1),al
def scheibe(h,neu,dark_mode):
    """fertige Scheibe mit halber Hoehe h: RGB und Deckung"""
    rgb,gum,al=teller();L=lum(rgb);ref=(L*gum).sum()/gum.sum();t=L/ref
    if neu:
        c=np.array([.985,.565,.375] if dark_mode else [.800,.315,.085],np.float32);col=c*(t**1.15)[...,None]+np.clip(t-1.12,0,1)[...,None]*.5
    else:
        v=(.66+.55*(t-1)) if dark_mode else (.155+.26*(t-1))
        col=np.clip(v,.03,.97)[...,None]*np.array([.955,.99,1.04] if dark_mode else [.80,1.,1.32],np.float32)
    out=rgb*(1-gum[...,None])+np.clip(col,0,1)*gum[...,None]
    n=int(round(344*h/158));f=lambda x:np.array(Image.fromarray(x.astype(np.float32),'F').resize((n,n),Image.LANCZOS))
    A=np.clip(f(al),0,1);pre=[f(out[...,i]*al) for i in range(3)]
    return np.clip(np.dstack(pre)/np.maximum(A,1e-3)[...,None],0,1),A
def auflegen(rgb,al,part,cx,cy,schatten,versatz):
    p,a=part;n=a.shape[0];x,y=int(round(cx-n/2)),int(round(cy-n/2));P=np.zeros_like(rgb);A=np.zeros_like(al)
    y0,x0=max(y,0),max(x,0);y1,x1=min(y+n,al.shape[0]),min(x+n,al.shape[1])
    P[y0:y1,x0:x1]=p[y0-y:y1-y,x0-x:x1-x];A[y0:y1,x0:x1]=a[y0-y:y1-y,x0-x:x1-x]
    s=N.shift(G(A,versatz*.8),(versatz,versatz*.55),order=1)*schatten
    rgb=rgb*(1-s[...,None])+np.array([.05,.06,.09],np.float32)*s[...,None]
    aus=A+al*(1-A);rgb=(P*A[...,None]+rgb*(al*(1-A))[...,None])/np.maximum(aus,1e-4)[...,None]
    return np.where(aus[...,None]>1e-4,rgb,P),aus
def beladen(n,rgb,al,dark_mode):
    cx,cy,h=SCHEIBE[n]
    rgb,al=auflegen(rgb,al,scheibe(h,0,dark_mode),cx,cy,.42,.07*h)
    k=h*190/450*1.12
    p,a=scheibe(k,0,dark_mode);p=np.clip(p*.80 if dark_mode else p*1.55+.045,0,1)   # etwas heller bzw. dunkler, sonst verschwindet sie auf der grossen
    rgb,al=auflegen(rgb,al,(p,a),cx+.020*h,cy-.004*h,.30 if dark_mode else .55,.045*h)
    return auflegen(rgb,al,scheibe(k,1,dark_mode),cx-.120*h,cy+.045*h,.30 if dark_mode else .50,.030*h)
def paint(n,dark_mode):
    rgb,al=load(n)
    if n=='example-squat':rgb,al=beuge(rgb,al)
    rows=np.arange(al.shape[0])[:,None]
    bl,navy,dk=masks(rgb,al)
    gear=gearmask(n,rgb,al,dk);cl=cloth(n,rgb,al,navy,dk,gear)
    if n=='bench_press-0':   # unter dem Polster und am Kopf liegt nur Schatten, kein Stoff
        spalten=np.arange(al.shape[1])[None];weg=((rows>718)&(spalten<600))|((spalten<242)&(rows<668));cl&=~weg;dk&=~weg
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
    if n in SHORTS:
        m=poly(al.shape,SHORTS[n],12)*np.clip(G(cl,1.1),0,1)*(1-g)
        ref=lum(rgb);t=ref/((ref*m).sum()/m.sum());v=np.clip((.80 if dark_mode else .72)*(.5+.5*t),0,.98)
        k=(m*.94)[...,None];rgb=rgb*(1-k)+blue(v,.70)*k
    if not dark_mode:   # weisses Hemd: feine Kante auf Weiss
        d=N.distance_transform_edt(np.pad(al>.5,1,constant_values=True))[1:-1,1:-1]
        shirt=G((rgb.min(-1)>.45)&(rgb.max(-1)-rgb.min(-1)<.12),2);rgb=rgb*(1-(.20*np.exp(-d/5)*shirt)[...,None])
    if n in SCHEIBE:rgb,al=beladen(n,np.clip(rgb,0,1),al,dark_mode)
    return np.clip(rgb,0,1),al
# --- Muskeltafel: ein Mann in einer Bildserie ohne Farbe (setfolio-koerper-*.png). Der Muskel wird hier eingefaerbt: Umriss von Hand auf dem
# Bild gesetzt (linke Seite, die rechte gespiegelt an der Achse), weicher Rand, Hautzeichnung bleibt, dazu Fasern in ihrer wahren Richtung.
KOERPER={'vo':('vorn-oben-a',510),'ho':('hinten-oben-a',510),'vb':('vorn-beine-b',511),'hb':('hinten-beine-b',510)}
# Umriss und Faserrichtung: ('z', x, y) laeuft auf diesen Punkt zu, ('w', Grad) ueberall gleich
MUSKEL={
'chest':('vo',[(498,318),(430,284),(345,276),(278,300),(256,360),(240,425),(244,462),(268,506),(314,540),(370,555),(430,549),(476,524),(496,488),(502,430)],('z',205,395)),
'shoulders':('vo',[(246,236),(200,243),(150,268),(114,312),(95,370),(93,430),(103,478),(132,540),(172,498),(218,428),(238,366),(252,300)],('z',128,600)),
'biceps':('vo',[(205,474),(228,520),(228,590),(212,655),(190,705),(160,733),(132,714),(118,655),(120,590),(142,530),(174,490)],('z',150,860)),
'abs':('vo',[(506,566),(450,570),(398,594),(380,680),(380,780),(390,880),(416,960),(458,1012),(506,1020)],('w',90)),
'forearms':('vo',[(44,745),(92,752),(146,782),(184,762),(178,840),(162,920),(142,990),(118,1056),(92,1100),(66,1104),(42,1068),(28,1000),(24,900),(30,800)],('z',66,1400)),
'back':('ho',[(186,548),(212,640),(238,715),(268,795),(282,870),(306,925),(364,985),(430,1040),(488,1085),(492,900),(490,735),(456,680),(390,642),(320,622),(255,606),(214,580)],('z',176,520)),
'traps':('ho',[(502,150),(458,160),(432,206),(398,240),(322,280),(250,310),(292,334),(360,352),(402,424),(440,520),(474,640),(502,735)],('z',262,326)),
'lowerBack':('ho',[(498,720),(472,750),(446,820),(428,900),(418,980),(420,1060),(436,1122),(470,1166),(498,1172)],('w',88)),
'triceps':('ho',[(98,580),(130,540),(168,548),(192,606),(198,680),(184,745),(160,790),(128,800),(104,828),(84,820),(70,770),(62,700),(66,640)],('z',98,1000)),
'quadriceps':('vb',[(230,440),(495,440),(482,520),(466,600),(452,660),(424,708),(398,694),(372,684),(342,684),(314,672),(288,646),(264,606),(246,540)],('z',352,900)),
'hamstrings':('hb',[(214,300),(492,300),(484,420),(462,520),(446,610),(430,680),(406,728),(388,716),(368,660),(342,628),(318,656),(292,706),(272,716),(264,650),(246,570),(226,470)],('w',89)),
'calves':('hb',[(256,800),(290,776),(322,812),(362,780),(402,806),(414,870),(414,940),(402,1004),(376,1056),(346,1100),(318,1120),(286,1100),(252,1056),(230,1000),(222,940),(234,872)],('z',318,1500)),
'glutes':('hb',[(300,92),(372,84),(440,118),(482,178),(490,250),(470,300),(400,322),(310,318),(248,296),(226,236),(248,150)],('w',140)),
}
# Mitte in x, obere Kante, Seite des Ausschnitts: Oberkoerper und Beine im selben Massstab (880 zu 700), Unterarme samt Haenden etwas weiter
TAFEL={'chest':(510,150,880),'shoulders':(510,120,880),'biceps':(510,200,880),'abs':(510,320,880),'forearms':(507,512,1014),'fullBody':(510,200,880),
'back':(510,300,880),'traps':(510,40,880),'lowerBack':(510,460,880),'triceps':(510,190,990),
'quadriceps':(511,240,700),'hamstrings':(510,170,700),'calves':(510,600,700),'glutes':(510,10,700)}
def vorlage(n):
    a=np.array(Image.open(f'{QUELLE}/{n}.png').convert('RGBA')).astype(np.float32)/255
    al=np.clip((a[...,3]-.12)/.84,0,1);l,k=N.label(al>.1);z=N.sum(al>.1,l,range(1,k+1));al=al*np.isin(l,[i+1 for i,v in enumerate(z) if v>3000])
    kern=N.binary_erosion(al>.97,iterations=2,border_value=1);i=N.distance_transform_edt(~kern,return_distances=False,return_indices=True)
    return np.where((al<.97)[...,None],a[...,:3][i[0],i[1]],a[...,:3]),al
def rund(p,schritte=8):
    """geschlossene weiche Linie durch die Punkte (Catmull-Rom), dann stehen keine Ecken im Muskel"""
    p=np.array(p,float);aus=[]
    for i in range(len(p)):
        a,b,c,d=p[i-1],p[i],p[(i+1)%len(p)],p[(i+2)%len(p)]
        for t in np.arange(schritte)/schritte:aus.append(tuple(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)))
    return aus
def fasern(sh,ziel):
    """feine Straenge entlang der Faserrichtung: Rauschen, das nur laengs verwischt ist; Werte um 0, etwa -1 bis 1"""
    y,x=np.mgrid[0:sh[0],0:sh[1]].astype(np.float32)
    if ziel[0]=='z':dx,dy=ziel[1]-x,ziel[2]-y
    else:dx,dy=np.full(sh,math.cos(math.radians(ziel[1])),np.float32),np.full(sh,math.sin(math.radians(ziel[1])),np.float32)
    d=np.maximum(np.hypot(dx,dy),1);dx,dy=dx/d,dy/d;r=np.random.default_rng(7);aus=0
    for s,g in((1.5,.75),(3.,.25)):
        q=G(r.standard_normal(sh),s);q/=q.std();su=q.copy();n=1
        for v in(1,-1):
            px,py=x.copy(),y.copy()
            for _ in range(26):
                f=lambda a:N.map_coordinates(a,[py,px],order=1,mode='nearest')
                ux,uy=f(dx),f(dy);px=px+v*2.5*ux;py=py+v*2.5*uy;su+=f(q);n+=1
        su/=su.std();aus=aus+g*su
    return np.tanh(aus*.8)
def einfaerben(rgb,al,k,dark_mode,kraft=1.):
    bild,p,ziel=MUSKEL[k];achse=KOERPER[bild][1];sh=al.shape;stoff=k=='glutes'
    halb=poly(sh,[rund(p)],.6);w=G(N.binary_erosion(halb>.5,iterations=5),20. if stoff else 8.);f=fasern(sh,ziel)*(.45 if stoff else 1)
    sp=lambda a:N.map_coordinates(a,np.stack([np.mgrid[0:sh[0],0:sh[1]][0],2*achse-np.mgrid[0:sh[0],0:sh[1]][1]]).astype(np.float32),order=1,mode='constant')
    m=w>sp(w);f=np.where(m,f,sp(f));w=np.maximum(w,sp(w))
    haut=N.binary_opening((rgb[...,0]-rgb[...,2])>.03,iterations=2)
    if not stoff:w=w*G(haut,1.1)             # die Hose liegt ueber dem Muskel
    y=np.arange(sh[0],dtype=np.float32)[:,None]
    if k=='forearms':w=w*st((y-745-.35*np.abs(np.arange(sh[1])-np.where(np.arange(sh[1])<achse,115,2*achse-115)))/120)
    if k=='calves':w=w*st((1120-y)/130)*st((y-775)/80)
    L=lum(rgb);L=G(L,3) if stoff else L;t=L/((L*w).sum()/w.sum())
    t=np.clip(t,.35,1.7)**(.38 if stoff else 1.3)            # Licht und Schatten des Koerpers bleiben, vom Stoff nur die grossen Falten
    v=(.80 if dark_mode else .76)*t*(1+.13*f);v=np.clip(v,0,.97)
    farbe=blue(v,.70-.10*np.clip(f,0,1)-.10*np.clip(t-1,0,.6));w=(w*al*kraft*(.90+.05*f))[...,None]
    return rgb*(1-w)+farbe*w
def muskel(n,dark_mode):
    k=n[7:];teile=('shoulders','biceps','abs','chest') if k=='fullBody' else (k,)
    rgb,al=vorlage('setfolio-koerper-'+KOERPER[MUSKEL[teile[0]][0]][0]);roh=rgb
    for t in teile:rgb=einfaerben(rgb,al,t,dark_mode)
    if dark_mode:   # dunkle Hose hebt sich vom dunklen Grund ab wie bei den Figuren
        h=N.binary_opening((G(roh[...,2]-roh[...,0],2)>.02)&(G(roh.max(-1),2)<.46)|(G(roh.max(-1),2)<.10)&(al>.5),iterations=2);l,m=N.label(h);z=N.sum(h,l,range(1,m+1))
        h=N.binary_closing(np.isin(l,[i+1 for i,q in enumerate(z) if q>2500]),iterations=5);L=lum(roh);frei=np.clip(1-np.abs(rgb-roh).max(-1)/.25,0,1)
        rgb=cool(rgb,lift(L),np.clip(G(h,1.2),0,1)*(frei if k=='glutes' else 1),(.86,1.,1.22),0)
    x,y,seite=TAFEL[k];x-=seite/2;pre=np.dstack([rgb*al[...,None],al]);box=(max(x,0),y,max(x,0)+seite,y+seite)
    ch=[np.array(Image.fromarray(pre[...,i].astype(np.float32),'F').resize((420,420),Image.LANCZOS,box=box)) for i in range(4)]
    a=np.clip(ch[3],0,1);c=np.clip(np.dstack(ch[:3])/np.maximum(a,1e-3)[...,None],0,1);a[a<.012]=0;c[a==0]=0
    return Image.fromarray((np.dstack([c,a])*255+.5).astype('uint8'),'RGBA')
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
def build(n,dark_mode):
    if n.startswith('muscle-'):return muskel(n,dark_mode)
    rgb,al=paint(n,dark_mode);x,y,b,h,*size=RAHMEN[n]
    pad=160;P=lambda a:np.pad(a,((pad,pad),(pad,pad))+((0,0),)*(a.ndim-2),mode='constant')
    pr=np.pad(rgb,((pad,pad),(pad,pad),(0,0)),mode='edge');pa=P(al)
    B=y+pad+h;s=shadow(pa,dark_mode,h if 'stand' in n else (b if b>h*1.6 else h)/1.15,h)
    s=s*np.clip((B-1-np.arange(pa.shape[0])[:,None])/(.022*min(b,h)+3),0,1);a=pa+(1-pa)*s;pr=np.where(a[...,None]>1e-4,pr*(pa/np.maximum(a,1e-4))[...,None]+np.array([.05,.06,.09])*(1-pa/np.maximum(a,1e-4))[...,None],pr);pa=a
    pre=np.dstack([pr*pa[...,None],pa]);box=(x+pad,y+pad,x+pad+b,y+pad+h)
    ch=[np.array(Image.fromarray(pre[...,i].astype(np.float32),'F').resize(size,Image.LANCZOS,box=box)) for i in range(4)]
    a=np.clip(ch[3],0,1);c=np.clip(np.dstack(ch[:3])/np.maximum(a,1e-3)[...,None],0,1);a[a<.012]=0;c[a==0]=0
    im=Image.fromarray((np.dstack([c,a])*255+.5).astype('uint8'),'RGBA');return im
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
    with ProcessPoolExecutor(8) as p:list(p.map(go,sys.argv[3:] or [*RAHMEN,*('muscle-'+k for k in TAFEL)]))
