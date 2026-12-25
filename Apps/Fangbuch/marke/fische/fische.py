"""Zeichnet Barsch, Karpfen, Forelle und Hecht. Aufruf in diesem Ordner: python3 fische.py. Die Bilder liegen danach hier."""
from maler import *
def grund(B,top,bot,ende,schub=0):
    tp=PchipInterpolator(*np.array(top,float).T); bt=PchipInterpolator(*np.array(bot,float).T); xc=np.clip(B.X,0,top[-1][0])
    T,U=tp(xc),bt(xc); return T,U
def auge(B,cx,cy,r,iris,ring,pup=.46):
    d=np.hypot((B.XX-cx)/1.04,B.YY-cy); ang=np.arctan2(B.YY-cy,B.XX-cx)
    # Augenhoehle
    B.rgb*= (1-.42*np.exp(-((d-r*1.08)/(r*.16))**2)*(1-.35*np.sin(ang)))[...,None]
    B.rgb=mix(B.rgb,np.minimum(B.rgb*1.35+.06,1),np.exp(-((d-r*1.34)/(r*.12))**2)*.45*np.clip(np.sin(ang)+.5,0,1))
    f=.86+.14*np.sin(ang*23+3*np.sin(ang*5)); c=hx(iris)[None,None]*(f*(.62+.5*ss(pup*r,r*.9,d)))[...,None]
    c=mix(c,hx(ring)[None,None],np.exp(-((d-pup*r*1.12)/(r*.09))**2)*.9)
    c=c*(1-.55*ss(-.1,-r*.9,B.YY-cy))[...,None]            # Schatten vom oberen Lidrand
    p=1-ss(pup*r-.05,pup*r+.05,np.hypot((B.XX-cx+.05*r)/1.12,B.YY-cy)); c=mix(c,np.array([.03,.035,.04]),p)
    g=np.exp(-(((B.XX-cx+r*.30)/(r*.20))**2+((B.YY-cy+r*.36)/(r*.15))**2)); c=np.clip(c+g[...,None]*.95,0,1)
    g2=np.exp(-(((B.XX-cx-r*.32)/(r*.26))**2+((B.YY-cy-r*.42)/(r*.10))**2)); c=np.clip(c+g2[...,None]*.13,0,1)
    m=1-ss(r-.05,r+.04,d); B.rgb=mix(B.rgb,c,m)
def relief(h,k):  # Licht von links oben
    gy,gx=np.gradient(h); return np.clip(k*(gx*.45+gy*.9)*S,-.6,.6)
def licht(v,spec=.16):
    ph=np.arcsin(np.clip(2*v-1,-1,1)); L=np.clip(.80*np.cos(ph)-.60*np.sin(ph),0,1)
    l=.50+.62*L+.10*np.clip(np.sin(ph)-.55,0,1)*2
    sp=np.exp(-((ph+.62)/.20)**2)*spec; rand=1-.42*ss(.90,1.0,np.abs(2*v-1))
    return l*rand,sp,ph
def barsch():
    B=Bild(56,5); oy=6.
    top=[(0,22.9),(1.2,21.3),(3.4,19.8),(7,18.0),(11,16.4),(15,14.6),(19,12.5),(24,10.9),(31,10.2),(40,10.4),(50,11.6),(60,13.7),(70,16.4),(78,18.1),(84,18.7),(90,18.4)]
    bot=[(0,24.3),(1.0,25.6),(3.5,27.2),(8,29.4),(13,31.4),(19,33.6),(26,35.4),(34,36.2),(43,35.8),(53,33.9),(62,31.2),(70,28.6),(78,26.8),(84,26.3),(90,26.6)]
    top=[(x,y+oy) for x,y in top]; bot=[(x,y+oy) for x,y in bot]
    v_=lambda p:[(x,y+oy) for x,y in p]
    rot=[(0,'#8F7B4C'),(.18,'#B9653F'),(.55,'#C2553A'),(1,'#CC7354')]
    def rfl(col,T,ph,f,r):   # dunkler Fleck am Ende der ersten Rueckenflosse
        m=np.exp(-((ph-11.6)/1.5)**2-((T-.52)/.30)**2)*.85+np.exp(-((T-.30)/.10)**2)*.22*(.5+.5*np.sin(ph*6.28))
        return mix(col,hx('#1E2622')[None,None],np.clip(m,0,.9))
    S1=B.flosse(v_([(24,12.2),(36,11.4),(47,12.4),(56.5,14.0)]),v_([(23.4,5.0),(27.0,-.6),(32,-2.4),(38,-1.6),(44.5,1.4),(51,6.0),(55.6,9.6),(58,13.0)]),[(0,'#5F6A4C'),(.4,'#87907A'),(1,'#A4AA97')],13,stachel=.30,bieg=.03,deck=(1,.86),strahl=.30,glanz=.2,flecken=rfl)
    S2=B.flosse(v_([(58.6,14.6),(66,16.2),(74.5,18.6)]),v_([(59.6,6.6),(62.6,4.8),(66.2,6.0),(71,9.6),(75.2,13.2),(77.6,17.2)]),[(0,'#6C7447'),(.5,'#9A9A62'),(1,'#B2AD7E')],14,bieg=.05,strahl=.26)
    AF=B.flosse(v_([(62.6,30.2),(67,28.8),(72.6,27.2)]),v_([(64.6,38.4),(67.6,40.4),(71.4,38.6),(74.4,34.6),(75.8,29.4)]),rot,10,bieg=-.05,strahl=.26)
    BF=B.flosse(v_([(27.0,34.6),(30.2,35.2),(32.6,35.2)]),v_([(30.4,43.8),(33.4,46.2),(36.6,45.2),(38.4,41.6),(38.4,38.6)]),rot,7,bieg=-.05,strahl=.28)
    CF=B.flosse(v_([(82,20.0),(81.6,20.8),(82,22.5),(81.6,24.4),(82,25.0)]),v_([(96.6,13.2),(100,11.6),(99.0,15.4),(97.4,19.2),(96.5,22.6),(97.4,26.2),(98.8,29.8),(99.4,33.4),(96.2,31.6)]),[(0,'#8E8450'),(.24,'#94784A'),(.55,'#BB5A3D'),(1,'#C7664A')],19,strahl=.26)
    for F in (S1,S2,AF,BF,CF): B.ueber(*F)
    T,U=grund(B,top,bot,0); h=U-T; v=(B.YY-T[None])/h[None]; XX=B.XX; vc=np.clip(v,0.001,.999)
    li,sp,ph=licht(vc,.20)
    # Schuppen
    x=B.X; gr=np.interp(x,[0,24,60,88,100],[1.05,1.05,1.0,.72,.72]); so=np.cumsum(1/gr)/S; R=31
    d,p,ci,ki=schuppen(B,np.broadcast_to(so[None],v.shape),ph/np.pi*R)
    z=zufall(ci,ki); z2=zufall(ci,ki,3)
    # Farbe an der Schuppenmitte ablesen: Streifen und Uebergaenge brechen an den Schuppen
    kopf=B.sd(v_([(14.6,11.0),(16.4,15.4),(19.6,17.4),(22.6,18.8),(25.2,20.9),(23.8,22.2),(23.6,24.4),(22.2,27.4),(19.8,30.2),(16.6,33.6),(-3,40),(-3,8)]))
    vm=vc+(z-.5)*.030; n=B.rausch(1.2,3.0); n2=B.rausch(.35,.6)
    c=[hx(q) for q in ('#2C3524','#515D35','#868748','#C5B981','#F0E9D3','#FBF6EA')]
    q=vm+.02*n; col=np.broadcast_to(c[0],v.shape+(3,)); 
    for i,(a,b) in enumerate([(.0,.20),(.16,.44),(.42,.66),(.60,.80),(.80,.96)]): col=mix(col,c[i+1],ss(a,b,q))
    xs=XX+(z2-.5)*.75
    pat=np.zeros_like(v); 
    for bx,w,le,sch in [(26.6,2.1,.60,.8),(35.6,2.6,.72,1.2),(45.4,2.3,.70,-.6),(54.6,2.6,.73,.9),(64.2,2.2,.72,-.4),(73.4,1.9,.70,.5),(82,1.4,.66,.2)]:
        mitte=bx+sch*(vm-.3)*2+.35*n; ww=w*(1.10-.95*vm)*(1+.10*n); b=(1-ss(ww*.55,ww*1.20,np.abs(xs-mitte)))*(1-ss(le-.24,le+.05,vm+.02*n)); pat=np.maximum(pat,b)
    rumpf=ss(-.25,.25,-kopf)*0+ss(-.1,.6,-kopf+0) if False else 1-ss(-.35,.35,kopf)
    col=mix(col,hx('#1B281F'),pat*.80*rumpf)
    # Schuppenbild
    st=rumpf*(.35+.65*ss(.03,.2,vc))*(1-.55*ss(.8,.97,vc))
    kante=np.exp(-(d/.055)**2); schatt=np.exp(-(np.clip(p,0,9)/.14)**2); rund=ss(0,.45,d)
    ton=1+st*(.15*(z-.5)+.13*kante-.34*schatt+.05*(1-rund))
    col=col*ton[...,None]*li[...,None]
    glz=sp*(.55+.9*z2)*(.6+.4*rund); col=col+(glz*rumpf)[...,None]*np.array([1.,1.,.90])
    # Seitenlinie
    vl=np.interp(B.X,[22,30,45,60,75,88],[.30,.265,.29,.36,.44,.5]); sl=np.exp(-((v-vl[None])/.0075)**2)*(.35+.65*(zufall(ci,0)>.35))*rumpf*ss(23,27,XX)*(1-ss(84,88,XX))
    col=col*(1-.38*sl)[...,None]
    # Kopf
    kc=[hx(q) for q in ('#2C3524','#4B5533','#80804A','#BFB481','#EEE6CF','#FAF5E9')]
    k=np.broadcast_to(kc[0],v.shape+(3,)); q=vc+.018*n+.01*n2
    for i,(a,b) in enumerate([(.02,.22),(.18,.42),(.40,.60),(.58,.76),(.78,.95)]): k=mix(k,kc[i+1],ss(a,b,q))
    k=k*(1+.035*n2)[...,None]*li[...,None]
    kd=B.sd(v_([(13.8,14.6),(16.0,17.0),(16.9,20.4),(17.2,24.0),(16.2,27.0),(13.4,28.8),(8,29.4),(4,24),(8,16)]))      # Vorkiemendeckel
    # Hoehen: Deckel ueber Rumpf, Vordeckel ueber Deckel
    H=.55*ss(-.05,.9,kopf)+.42*ss(-.05,.7,kd)
    unter=B.sd(v_([(16.8,33.9),(20.6,29.0),(18.6,29.2),(15.4,31.0),(10.6,31.0),(5,29),(7,34)])); H+=.12*ss(-.2,.9,unter)
    # Wange mit feinen Schuppen
    wa=ss(.4,1.4,kd)*ss(8.4,10.6,XX)*ss(.40,.5,vc)*(1-ss(.74,.84,vc)); dk,pk,ck,kk=schuppen(B,XX/.62,(B.YY+.1*XX)/.72)
    k=k*(1+wa*(.10*(zufall(ck,kk)-.5)-.17*np.exp(-(pk/.16)**2)+.07*np.exp(-(dk/.08)**2)))[...,None]
    op=ss(.3,.9,kopf)*(1-ss(-.4,.1,kd))*ss(.30,.40,vc)*(1-ss(.72,.85,vc)); do,po,co,ko=schuppen(B,XX/.95,(B.YY-.1*XX)/1.0)
    k=k*(1+op*(.10*(zufall(co,ko)-.5)-.17*np.exp(-(po/.16)**2)))[...,None]
    # Zaehnelung am Vordeckel
    strahl=np.exp(-((kd-.25)/.22)**2)*(.5+.5*np.sin(np.arctan2(B.YY-22-oy,XX-9)*95)); k=k*(1-.16*strahl)[...,None]
    # Maul: Spalte, Oberkieferplatte, Unterkiefer
    ok_=B.sd(v_(np.r_[kurve([(0.1,23.0),(2.6,23.3),(5.4,24.4),(8.0,25.5),(9.6,26.4)],60),kurve([(9.6,26.4),(9.5,27.6),(8.4,28.0),(6.6,27.0),(3.6,25.1),(0.1,23.7)],60)]))
    H+=.24*ss(-.05,.55,ok_); k=mix(k,k*.80+hx('#B5AA78')*.17*li[...,None],ss(0,.3,ok_)*.7)
    spalt=B.strich(v_([(0.0,23.9),(2.2,24.7),(4.8,26.1),(7.0,27.4),(8.3,28.2)]),.34,.12); spalt=G(spalt,2.2)
    lippe=B.strich(v_([(0.2,24.7),(2.6,25.7),(5.2,27.3)]),.5,.2); H+=.16*G(lippe,5)
    H+=-.12*ss(0,1.2,-B.sd(v_([(4,20.6),(8,18.6),(13,17.2),(15,14),(8,14),(1,19)])))*(XX<16)*0
    rl=relief(G(H,2.0),.85); ao=G(np.clip(G(H,14)-H,0,1),2)*.95
    kr=np.clip(k*(1+rl-ao)[...,None],0,1); k=kr*(1-.80*spalt)[...,None]
    sk=(np.exp(-((ph+.62)/.22)**2)*.13+np.exp(-(((XX-19.6)/3.2)**2+((B.YY-oy-21.2)/2.0)**2))*.13+np.exp(-(((XX-12.4)/2.2)**2+((B.YY-oy-23.4)/1.6)**2))*.10)
    k=k+sk[...,None]*np.array([1.,1.,.88])
    # Rumpf bekommt den Schatten des Deckels
    col=col*(1-.46*np.exp(-(np.clip(-kopf,0,9)/.55)**1.3)*(1-ss(0,.2,kopf)))[...,None]
    c2=mix(col,k,ss(-.05,.05,kopf)); 
    sporn=G(B.strich(v_([(22.8,20.6),(25.3,21.1)]),.5,.08),1.5); c2=mix(c2,hx('#8C8A58')[None,None],sporn*.75)
    # Deckung: Rumpf laeuft in die Schwanzflosse aus
    al=np.clip((B.YY-T[None])*S+.5,0,1)*np.clip((U[None]-B.YY)*S+.5,0,1)
    r=np.clip(B.X/2.2,0,1); 
    sn=np.hypot((XX-1.45)/1.45,(B.YY-oy-23.6)/2.35); al*=np.where(XX<1.45,1-ss(.985,1.015,sn),1)
    ew=86.6+1.0*np.cos((vc-.5)*np.pi)+(z-.5)*1.0; al*=1-ss(ew-3.4,ew+.2,XX)
    # dunkle Kontur weich, Flossenansatz dunkler
    for F in ():pass
    B.rgb*=(1-.24*np.exp(-np.clip(-(B.sd(list(zip(B.X[(B.X>0)&(B.X<86)],T[(B.X>0)&(B.X<86)]))+list(zip(B.X[(B.X>0)&(B.X<86)],U[(B.X>0)&(B.X<86)]))[::-1])),0,9)/.8))[...,None]
    B.ueber(np.clip(c2,0,1),al)
    for (a,b,r) in [((5.4,20.5),(5.4,20.5),.22),((6.6,19.9),(6.6,19.9),.16)]:
        m=np.exp(-(((XX-a[0])/r/1.3)**2+((B.YY-oy-a[1])/r)**2)); B.rgb*=(1-.72*m)[...,None]
    auge(B,9.4,20.6+oy,1.95,'#D9A23B','#F2D377',.50)
    PF=B.flosse(v_([(24.6,25.6),(25.0,27.6),(24.8,29.6)]),v_([(35.4,24.6),(38.6,26.2),(39.4,28.8),(37.2,31.4),(32.0,32.6)]),[(0,'#B08A50'),(.3,'#D79A55'),(1,'#E3B476')],12,bieg=.04,deck=(.97,.70),strahl=.26)
    sch=G(np.roll(PF[1],(22,8),(0,1)),9); B.rgb*=(1-.30*sch*(B.a>.5))[...,None]
    B.ueber(*PF)
    B.rgb*=(1-.30*np.exp(-(((XX-24.9)/.35)**2+((B.YY-oy-27.6)/2.1)**2)))[...,None]
    return B
def karpfen():
    B=Bild(60,8); oy=7.
    top=[(0,27.1),(.12,26.3),(.5,25.4),(1.3,24.4),(3.0,22.9),(6,20.7),(10,18.1),(15,14.8),(20,11.7),(26,9.0),(32,7.4),(39,6.9),(47,7.6),(56,9.8),(66,13.2),(75,16.4),(82,18.0),(90,18.0)]
    bot=[(0,27.4),(.12,28.2),(.5,29.0),(1.4,29.8),(3.6,30.7),(8,32.4),(14,35.0),(21,37.3),(29,38.8),(37,39.2),(46,38.2),(56,35.6),(65,32.2),(74,29.0),(82,27.4),(90,27.6)]
    v_=lambda p:[(x,y+oy) for x,y in p]; top=v_(top); bot=v_(bot)
    fb=[(0,'#5E4D2A'),(.4,'#766239'),(1,'#8E794E')]; fr=[(0,'#83683A'),(.35,'#9E6F42'),(1,'#B08259')]
    RF=B.flosse(v_([(36.2,8.4),(47,9.2),(58,12.0),(71.6,16.8)]),v_([(37.8,.4),(40.6,-3.2),(43.8,-2.6),(48.4,1.4),(55,4.2),(63,7.6),(70,10.6),(73.6,13.2),(74.4,16.4)]),fb,22,bieg=.05,strahl=.30,deck=(1,.88))
    AF=B.flosse(v_([(65.6,31.0),(69,29.8),(73.4,28.2)]),v_([(68.6,39.2),(71.6,41.2),(74.8,39.0),(76.8,35.0),(77.0,30.4)]),fr,8,bieg=-.05,strahl=.28)
    BF=B.flosse(v_([(38.4,37.8),(41.6,38.0),(44.6,37.2)]),v_([(42.2,46.2),(45.4,48.2),(48.6,46.6),(50.2,43.0),(49.8,39.8)]),fr,9,bieg=-.05,strahl=.28)
    CF=B.flosse(v_([(81,19.4),(80.4,20.2),(81,22.8),(80.4,25.4),(81,26.0)]),v_([(93.2,11.0),(97.0,8.2),(99.9,7.0),(98.6,11.6),(95.8,17.4),(94.2,22.8),(95.8,28.2),(98.4,34.0),(99.7,39.2),(96.6,37.9),(92.8,34.8)]),[(0,'#6E5729'),(.3,'#846639'),(.7,'#996D42'),(1,'#A67B53')],19,strahl=.28)
    for F in (RF,AF,BF,CF): B.ueber(*F)
    T,U=grund(B,top,bot,0); h=U-T; v=(B.YY-T[None])/h[None]; XX=B.XX; vc=np.clip(v,.001,.999); li,sp,ph=licht(vc,.17)
    x=B.X; gr=np.interp(x,[0,22,40,60,88,100],[2.75,2.75,2.85,2.6,1.55,1.5]); so=np.cumsum(1/gr)/S; R=13.
    d,p,ci,ki=schuppen(B,np.broadcast_to(so[None],v.shape),ph/np.pi*R*1.0+.25,kurs=.5,tief=.60)
    z=zufall(ci,ki); z2=zufall(ci,ki,3); n=B.rausch(1.2,3.); n2=B.rausch(.30,.45)
    kopf=B.sd(v_([(15.0,13.0),(17.6,16.0),(21.0,17.4),(23.6,20.2),(24.8,24.0),(24.6,28.0),(22.8,32.0),(19.6,35.4),(16.6,37.4),(-3,42),(-3,8)]))
    vm=vc+(z-.5)*.05; c=[hx(q) for q in ('#33291A','#5E4A24','#96742F','#C6A04C','#EACB82','#FBE6B0')]
    q=vm+.02*n; col=np.broadcast_to(c[0],v.shape+(3,))
    for i,(a,b) in enumerate([(-.02,.18),(.12,.40),(.36,.62),(.62,.82),(.80,.98)]): col=mix(col,c[i+1],ss(a,b,q))
    rumpf=1-ss(-.35,.35,kopf); st=rumpf*(.45+.55*ss(.02,.15,vc))*(1-.45*ss(.82,.98,vc))
    kante=np.exp(-(d/.028)**2); innen=np.exp(-((d-.085)/.045)**2); schatt=np.exp(-(np.clip(p,0,9)/.12)**1.5); wurzel=np.exp(-(np.clip(p,0,9)/.27)**2)
    riefe=.5+.5*np.sin(d*95+z*6)
    ton=1+st*(.15*(z-.5)-.18*kante+.14*innen-.28*schatt-.17*wurzel+.025*(riefe-.5)+.035*n2)
    col=col*ton[...,None]*li[...,None]
    col=col+(sp*(.4+1.0*z2)*ss(0,.12,d)*(1-.6*wurzel)*rumpf)[...,None]*np.array([1.,.95,.78])
    vl=np.interp(B.X,[22,32,46,62,76,88],[.40,.415,.43,.455,.48,.5]); sl=np.exp(-((v-vl[None])/.0075)**2)*rumpf*ss(24,27,XX)*(1-ss(82,86,XX))*np.exp(-((d-.22)/.16)**2); col=col*(1-.5*sl)[...,None]
    kc=[hx(q) for q in ('#35291A','#5E4823','#93712F','#C09A4E','#E0C78B','#F1E4BE')]; k=np.broadcast_to(kc[0],v.shape+(3,)); q=vc+.02*n+.008*n2
    for i,(a,b) in enumerate([(.0,.20),(.16,.40),(.38,.62),(.64,.82),(.82,.97)]): k=mix(k,kc[i+1],ss(a,b,q))
    k=k*(1+.03*n2+.045*B.rausch(.7,.9))[...,None]*li[...,None]
    kd=B.sd(v_([(13.4,17.4),(15.4,21.0),(16.0,25.0),(15.2,29.2),(12.6,32.0),(8,32.6),(5,27),(8,19)]))
    H=.62*ss(-.05,1.1,kopf)+.26*ss(-.1,.9,kd)
    # strahlige Riefen auf dem Kiemendeckel
    w=np.arctan2(B.YY-oy-20.5,XX-16.2); rad=np.hypot(B.YY-oy-20.5,XX-16.2); rf=np.sin(w*34+.5*n)*ss(1.0,4,rad)*ss(.4,1.6,kopf)*(1-ss(-.6,0,kd)); k=k*(1+.035*rf)[...,None]
    # Maul: wulstige Lippen
    ol=G(B.strich(v_([(0.55,26.6),(1.9,27.0),(3.2,28.0),(4.0,29.2)]),1.15,.75),4); ul=G(B.strich(v_([(0.75,28.2),(2.0,28.9),(3.4,29.8)]),1.0,.55),4)
    H+=.50*ol+.38*ul; k=mix(k,hx('#C79A5B')*np.ones_like(k)*li[...,None],np.clip(ol+ul,0,1)*.45)
    spalt=G(B.strich(v_([(0.05,27.45),(1.5,27.95),(2.8,28.9),(3.7,29.8)]),.26,.10),2.0)
    falte=G(B.strich(v_([(2.6,24.6),(4.2,26.4),(5.2,28.6),(5.0,30.4)]),.3,.14),5); H-=.20*falte
    rl=relief(G(H,2.2),.80); ao=G(np.clip(G(H,15)-H,0,1),2)*.95; k=np.clip(k*(1+rl-ao)[...,None],0,1)*(1-.8*spalt)[...,None]
    k=k+(np.exp(-((ph+.62)/.22)**2)*.11+np.exp(-(((XX-19.6)/2.6)**2+((B.YY-oy-23)/3.4)**2))*.14+np.exp(-(((XX-11.6)/2.4)**2+((B.YY-oy-26.2)/2.2)**2))*.07)[...,None]*np.array([1.,.96,.80])
    col=col*(1-.48*np.exp(-(np.clip(-kopf,0,9)/.65)**1.3))[...,None]; c2=mix(col,k,ss(-.05,.05,kopf))
    al=np.clip((B.YY-T[None])*S+.5,0,1)*np.clip((U[None]-B.YY)*S+.5,0,1); sn=np.hypot((XX-1.5)/1.5,(B.YY-oy-27.05)/3.05); al*=np.where(XX<1.5,1-ss(.985,1.015,sn),1)
    ew=85.4+1.2*np.cos((vc-.5)*np.pi)+(z-.5)*.9; al*=1-ss(ew-3.6,ew+.2,XX)
    xi=(B.X>0)&(B.X<84); B.rgb*=(1-.36*np.exp(-np.clip(-(B.sd(list(zip(B.X[xi],T[xi]))+list(zip(B.X[xi],U[xi]))[::-1])),0,9)/.9))[...,None]
    # Barteln hinter dem Maulwinkel
    B.ueber(np.clip(c2,0,1),al)
    for p_,w0 in (([(3.0,27.2),(2.3,28.6),(2.2,30.0),(2.7,31.0)],.40),([(4.3,29.3),(4.2,31.4),(4.9,33.4),(6.2,34.9)],.58)):
        b=G(B.strich(v_(p_),w0,.14),1.2); s_=G(np.roll(b,(7,7),(0,1)),5); B.rgb*=(1-.35*s_*(B.a>.5))[...,None]
        gy=np.gradient(G(b,3),axis=1); B.ueber(np.clip(hx('#8F6A35')[None,None]*(1+3.5*gy)[...,None],0,1),b)
    for a,r in (((6.2,22.3),.26),((7.2,21.8),.18)):
        m=np.exp(-(((XX-a[0])/r/1.25)**2+((B.YY-oy-a[1])/r)**2)); B.rgb*=(1-.72*m)[...,None]
    auge(B,10.8,22.6+oy,1.40,'#C08A34','#E8C46C',.50)
    PF=B.flosse(v_([(24.4,32.4),(25.8,34.0),(26.2,35.8)]),v_([(33.4,33.6),(37.4,35.6),(38.6,38.6),(36.6,41.0),(31.0,40.8)]),fr,13,bieg=.04,deck=(.99,.86),strahl=.28)
    sch=G(np.roll(PF[1],(22,8),(0,1)),9); B.rgb*=(1-.32*sch*(B.a>.5))[...,None]; B.ueber(*PF)
    B.rgb*=(1-.28*np.exp(-(((XX-25.2)/.5)**2+((B.YY-oy-34.2)/1.9)**2)))[...,None]
    return B
def forelle():
    B=Bild(46,11); oy=3.
    top=[(0,18.4),(1.0,16.9),(3.2,15.4),(7,13.6),(11.5,11.9),(17,10.1),(23,8.7),(31,7.9),(40,7.8),(50,8.5),(60,10.0),(70,12.2),(78,13.9),(84,14.5),(92,14.2)]
    bot=[(0,20.0),(1.1,21.5),(4,23.0),(9,24.7),(15,26.4),(22,28.0),(31,29.2),(41,29.3),(51,28.2),(61,26.2),(70,24.2),(78,22.9),(84,22.7),(92,23.2)]
    v_=lambda p:[(x,y+oy) for x,y in p]; top=v_(top); bot=v_(bot)
    def tupf(col,T,ph,f,r):
        for _ in range(15):
            a,b=r.uniform(.6,ph.max()-.4),r.uniform(.12,.82); m=np.exp(-(((ph-a)/.26)**2)[None]-((T-b)/.055)**2); col=mix(col,hx('#33291C')[None,None],np.clip(m*1.5,0,.8))
        return col
    fg=[(0,'#7A6636'),(.4,'#94804E'),(1,'#A8966A')]; fr=[(0,'#9A7C40'),(.35,'#BC8A48'),(1,'#CDA468')]
    RF=B.flosse(v_([(40.6,8.8),(46,9.2),(53.6,10.2)]),v_([(41.4,2.4),(44.4,.4),(48.6,1.4),(53.2,4.6),(56.6,8.6)]),fg,11,bieg=.05,strahl=.24,flecken=tupf)
    FF=B.flosse(v_([(72.6,13.8),(74.2,14.2),(75.8,14.6)]),v_([(75.6,9.6),(77.6,8.8),(79.4,9.8),(79.6,11.6),(78.4,14.0)]),[(0,'#7D6A3A'),(.5,'#9C6A3C'),(1,'#BE5638')],3,strahl=.03,glanz=.02,deck=(1,.95),teilung=False)
    AF=B.flosse(v_([(64.0,24.6),(68,23.8),(72.6,22.8)]),v_([(66.6,31.4),(69.6,33.4),(73.4,31.8),(75.8,28.6),(76.0,24.8)]),fr,9,bieg=-.05,strahl=.22)
    BF=B.flosse(v_([(46.4,28.0),(49.4,27.9),(52.2,27.4)]),v_([(49.6,33.6),(52.6,35.4),(55.8,34.0),(57.4,31.2),(57.0,28.8)]),fr,8,bieg=-.05,strahl=.22)
    CF=B.flosse(v_([(82,15.4),(83,16.8),(83.4,18.6),(83,20.4),(82,21.8)]),v_([(95.6,8.8),(98.6,7.6),(100,9.6),(99.4,13.8),(98.9,18.4),(99.3,23.0),(99.8,27.6),(98.4,29.6),(95.4,28.4)]),[(0,'#8A7440'),(.3,'#8F7B4A'),(1,'#A48E60')],19,strahl=.22,flecken=None)
    for F in (RF,FF,AF,BF,CF): B.ueber(*F)
    T,U=grund(B,top,bot,0); h=U-T; v=(B.YY-T[None])/h[None]; XX=B.XX; vc=np.clip(v,.001,.999); li,sp,ph=licht(vc,.20)
    gr=.62; d,p,ci,ki=schuppen(B,XX/gr,ph/np.pi*46); z=zufall(ci,ki); z2=zufall(ci,ki,3); n=B.rausch(1.2,3.); n2=B.rausch(.30,.45)
    kopf=B.sd(v_([(13.0,9.8),(15.4,12.4),(18.4,13.6),(20.4,15.8),(21.2,18.6),(20.8,21.6),(19.0,24.4),(16.0,26.6),(13.6,27.6),(-3,32),(-3,5)]))
    vm=vc+(z-.5)*.02; c=[hx(q) for q in ('#3A3320','#6A5A2C','#A68A42','#D2B066','#EED9A0','#FBF1D2')]; q=vm+.022*n; col=np.broadcast_to(c[0],v.shape+(3,))
    for i,(a,b) in enumerate([(-.02,.16),(.12,.38),(.34,.60),(.58,.78),(.76,.95)]): col=mix(col,c[i+1],ss(a,b,q))
    rumpf=1-ss(-.35,.35,kopf); st=rumpf*(.4+.6*ss(.02,.15,vc))*(1-.5*ss(.8,.97,vc))
    # Tupfen mit hellem Hof, einige rot
    r=np.random.default_rng(21); pt=[]; 
    for _ in range(9000):
        x=r.uniform(1.5,85); w=r.uniform(.05,.66); 
        if x<21 and (w>.42 or r.uniform()<.45): continue
        if w>.5 and r.uniform()<.6: continue
        y=np.interp(x,B.X,T)+w*np.interp(x,B.X,h); ra=r.uniform(.42,.78)*(.72 if x<21 else 1)*(1 if x<70 else .8)
        if all((x-a)**2+(y-b)**2>(ra+c_+.75)**2 for a,b,c_,_ in pt): pt.append((x,y,ra,w>.40 and x>24 and r.uniform()<.42))
    hof=np.zeros_like(v); dun=np.zeros_like(v); rt=np.zeros_like(v)
    for x,y,ra,ro in pt:
        i0,i1=int((x+PAD-2.4)*S),int((x+PAD+2.4)*S); j0,j1=max(int((y-2.4)*S),0),int((y+2.4)*S); a=r.uniform(-.5,.5); e=r.uniform(.8,1.0)
        dx=XX[j0:j1,i0:i1]-x; dy=B.YY[j0:j1,i0:i1]-y; dd=np.hypot(dx*np.cos(a)+dy*np.sin(a),(dy*np.cos(a)-dx*np.sin(a))/e)*(1+.05*n2[j0:j1,i0:i1])
        k_=1-ss(ra*.72,ra*1.06,dd); g=np.exp(-((dd-ra*1.42)/(ra*.36))**2)
        (rt if ro else dun)[j0:j1,i0:i1]=np.maximum((rt if ro else dun)[j0:j1,i0:i1],k_); hof[j0:j1,i0:i1]=np.maximum(hof[j0:j1,i0:i1],g)
    def tupfen(c_): 
        c_=mix(c_,hx('#EBD193')[None,None],hof*.30*ss(.10,.34,vc)); c_=mix(c_,hx('#2A2118')[None,None],dun*.86); return mix(c_,hx('#A83A24')[None,None],rt*.82)
    col=tupfen(col); ton=1+st*(.09*(z-.5)+.07*np.exp(-(d/.06)**2)-.17*np.exp(-(np.clip(p,0,9)/.14)**2)); col=col*ton[...,None]*li[...,None]+(sp*(.6+.8*z2)*rumpf)[...,None]*np.array([1.,.98,.86])
    vl=np.interp(B.X,[19,40,60,85],[.42,.43,.46,.5]); col=col*(1-.26*np.exp(-((v-vl[None])/.006)**2)*rumpf*(1-ss(82,86,XX)))[...,None]
    kc=[hx(q) for q in ('#3A3320','#62522A','#977C3C','#C9A65C','#E8D09A','#FAEFD0')]; k=np.broadcast_to(kc[0],v.shape+(3,)); q=vc+.02*n+.01*n2
    for i,(a,b) in enumerate([(.0,.20),(.16,.40),(.38,.60),(.60,.78),(.78,.95)]): k=mix(k,kc[i+1],ss(a,b,q))
    k=tupfen(k)*(1+.03*n2)[...,None]*li[...,None]
    kd=B.sd(v_([(11.6,12.6),(13.4,14.8),(14.2,17.8),(14.0,20.6),(12.6,22.8),(9.4,23.6),(4,21),(7,14)]))
    ok_=B.sd(v_(np.r_[kurve([(.2,18.9),(3,19.0),(6.4,19.8),(9.4,21.0),(11.4,22.2)],60),kurve([(11.4,22.2),(11.0,23.0),(8.6,22.5),(5.4,20.9),(.2,19.6)],60)]))
    H=.42*ss(-.05,.9,kopf)+.24*ss(-.1,.8,kd)+.18*ss(-.05,.5,ok_)+.10*ss(-.2,.8,B.sd(v_([(13.4,27.0),(17.2,23.4),(13.0,24.2),(8,24.2),(4,23),(6,28)])))
    spalt=G(B.strich(v_([(0.0,19.7),(2.8,20.4),(5.8,21.5),(8.8,22.9),(10.8,23.6)]),.32,.10),2.0)
    rl=relief(G(H,2.2),.85); ao=G(np.clip(G(H,14)-H,0,1),2)*.9; k=np.clip(k*(1+rl-ao)[...,None],0,1)*(1-.78*spalt)[...,None]
    k=k+(np.exp(-((ph+.62)/.22)**2)*.11+np.exp(-(((XX-17)/2.6)**2+((B.YY-oy-18)/2.4)**2))*.13)[...,None]*np.array([1.,.97,.82])
    col=col*(1-.42*np.exp(-(np.clip(-kopf,0,9)/.5)**1.3))[...,None]; c2=mix(col,k,ss(-.05,.05,kopf))
    al=np.clip((B.YY-T[None])*S+.5,0,1)*np.clip((U[None]-B.YY)*S+.5,0,1); sn=np.hypot((XX-1.5)/1.5,(B.YY-oy-19.2)/2.55); al*=np.where(XX<1.5,1-ss(.985,1.015,sn),1)
    ew=87.4+1.0*np.cos((vc-.5)*np.pi)+(z-.5)*.6; al*=1-ss(ew-3.6,ew+.2,XX)
    xi=(B.X>0)&(B.X<85); B.rgb*=(1-.24*np.exp(-np.clip(-(B.sd(list(zip(B.X[xi],T[xi]))+list(zip(B.X[xi],U[xi]))[::-1])),0,9)/.8))[...,None]
    B.ueber(np.clip(c2,0,1),al)
    for a,r_ in (((5.0,16.6),.22),((5.9,16.2),.16)):
        m=np.exp(-(((XX-a[0])/r_/1.25)**2+((B.YY-oy-a[1])/r_)**2)); B.rgb*=(1-.7*m)[...,None]
    auge(B,8.8,16.9+oy,1.45,'#C9A24A','#EBD084',.52)
    PF=B.flosse(v_([(20.2,23.4),(21.2,24.8),(21.4,26.2)]),v_([(29.4,24.6),(32.6,26.4),(33.4,28.8),(31.4,30.6),(26.6,30.2)]),fr,11,bieg=.04,deck=(.99,.84),strahl=.22)
    sch=G(np.roll(PF[1],(20,8),(0,1)),9); B.rgb*=(1-.30*sch*(B.a>.5))[...,None]; B.ueber(*PF)
    return B
def hecht():
    B=Bild(35,5); oy=4.
    top=[(0,12.5),(.15,11.9),(.6,11.4),(1.8,11.0),(5,10.7),(9,10.4),(12,9.9),(15,9.0),(19,7.8),(24,6.7),(31,5.7),(40,5.1),(52,5.1),(62,5.8),(72,7.5),(80,9.4),(85,10.2),(92,10.0)]
    bot=[(0,12.9),(.15,13.4),(.7,14.0),(2.2,14.6),(5,15.2),(10,16.4),(16,17.8),(23,19.2),(31,20.3),(42,20.9),(54,20.5),(64,19.2),(73,17.2),(80,15.4),(85,14.7),(92,14.9)]
    v_=lambda p:[(x,y+oy) for x,y in p]; top=v_(top); bot=v_(bot)
    def baender(col,T,ph,f,r):      # dunkle Flecken in Reihen quer zu den Strahlen
        for t0 in (.30,.55,.80):
            for a in np.arange(.6,ph.max(),1.7):
                m=np.exp(-(((ph-a-r.uniform(-.4,.4))/.52)**2)[None]-((T-t0-r.uniform(-.05,.05))/.055)**2); col=mix(col,hx('#3A3424')[None,None],np.clip(m*1.25,0,.66))
        return col
    fg=[(0,'#6B6638'),(.35,'#94794A'),(1,'#B08A5C')]; fr=[(0,'#8B7440'),(.35,'#B08250'),(1,'#C49A6C')]
    RF=B.flosse(v_([(68.4,7.2),(74,8.6),(80.4,10.0)]),v_([(69.6,2.6),(72.8,-1.2),(77.4,-1.6),(81.6,1.6),(82.8,8.6)]),fg,14,bieg=.04,strahl=.22,flecken=baender)
    AF=B.flosse(v_([(70.4,17.4),(75,16.4),(80,14.9)]),v_([(72.4,22.8),(75.6,25.8),(79.8,24.8),(82.6,20.8),(82.4,15.8)]),fg,12,bieg=-.04,strahl=.22,flecken=baender)
    BF=B.flosse(v_([(47.4,20.2),(50.4,20.2),(53.2,19.9)]),v_([(50.4,25.2),(53.4,27.2),(56.8,25.8),(58.0,22.4),(57.4,20.6)]),fr,9,bieg=-.05,strahl=.22)
    CF=B.flosse(v_([(82,10.8),(83,11.6),(83.4,12.4),(83,13.4),(82,14.2)]),v_([(94.0,4.8),(97.6,2.6),(100,1.4),(98.6,5.6),(96.4,9.6),(95.6,12.3),(96.4,15.2),(98.6,19.4),(100,23.8),(97.4,22.4),(93.8,19.8)]),fg,19,strahl=.22,flecken=baender)
    for F in (RF,AF,BF,CF): B.ueber(*F)
    T,U=grund(B,top,bot,0); h=U-T; v=(B.YY-T[None])/h[None]; XX=B.XX; vc=np.clip(v,.001,.999); li,sp,ph=licht(vc,.18)
    gr=.66; d,p,ci,ki=schuppen(B,XX/gr,ph/np.pi*34); z=zufall(ci,ki); z2=zufall(ci,ki,3); n=B.rausch(1.2,3.); n2=B.rausch(.30,.45)
    kopf=B.sd(v_([(19.6,6.4),(21.4,9.0),(23.8,10.6),(25.2,12.8),(25.4,15.2),(24.2,17.6),(21.6,19.6),(19,21),(-3,24),(-3,3)]))
    c=[hx(q) for q in ('#2F3A22','#4C5B2D','#75803D','#A3A45C','#DDD6AC','#F6F1DE')]; q=vc+(z-.5)*.02+.022*n; col=np.broadcast_to(c[0],v.shape+(3,))
    for i,(a,b) in enumerate([(-.02,.16),(.12,.38),(.34,.60),(.58,.78),(.76,.95)]): col=mix(col,c[i+1],ss(a,b,q))
    rumpf=1-ss(-.35,.35,kopf); st=rumpf*(.4+.6*ss(.02,.15,vc))*(1-.5*ss(.8,.97,vc))
    # helle Laengstupfen in versetzten Reihen, zum Schwanz hin enger
    r=np.random.default_rng(8); hell=np.zeros_like(v); reihen=[.10,.21,.32,.43,.54,.65,.755]
    for k_,w in enumerate(reihen):
        x=24.6+(k_%2)*1.5
        while x<84:
            y=np.interp(x,B.X,T)+(w+r.uniform(-.018,.018))*np.interp(x,B.X,h); ra=r.uniform(.85,1.35)*(1 if x<70 else .78); hoch=r.uniform(.36,.50)*(1 if x<70 else .85)
            i0,i1=int((x+PAD-2)*S),int((x+PAD+2)*S); j0,j1=max(int((y-1)*S),0),int((y+1)*S)
            nei=np.interp(x,[24,45,70,84],[-.06,0,.10,.14]); dx=XX[j0:j1,i0:i1]-x; dy=B.YY[j0:j1,i0:i1]-y-nei*dx
            dd=np.hypot(dx/ra,dy/hoch)*(1+.07*n2[j0:j1,i0:i1]); hell[j0:j1,i0:i1]=np.maximum(hell[j0:j1,i0:i1],1-ss(.62,1.05,dd)); x+=r.uniform(2.7,3.7)*(1 if x<70 else .8)
    col=mix(col,hx('#DCDC93')[None,None],hell*.74*rumpf)
    ton=1+st*(.09*(z-.5)+.07*np.exp(-(d/.06)**2)-.18*np.exp(-(np.clip(p,0,9)/.14)**2)); col=col*ton[...,None]*li[...,None]+(sp*(.6+.8*z2)*rumpf)[...,None]*np.array([1.,1.,.86])
    kc=[hx(q) for q in ('#2F3A22','#46542B','#6A7439','#9B9B57','#DAD2A8','#F4EEDA')]; k=np.broadcast_to(kc[0],v.shape+(3,)); q=vc+.02*n+.01*n2
    for i,(a,b) in enumerate([(.0,.20),(.16,.40),(.36,.58),(.56,.74),(.72,.92)]): k=mix(k,kc[i+1],ss(a,b,q))
    # helle Zeichnung auf Wange und Deckel
    for p_,w0,w1 in (([(15.8,13.4),(18.4,13.0),(21.2,13.6)],.55,.35),([(17.4,15.4),(20,15.4),(22.4,16.2)],.5,.3),([(18.6,10.4),(20.6,10.8),(22.6,11.8)],.45,.3),([(14.2,15.2),(15.6,15.8),(17.0,16.9)],.42,.26)):
        k=mix(k,hx('#D2D08A')[None,None],G(B.strich(v_(p_),w0,w1),4)*.55)
    k=k*(1+.03*n2)[...,None]*li[...,None]
    kd=B.sd(v_([(15.8,8.8),(17.4,11.0),(18.4,13.6),(18.4,16.0),(17.0,17.8),(13.6,18.4),(10,15),(12,10)]))
    ok_=B.sd(v_(np.r_[kurve([(.1,12.5),(3,12.5),(6.6,12.8),(9.8,13.6),(12.2,14.8)],60),kurve([(12.2,14.8),(11.6,15.3),(9.0,14.4),(5.6,13.5),(.1,13.0)],60)]))
    H=.34*ss(-.05,.8,kopf)+.16*ss(-.1,.8,kd)+.13*ss(-.05,.4,ok_)
    spalt=G(B.strich(v_([(0.0,12.9),(3.0,13.2),(6.2,13.8),(9.4,14.8),(11.8,15.6)]),.26,.09),2.0)
    rl=relief(G(H,2.2),.85); ao=G(np.clip(G(H,14)-H,0,1),2)*.9; k=np.clip(k*(1+rl-ao)[...,None],0,1)*(1-.78*spalt)[...,None]
    k=k+(np.exp(-((ph+.62)/.22)**2)*.09+np.exp(-(((XX-21)/2.4)**2+((B.YY-oy-12)/2.0)**2))*.09)[...,None]*np.array([1.,1.,.84])
    col=col*(1-.40*np.exp(-(np.clip(-kopf,0,9)/.5)**1.3))[...,None]; c2=mix(col,k,ss(-.05,.05,kopf))
    al=np.clip((B.YY-T[None])*S+.5,0,1)*np.clip((U[None]-B.YY)*S+.5,0,1)*(XX>=0)
    ew=87.0+1.0*np.cos((vc-.5)*np.pi)+(z-.5)*.6; al*=1-ss(ew-3.6,ew+.2,XX)
    xi=(B.X>0)&(B.X<85); B.rgb*=(1-.24*np.exp(-np.clip(-(B.sd(list(zip(B.X[xi],T[xi]))+list(zip(B.X[xi],U[xi]))[::-1])),0,9)/.8))[...,None]
    B.ueber(np.clip(c2,0,1),al)
    for a,r_ in (((9.6,11.3),.20),((10.4,11.1),.14)):
        m=np.exp(-(((XX-a[0])/r_/1.25)**2+((B.YY-oy-a[1])/r_)**2)); B.rgb*=(1-.7*m)[...,None]
    auge(B,13.2,11.5+oy,1.02,'#CFA63A','#EFD783',.50)
    PF=B.flosse(v_([(24.8,16.4),(25.8,17.4),(26.2,18.4)]),v_([(32.4,17.0),(35.4,18.8),(35.8,21.2),(33.6,22.8),(29.6,22.2)]),fr,11,bieg=.04,deck=(.99,.86),strahl=.22)
    sch=G(np.roll(PF[1],(18,8),(0,1)),9); B.rgb*=(1-.28*sch*(B.a>.5))[...,None]; B.ueber(*PF)
    B.rgb*=(1-.24*np.exp(-(((XX-25.5)/.4)**2+((B.YY-oy-17.4)/1.1)**2)))[...,None]
    return B
if __name__=='__main__':
    for n,f,w in (('barsch',barsch,880),('karpfen',karpfen,880),('forelle',forelle,880),('hecht',hecht,1100)):
        if len(sys.argv)>1 and n not in sys.argv[1:]: continue
        speichern(f(),f'{n}.png',w)
