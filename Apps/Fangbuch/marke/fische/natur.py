"""Naturkundliche Fischzeichnungen, elf Arten in einer Handschrift. Die Arten stehen in `arten.py`.
Aufbau je Art (`ARTEN`): Umriss, Kopf, Flossen mit Strahlenzahl, Schuppenzahl, Farben vom Rücken zum Bauch und Zeichnung der Art.
Das Verhältnis Höhe zu Länge bleibt fest (`mass`), denn die Fische liegen in der App maßstäblich am Lineal."""
from maler import *
TUSCHE=np.array([.17,.14,.11])
def glatt(p,n=400,dicht=True):
    """Kurve durch Punkte ohne Überschwingen, Ecken bleiben Ecken."""
    p=np.array(p,float); t=np.r_[0,np.cumsum(np.hypot(*np.diff(p,axis=0).T))]; t/=t[-1]; q=np.linspace(0,1,n)
    return np.c_[PchipInterpolator(t,p[:,0])(q),PchipInterpolator(t,p[:,1])(q)]
def leiter(x,stufen):
    ks=[k for k,_ in stufen]; cs=np.array([hx(c) for _,c in stufen]); return np.stack([np.interp(x,ks,cs[:,i]) for i in range(3)],-1)
class Blatt(Bild):
    def linien(s,liste):
        """liste: (punkte, breite0, breite1, staerke 0..1). Weiche Tuschelinie, an den Enden auslaufend."""
        im=Image.new('L',(s.W*2,s.H*2)); d=ImageDraw.Draw(im)
        for p,w0,w1,k in liste:
            q=[(x*2,y*2) for x,y in s.px(p)]; n=len(q)
            for i in range(n-1):
                w=(w0+(w1-w0)*i/max(n-1,1))*S*2; f=int(255*k)
                d.line([q[i],q[i+1]],fill=f,width=max(1,int(round(w))))
                if w>3: d.ellipse([q[i][0]-w/2,q[i][1]-w/2,q[i][0]+w/2,q[i][1]+w/2],fill=f)
        return np.array(im.reduce(2))/255.
    def glieder(s,basis,rand,farben,n,stachel=0,bieg=.03,deck=(.96,.74),flecken=None,seed=1,strahl=.62,ast=True,vorn=.0,saum=.35,rau=1.,tief=.7):
        """Flosse: durchscheinende Haut und einzeln gezogene Strahlen, die sich nach aussen teilen und feine Glieder haben."""
        r=np.random.default_rng(seed); NU,NT=2400,1200; u=np.linspace(0,1,NU); t=np.linspace(0,1,NT); A0=glatt(basis,NU); O=glatt(rand,NU); d=O-A0; A0=A0-d/np.maximum(np.hypot(*d.T)[:,None],1e-6)*tief
        kn=np.linspace(0,1,n+1); kn[1:-1]+=r.uniform(-.10,.10,n-1)/n; ph=np.interp(u,kn,np.arange(n+1)); f=ph%1
        zack=np.interp(ph,np.linspace(0,n,n*5+1),r.uniform(0,.012*rau,n*5+1))
        ein=stachel*np.clip(1-(1-f)**3,0,1)*(1-ss(.92,1.,f)) if stachel else .014*np.sin(f*np.pi)+zack
        O=O+(A0-O)*ein[:,None]; d=O-A0; L=np.hypot(*d.T)[:,None]; q=np.c_[-d[:,1],d[:,0]]/np.maximum(L,1e-6)
        ort=lambda i,T: A0[i]+d[i]*T[:,None]+q[i]*(L[i]*bieg*np.sin(np.pi*T))[:,None]
        P=A0[None]+d[None]*t[:,None,None]+q[None]*L[None]*(bieg*np.sin(np.pi*t))[:,None,None]
        ix=((P[...,0]+PAD)*S).astype(int).ravel(); iy=(P[...,1]*S).astype(int).ravel(); ok=(ix>=0)&(ix<s.W)&(iy>=0)&(iy<s.H); id=iy[ok]*s.W+ix[ok]; N=s.W*s.H
        w=np.bincount(id,minlength=N).astype(float).reshape(s.H,s.W)
        def karte(a):
            m=np.bincount(id,np.broadcast_to(a,(NT,NU)).ravel()[ok],N).reshape(s.H,s.W); g=G((w>0).astype(float),1.2); m=np.where(w>0,m/np.maximum(w,1),0)
            return np.where(w>0,m,G(m,1.2)/np.maximum(g,1e-3)),g
        T,g=karte(t[:,None]); F,_=karte(ph[None]); m=np.where((w>0)|(g>.5),1.,0); m=G(m,.8)
        n1=s.rausch(.5,.5); n2=s.rausch(1.5,1.5); col=leiter(np.clip(T+.05*n2,0,1),farben)*(1+.05*n1+.05*n2)[...,None]
        fr=F%1; col=col*(1+.10*(fr-.5))[...,None]
        if flecken: col=flecken(col,T,F,r)
        al=deck[0]+(deck[1]-deck[0])*ss(.1,1,T)
        dun,hel,quer=[],[],[]
        for i in range(n+1):
            iu=min(int(kn[i]*(NU-1)),NU-1); lang=float(L[iu,0]); du=int(NU/n)
            if stachel:
                T_=np.linspace(0,.995,40); p=ort(iu,T_); dun.append((p,.26,.07,1.)); hel.append((p+[.05,0],.08,.03,.9)); continue
            if lang<.8: continue
            dick=np.clip(lang/11,.6,1.25); T1=np.linspace(0,.42,16); stamm=ort(iu,T1); dun.append((stamm,.19*dick,.14*dick,1.)); hel.append((stamm+[.07,-.02],.07,.05,.8))
            for v1 in ((-1,1) if ast else (0,)):
                T2=np.linspace(.42,.74 if ast else .97,14); ii=np.clip((iu+v1*du*.25*ss(.36,.86,T2)).astype(int),0,NU-1); p=np.array([ort(k,np.array([x]))[0] for k,x in zip(ii,T2)]); dun.append((p,.115*dick,.085*dick,.92))
                if ast:
                    for v2 in (-1,1):
                        T3=np.linspace(.74,r.uniform(.95,.995),10); jj=np.clip((iu+v1*du*.25*ss(.36,.86,T3)+v2*du*.115*ss(.72,1,T3)).astype(int),0,NU-1); p=np.array([ort(k,np.array([x]))[0] for k,x in zip(jj,T3)]); dun.append((p,.08*dick,.05,.75))
            for x in np.arange(.22,.96,.42/lang):   # Glieder
                k=np.clip(iu,0,NU-1); a=ort(k,np.array([x]))[0]; b=q[iu]*(.05+.10*x); quer.append((np.array([a-b,a+b]),.035,.035,.8))
        D=G(s.linien(dun),.55); Hh=G(s.linien(hel),.5); Q=G(s.linien(quer),.4)*(1-.3*T)
        rc=np.clip(col*.44,0,1); col=mix(col,rc,D*strahl); col=mix(col,np.minimum(col*1.25+.05,1),Hh*.45); col=mix(col,np.minimum(col*1.5+.05,1),Q*D*.35)
        al=al+(1-al)*D*.85
        rl=[(O[::12],.09,.07,.8)]; R=G(s.linien(rl),.7); col=mix(col,col*.6,R*saum); al=al*(1-ss(.985,1,T)*.15)
        col=col*(1-.30*np.exp(-(T/.10)))[...,None]
        s.ueber(np.clip(col,0,1),al*m); return al*m
    def striche(s,maske,richt,n,lang,breit,seed):
        """Feine Farbstiftstriche entlang des Koerpers, hell und dunkel getrennt."""
        r=np.random.default_rng(seed); out=[]
        for _ in range(2):
            im=Image.new('L',(s.W,s.H)); d=ImageDraw.Draw(im); xs=r.uniform(0,90,n); vs=r.uniform(.0,1,n)
            for x,v in zip(xs,vs):
                l=r.uniform(*lang); X=np.linspace(x,x+l,5); Y=richt(X,v+r.uniform(-.01,.01)); d.line(s.px(np.c_[X,Y]),fill=int(r.uniform(70,255)),width=max(1,int(breit*S*r.uniform(.6,1.4))))
            out.append(G(np.array(im)/255.,.6)*maske)
        return out
def auge2(B,cx,cy,r,iris,ring,pup=.46):
    d=np.hypot((B.XX-cx)/1.05,B.YY-cy); ang=np.arctan2(B.YY-cy,B.XX-cx); n=B.rausch(.12,.12)
    B.rgb*=(1-.50*np.exp(-((d-r*1.05)/(r*.13))**2)*(1-.3*np.sin(ang)))[...,None]
    B.rgb*=(1-.16*np.exp(-((d-r*1.45)/(r*.22))**2)*np.clip(.4-np.sin(ang),0,1.4))[...,None]
    c=hx(iris)[None,None]*(.80+.10*np.sin(ang*31+2*np.sin(ang*7))+.10*n)[...,None]*(.70+.45*ss(pup*r,r*.85,d))[...,None]
    c=c*(1-.55*ss(.05*r,-r*.95,B.YY-cy))[...,None]; c=mix(c,hx(ring)[None,None],np.exp(-((d-pup*r*1.10)/(r*.07))**2)*.95)
    p=1-ss(pup*r-.045,pup*r+.045,np.hypot((B.XX-cx+.10*r)/1.14,B.YY-cy)); c=mix(c,np.array([.035,.04,.05]),p)
    g=np.exp(-(((B.XX-cx+r*.30)/(r*.17))**2+((B.YY-cy+r*.34)/(r*.12))**2)); c=np.clip(c+g[...,None]*.9,0,1)
    g=np.exp(-(((B.XX-cx-r*.10)/(r*.36))**2+((B.YY-cy-r*.50)/(r*.12))**2)); c=np.clip(c+g[...,None]*.12,0,1)
    B.rgb=mix(B.rgb,c,1-ss(r-.05,r+.03,d))
def relief(h,k): gy,gx=np.gradient(h); return np.clip(k*(gx*.40+gy*.95)*S,-.5,.5)
def fleck(B,x,y,a,b,w,n,hart=.12):
    """weicher, leicht unregelmaessiger Fleck als Ausschnitt"""
    R=max(a,b)*1.9; i0,i1=max(int((x+PAD-R)*S),0),int((x+PAD+R)*S); j0,j1=max(int((y-R)*S),0),int((y+R)*S)
    dx=B.XX[j0:j1,i0:i1]-x; dy=B.YY[j0:j1,i0:i1]-y; q=np.hypot((dx*np.cos(w)+dy*np.sin(w))/a,(dy*np.cos(w)-dx*np.sin(w))/b)*(1+.15*n[j0:j1,i0:i1])
    return (slice(j0,j1),slice(i0,i1)),1-ss(1-hart*1.5,1+hart,q),np.exp(-((q-1.38)/.24)**2)
def zeichne(A):
    H=A['hoch']; B=Blatt(H,A.get('seed',5)); oy=A['oy']; V=lambda p:[(x,y+oy) for x,y in p]; A['V']=V
    top,bot=V(A['top']),V(A['bot'])
    ta=PchipInterpolator(*np.array(top,float).T); ba=PchipInterpolator(*np.array(bot,float).T); ende=A.get('ende',88)
    xc=np.clip(B.X,0,top[-1][0]); r0=np.random.default_rng(77)
    rn=A.get('schnauze',1.5); mi=(ta(0)+ba(0))/2; bg=np.sqrt(np.clip(1-((rn-np.clip(xc,0,rn))/rn)**2,0,1))
    T,U=ta(xc),ba(xc); T=np.where(xc<rn,mi+(T-mi)*(.15+.85*bg),T); U=np.where(xc<rn,mi+(U-mi)*(.15+.85*bg),U); h=np.maximum(U-T,1e-3); XX,YY=B.XX,B.YY; v=(YY-T[None])/h[None]; vc=np.clip(v,.001,.999)
    richt=lambda X,w: ta(np.clip(X,0,top[-1][0]))+w*(ba(np.clip(X,0,top[-1][0]))-ta(np.clip(X,0,top[-1][0])))
    for F in A['flossen']:
        F=dict(F); F['basis']=V(F['basis']); F['rand']=V(F['rand']); B.glieder(**F)
    n1=B.rausch(1.4,3.4); n2=B.rausch(.22,.30); n3=B.rausch(.55,.9); n4=B.rausch(2.6,6.)
    kante=V(A['kopf']); kp=glatt(kante,300); kopf=B.sd(list(map(tuple,kp))+[(-3,H-1),(-3,1)]); rumpf=1-ss(-.25,.25,kopf)
    nackt=A.get('nackt',False)
    # Schuppen, Raster leicht verzogen, damit keine Tapete entsteht
    ph=np.arcsin(np.clip(2*vc-1,-1,1)); ls=A['laengs']; gr=np.interp(B.X,[0,25,60,86,100],[1.12,1.12,1.0,.70,.66])*(ende-22)/ls; so=np.cumsum(1/gr)/S
    d,p,ci,ki=schuppen(B,so[None]+.16*n4+.03*n1,ph/np.pi*A['quer']+.12*n4,kurs=.5,tief=.58)
    z=zufall(ci,ki); z2=zufall(ci,ki,3); an=0 if nackt else 1
    q=vc+(z-.5)*.045*an*rumpf+.020*n1+.012*n3; col=leiter(q,A['farbe'])
    A.update(B=B,v=vc,z=z,z2=z2,n1=n1,n2=n2,n3=n3,n4=n4,rumpf=rumpf,richt=richt,T_=T,h_=h,kopfd=kopf,ci=ci,ki=ki)
    for (x,y,a,b,f,k) in A.get('hauch',[]):    # Farbhauch, wie lasierend aufgetragen
        col=mix(col,hx(f)[None,None],k*np.exp(-(((XX-x)/a)**2+((YY-oy-y)/b)**2))*(1+.25*n3))
    if 'muster' in A: col=A['muster'](A,col)
    # Schuppenbild
    mk=A.get('tiefe',1.); sichtbar=rumpf*an*mk*ss(.0,.10,vc)*(1-.72*ss(.70,.97,vc))*np.clip(.85+.30*n1,.35,1.25)
    kl=A.get('kante',.05); bogen=np.exp(-(d/kl)**2); tasche=np.exp(-(np.clip(p,0,9)/.17)**1.6); mitte=np.exp(-((d-.20)/.11)**2)
    ton=1+sichtbar*(.13*(z-.5)-.30*bogen+.12*mitte-.28*tasche+.03*np.sin(d*70+z*6)*A.get('riefen',0))
    col=col*ton[...,None]
    # ruhiges Licht von oben: matt, Glanz bricht an den Schuppen
    li=np.interp(vc,[0,.06,.22,.45,.70,.88,1],[.66,.86,1.08,1.05,1.0,.94,.76])
    glz=np.exp(-((vc-.20)/.085)**2)*A.get('glanz',.12)*(1+.35*n1)*((.45+1.1*z2*(1-tasche)) if not nackt else 1.1)
    gl2=np.exp(-((vc-.52)/.16)**2)*A.get('schimmer',.0)*(z2>.55)*(1-tasche)*z2
    col=col*li[...,None]+((glz+gl2)*rumpf)[...,None]*np.array([1.,.99,.93])
    # Seitenlinie: Porenstriche
    if 'linie' in A:
        lx,lv=A['linie']; vl=np.interp(B.X,lx,lv); sl=np.exp(-((v-vl[None])*h[None]/.10)**2); por=.35+.65*(np.sin(so[None]*2*np.pi/ .5)>-.1); nach=ss(lx[0],lx[0]+2,XX)*(1-ss(lx[-1]-3,lx[-1],XX))
        col=col*(1-A.get('lk',.5)*sl*por*rumpf*nach)[...,None]; s2=np.exp(-((v-vl[None])*h[None]-.18)**2/.012); col=col+(s2*.07*rumpf*nach)[...,None]
    # Kopf: Platten als sanftes Relief
    Hh=.50*ss(-.05,1.1,kopf)
    ek=A['auge']; mitx,mity=ek[0]+1.0,(ek[1]+A['maul'][-1][1])/2+oy
    vd=A.get('vordeckel') ; vdp=glatt(V(vd),200) if vd else np.c_[mitx+(kp[:,0]-mitx)*.66,mity+(kp[:,1]-mity)*.72]
    kd=B.sd(list(map(tuple,vdp))+[(mitx-3,mity+4),(mitx-3,mity-3)]); Hh+=.24*ss(-.1,.9,kd)*A.get('vk',1)*ss(mitx-2.5,mitx+2.5,XX)
    maul=glatt(V(A['maul']),160)
    if 'ober' in A:
        ob=B.sd(V(A['ober'])); Hh+=.22*ss(-.05,.45,ob)
    for l in A.get('wulst',[]): Hh+=l[3]*G(B.strich(V(l[0]),l[1],l[2]),4)
    weg=1-.75*ss(.80,.95,vc); rl=relief(G(Hh,2.),.80)*weg; ao=G(np.clip(G(Hh,13)-Hh,0,1),2)*.85*weg
    k=col*(1+.030*n2+.035*n3)[...,None]*(1+rl-ao)[...,None]
    w=np.arctan2(YY-mity+1,XX-mitx-3); rad=np.hypot(YY-mity,XX-mitx-3); k=k*(1+A.get('strahlen',.035)*np.sin(w*41+n3)*ss(2,5,rad)*ss(.3,1.2,kopf)*(1-ss(-.5,0,kd)))[...,None]
    # Tupfen des Stechers auf Kopf und Ruecken
    pk=(B.rng.random((B.H//3+1,B.W//3+1))>.93).astype(float); pk=G(np.repeat(np.repeat(pk,3,0),3,1)[:B.H,:B.W],1.1); k=k*(1-.30*pk*np.clip(1.25-1.5*vc,0,1))[...,None]
    k=k+(np.exp(-(((XX-A['kopf'][len(A['kopf'])//2][0]+4.2)/2.2)**2+((YY-mity+1.2)/1.7)**2))*.10*A.get('kopfglanz',1))[...,None]
    c2=mix(col*(1-.42*weg*np.exp(-(np.clip(-kopf,0,9)/.55)**1.3))[...,None],k,ss(-.05,.05,kopf))
    # Farbstift
    dk,hl=B.striche(np.ones_like(v),richt,5200,(.5,2.4),.055,3); c2=c2*(1-.17*dk)[...,None]; c2=mix(c2,np.minimum(c2*1.16+.03,1),hl*.55)
    schatten=B.striche(np.ones_like(v),richt,3800,(.6,2.6),.06,9)[0]*(ss(.80,.98,vc)+ss(.12,.0,vc)*.7); c2=c2*(1-.36*schatten)[...,None]
    if 'endton' in A: c2=mix(c2,hx(A['endton'])[None,None]*(1+.06*n3)[...,None],.75*ss(ende-13,ende-3,XX))
    # Deckung
    al=np.clip((YY-T[None])*S+.5,0,1)*np.clip((U[None]-YY)*S+.5,0,1)*(XX>=0)
    al=np.where(XX<rn,G(al,(1.2,1.2)),al)
    ew=ende-1.2+1.2*np.cos((vc-.5)*np.pi)+(z-.5)*.7*an; tl=A.get('auslauf',3.4)
    if 'schluss' in A: al*=XX<A['schluss']
    if tl: al*=1-ss(ew-tl,ew+.2,XX)
    xi=(B.X>0)&(B.X<ende-3); um=list(zip(B.X[xi],T[xi]))+list(zip(B.X[xi],U[xi]))[::-1]
    B.rgb*=(1-.30*np.exp(-np.clip(-B.sd(um),0,9)/.7))[...,None]
    B.ueber(np.clip(c2,0,1),al)
    if 'davor' in A: A['davor'](A)
    # Tusche: Umriss mit wechselndem Druck, Kiemendeckel, Maul
    X=np.linspace(0.02,ende-4,700); druck=.5+.5*np.sin(X*.33+1)*np.sin(X*.11)
    L=[]
    for kurv,dick in ((T,.10),(U,.13)):
        pts=np.c_[X,np.interp(X,B.X,kurv)]
        for i in range(0,len(X)-2): L.append((pts[i:i+2],dick*(.75+.6*druck[i]),dick*(.75+.6*druck[i]),.55+.4*druck[i]))
    L.append((kp[20:-25],.10,.20,.85)); L.append((vdp[45:-30],.06,.11,.55)); L.append((maul,.20,.09,1.))
    if 'ober' in A: L.append((glatt(V(A['ober']),120)[:-20],.06,.09,.5))
    for l in A.get('tusche',[]): L.append((glatt(V(l[0]),80),l[1],l[2],l[3]))
    tu=G(B.linien(L),.8); B.rgb=mix(B.rgb,TUSCHE[None,None],tu*.80*(B.a>.05))
    ma=G(B.strich([tuple(x) for x in maul],.42,.12),3.); B.rgb*=(1-.35*ma)[...,None]
    for (x,y,r_) in A.get('nase',[]):
        m=np.exp(-(((XX-x)/r_/1.4)**2+((YY-oy-y)/r_)**2)); B.rgb*=(1-.75*m)[...,None]
    e=ek; auge2(B,e[0],e[1]+oy,e[2],e[3],e[4],e[5] if len(e)>5 else .46)
    for F in A.get('vorn',[]):
        F=dict(F); F['basis']=V(F['basis']); F['rand']=V(F['rand']); vor_rgb,vor_a=B.rgb.copy(),B.a.copy(); m=B.glieder(**F)
        sch=G(np.roll(m,(20,7),(0,1)),8); vor_rgb*=(1-.30*sch*(vor_a>.5))[...,None]; a=m; B.rgb,neu=vor_rgb,B.rgb
        B.rgb=np.where(m[...,None]>.02,neu*1.0,B.rgb)
        x,y=np.mean(F['basis'],0); B.rgb*=(1-.30*np.exp(-(((XX-x)/.5)**2+((YY-y)/1.6)**2)))[...,None]
    for l in A.get('barteln',[]):
        b=G(B.strich(V(l[0]),l[1],l[2],1400),1.); gy=np.gradient(G(b,2),axis=0); s_=G(np.roll(b,(8,5),(0,1)),5); B.rgb*=(1-.30*s_*(B.a>.5))[...,None]; B.ueber(np.clip(hx(l[3])[None,None]*(1-2.6*gy)[...,None],0,1),b)
    return B
def fertig(B,datei,breite,mass):
    """Zuschnitt auf Maul und Schwanzende, Höhe genau im festen Verhältnis."""
    a=np.dstack([B.rgb*B.a[...,None],B.a]); ys,xs=np.where(B.a>.03); x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1; a=a[y0:y1,x0:x1]; roh=a.shape[0]/a.shape[1]; h=round(breite*mass)
    ch=[np.array(Image.fromarray(a[...,i].astype('f4')).resize((breite,h),Image.LANCZOS)) for i in range(4)]; al=np.clip(ch[3],0,1); rgb=np.clip(np.stack(ch[:3],-1)/np.maximum(al,1e-3)[...,None],0,1)
    un=np.stack([G(rgb[...,i],1.1) for i in range(3)],-1); rgb=np.clip(rgb+(rgb-un)*.45*(al>.9)[...,None],0,1)
    im=(np.dstack([rgb,al])*255+.5).astype('u1'); im[al<.004]=0; Image.fromarray(im,'RGBA').save(datei,optimize=True); print(datei,im.shape,'roh %.4f soll %.4f'%(roh,mass))
