#!/usr/bin/env python3
"""Rechnet die Beispiel-Teile (teil-...) und den neutralen Satz (stoff-...) in EINER Bildsprache: gerade von oben, flaches Licht.

    python3 tools/stoff.py [Foto einer Hose.png]

stoff-<Schnitt>.png ist weisser Stoff; die App legt die Farbe des Teils darueber (GarmentFigure). Steht dafuer ein echtes Foto
bereit, ersetzt `tools/bilder.py <Foto> stoff-<Schnitt>` genau diese eine Datei. Am Code aendert sich nichts."""
import cv2,numpy as np,pathlib,sys
LICHT=.5   # 1 = plastisch, 0 = ganz flach
def spline(P,n=24):
    # Punkte (x,y) weich, (x,y,1) Ecke
    out=[];N=len(P);p=[np.array(q[:2],float) for q in P];c=[len(q)>2 for q in P]
    for i in range(N):
        a,b=p[i],p[(i+1)%N];pa=a if c[i] else p[i-1];pb=b if c[(i+1)%N] else p[(i+2)%N]
        t1=(b-pa)/6 if not c[i] else (b-a)/3;t2=(pb-a)/6 if not c[(i+1)%N] else (b-a)/3
        for t in np.linspace(0,1,n,endpoint=False):
            out.append((1-t)**3*a+3*(1-t)**2*t*(a+t1)+3*(1-t)*t*t*(b-t2)+t**3*b)
    return np.array(out)
def mask(P,W,H,smooth=True):
    m=np.zeros((H,W),np.uint8);q=spline(P) if smooth else np.array([z[:2] for z in P],float)
    cv2.fillPoly(m,[(q*16).astype(np.int32)],255,cv2.LINE_AA,4);return m.astype(np.float32)/255
def noise(W,H,sx,sy,seed):
    r=np.random.default_rng(seed).normal(0,1,(H,W)).astype(np.float32);n=cv2.GaussianBlur(r,(0,0),sigmaX=sx,sigmaY=sy);return n/n.std()
def folds(W,H,L):
    # (x1,y1,x2,y2,breite,hoehe): weicher Grat, laeuft an den Enden aus
    yy,xx=np.mgrid[:H,:W].astype(np.float32);h=np.zeros((H,W),np.float32)
    for x1,y1,x2,y2,w,a in L:
        dx,dy=x2-x1,y2-y1;l=np.hypot(dx,dy);u=((xx-x1)*dx+(yy-y1)*dy)/l;v=((xx-x1)*-dy+(yy-y1)*dx)/l
        s=np.clip(u/l,0,1);bend=np.sin(s*np.pi)*w*.5;e=np.clip((u+w)/(2*w),0,1)*np.clip((l*1.15-u)/(l*.4),0,1);fade=np.exp(-((s-.4)/.4)**2)*e*e*(3-2*e)
        t=(v-bend)/w;h+=a*w*np.exp(-t*t/2)*fade
    return cv2.GaussianBlur(h,(0,0),4)
def part(C,m,color,h,puff=26,tex=None,micro=None,gain=1.0,contact=.35,edge=.25):
    """Legt ein Teil auf C (BGRA float). color: BGR oder Bild. h: Falten. puff: Rundung am Rand."""
    H,W=m.shape;d=cv2.distanceTransform((m>.5).astype(np.uint8),cv2.DIST_L2,5)
    r=np.minimum(d/puff,1);z=cv2.GaussianBlur(np.sqrt(np.maximum(1-(1-r)**2,0))*puff*.55,(0,0),3)+h
    gx=cv2.Sobel(z,cv2.CV_32F,1,0,ksize=3)/8;gy=cv2.Sobel(z,cv2.CV_32F,0,1,ksize=3)/8
    nz=1/np.sqrt(gx*gx+gy*gy+1);L=np.array([-.38,-.62,.69]);li=(-gx*L[0]-gy*L[1]+L[2])*nz
    ao=np.clip((cv2.GaussianBlur(z,(0,0),14)-z)/16,-.12,.3)
    sh=1+LICHT*(gain*(li-L[2])*.95-ao*gain)
    if micro is not None: sh*=1+micro
    sh*=1-edge*.62*np.exp(-d/4)
    col=np.broadcast_to(np.array(color,np.float32),(H,W,3)) if not isinstance(color,np.ndarray) else color
    o=col*np.clip(sh,.12,1.35)[...,None]
    if contact:
        s=np.clip(cv2.GaussianBlur(np.roll(m,(7,3),(0,1)),(0,0),9)*contact*1.3*.5,0,contact*.5)*(1-m);C[...,:3]*=(1-s)[...,None]
    a=m[...,None];b=C[...,3:4];na=a+b*(1-a);C[...,:3]=(o*a+C[...,:3]*b*(1-a))/np.maximum(na,1e-4);C[...,3:4]=na;return z,gx,gy
def stitch(C,pts,col,w=2,dash=9,gap=5,al=.8):
    H,W=C.shape[:2];m=np.zeros((H,W),np.uint8);q=spline([(*pts[0],1)]+list(pts[1:-1])+[(*pts[-1],1)],40)[:-40] if len(pts)>2 else np.linspace(pts[0],pts[1],200)
    s=np.r_[0,np.cumsum(np.hypot(*np.diff(q,axis=0).T))];t=0
    while t<s[-1]:
        k=np.linspace(t,min(t+dash,s[-1]),6);x=np.interp(k,s,q[:,0]);y=np.interp(k,s,q[:,1])
        cv2.polylines(m,[(np.stack([x,y],1)*16).astype(np.int32)],False,255,w,cv2.LINE_AA,4);t+=dash+gap
    k=(m/255.*al)[...,None]*(C[...,3:4]>.5);C[...,:3]=C[...,:3]*(1-k)+np.array(col,float)*k
def crease(C,pts,w=3,al=.45,blur=2,col=(10,10,14)):
    stitch_m=np.zeros(C.shape[:2],np.uint8);q=spline([(*pts[0],1)]+list(pts[1:-1])+[(*pts[-1],1)],40)[:-40] if len(pts)>2 else np.array(pts,float)
    cv2.polylines(stitch_m,[(q*16).astype(np.int32)],False,255,w,cv2.LINE_AA,4);k=(cv2.GaussianBlur(stitch_m/255.,(0,0),blur)*al)[...,None];C[...,:3]=C[...,:3]*(1-k)+np.array(col,float)*k
def save(C,name,side=900):
    a=cv2.GaussianBlur(C[...,3].astype(np.float32),(0,0),.8);o=np.dstack([np.clip(C[...,:3],0,255),a*255]).astype(np.uint8);ys,xs=np.where(a>.08);FERTIG[name.split('.')[0]]=o[ys.min():ys.max()+1,xs.min():xs.max()+1]
FERTIG={}
new=lambda W,H:np.zeros((H,W,4),np.float32)
def mir(P,c): return [(2*c-q[0],*q[1:]) for q in P][::-1]
W,H=1200,1200
yy,xx=np.mgrid[:H,:W].astype(np.float32)
weave=(noise(W,H,.7,2.2,1)+noise(W,H,2.2,.7,2))*.011
def shirt(name='teil-shirt',streifen=True):
    C=new(W,H);c=600
    f=folds(W,H,[(440,330,520,560,20,.42),(760,330,690,560,20,.42),(420,560,560,700,26,.35),(790,600,640,760,26,.35),(470,980,520,620,30,.40),(730,1000,700,700,26,.38),(600,1010,590,760,34,.30),(560,300,640,300,20,.2)])+noise(W,H,60,90,5)*1.6
    gx=cv2.Sobel(cv2.GaussianBlur(f,(0,0),8),cv2.CV_32F,0,1,ksize=5)/128
    def stripes(shift,slope=0,x0=0,curve=0):
        y=yy+f*1.1+shift+slope*(xx-x0)+curve*((xx-600)/230)**2
        t=(y%44)/44;k=1/(1+np.exp((np.abs(t-.5)-.095)*70));base=np.array([238,241,243.]);ink=np.array([40,34,32.])
        k=k*streifen;return (base*(1-k[...,None])+ink*k[...,None]).astype(np.float32)
    back=mask([(505,205,1),(600,196),(695,205,1),(680,262),(600,292),(520,262)],W,H);part(C,back,np.array([150,153,156.])*np.ones((H,W,3),np.float32),f*0,8,contact=0,gain=.5)
    sl=[(420,262,1),(330,320),(262,470),(222,585,1),(290,622),(372,628,1),(410,540),(440,420,1)]
    for s,P in((1,sl),(-1,mir(sl,c))):
        m=mask(P,W,H);h=folds(W,H,[(c-s*250,330,c-s*320,540,18,.5),(c-s*200,400,c-s*290,600,16,.45),(c-s*190,460,c-s*250,600,12,.35)])
        part(C,m,stripes(0,s*-.42,c-s*300),h,34,micro=weave);
        e=[(225,566),(292,604),(374,608)];stitch(C,e if s>0 else [(2*c-x,y) for x,y in e],(196,200,204),1,6,4,.9)
    body=[(500,206,1),(455,232),(405,262,1),(424,400),(424,560),(416,800),(408,1010,1),(500,1030),(600,1035),(700,1030),(792,1010,1),(784,800),(776,560),(776,400),(795,262,1),(745,232),(700,206,1),(682,268),(600,302),(518,268)]
    m=mask(body,W,H);part(C,m,stripes(0,0,0,-10),f,40,micro=weave)
    # Halsbuendchen
    ring=np.clip(mask([(490,206,1),(516,276),(600,316),(684,276),(710,206,1),(692,206,1),(672,258),(600,288),(528,258),(508,206,1)],W,H),0,1)
    part(C,ring,np.array([232,236,238.]),f*0,9,micro=np.sin(xx/2.2)*.05,contact=.28)
    stitch(C,[(412,990),(600,1014),(788,990)],(190,194,198),1,6,4,.9)
    save(C,name)
def rib(x,p,d): return (np.abs(np.sin(np.pi*x/p))**.7-.6)*d
def pullover(name='teil-pullover',col=(196,214,226)):
    C=new(W,H);c=600;col=np.array(col,float)
    f=folds(W,H,[(430,420,520,640,34,.40),(770,420,690,640,34,.40),(450,900,560,720,36,.36),(760,930,650,760,36,.36),(600,960,590,700,44,.25)])+noise(W,H,70,80,9)*2.4
    def knit(u,v):
        a=(u/11)%1;b=(v/9+np.where(a<.5,a,1-a)*1.1)%1
        return ((np.sin(np.pi*b)**.8)*(np.sin(np.pi*((a*2)%1))**.5)-.55)*.34
    back=mask([(492,212,1),(600,190),(708,212,1),(706,280),(600,312),(494,280)],W,H);part(C,back,col*.62,f*0,10,micro=rib(xx,11,.2),contact=0,gain=.4)
    sl=[(424,262,1),(340,310),(285,460),(248,700),(226,900),(222,985,1),(262,1000),(318,992,1),(352,860),(396,680),(450,480,1)]
    for s,P in((1,sl),(-1,mir(sl,c))):
        X=xx if s>0 else 2*c-xx;an=np.arctan2(110,650);u=X*np.cos(an)+yy*np.sin(an);v=-X*np.sin(an)+yy*np.cos(an)
        h=folds(W,H,[(c-s*230,420,c-s*330,560,22,.5),(c-s*220,560,c-s*345,690,24,.5),(c-s*250,700,c-s*360,800,22,.45),(c-s*285,800,c-s*370,900,18,.4)])
        part(C,mask(P,W,H),col,h,46,micro=knit(u,v))
        cu=[(232,905,1),(224,985,1),(262,1002),(320,993,1),(340,915,1),(286,918)];part(C,mask(cu if s>0 else mir(cu,c),W,H),col*.98,h*0,22,micro=rib(u,12,.34),contact=.2)
    body=[(490,216,1),(450,238),(410,264,1),(430,420),(428,620),(420,860),(424,960,1),(600,978),(776,960,1),(780,860),(772,620),(770,420),(790,264,1),(750,238),(710,216,1),(690,264),(600,296),(510,264)]
    part(C,mask(body,W,H),col,f,52,micro=knit(xx,yy+f*.5))
    hem=[(420,935,1),(600,954),(780,935,1),(768,1032,1),(600,1050),(432,1032,1)];part(C,mask(hem,W,H),col*.98,f*.4,26,micro=rib(xx,13,.34),contact=.22)
    neck=[(478,214,1),(510,286),(600,326),(690,286),(722,214,1),(694,206,1),(672,254),(600,284),(528,254),(506,206,1)]
    an=np.arctan2(yy-120,xx-600);part(C,mask(neck,W,H),col,f*0,18,micro=rib(an*180,12,.3),contact=.3)
    save(C,name)
def kleid(name='teil-kleid',col=(84,184,234),naht=(60,140,190)):
    W2,H2=1000,1500;C=new(W2,H2);c=500;col=np.array(col,float)
    L=[(500,560,500,1350,30,.0)]
    for x0,x1,w,a in((392,250,26,.95),(430,330,30,.9),(470,420,26,.75),(505,500,34,.9),(545,585,28,.8),(580,680,30,.95),(612,760,24,.9)): L.append((x0,520,x1,1760,w,a))
    f=folds(W2,H2,L+[(400,330,470,500,18,.35),(600,330,540,500,18,.35)])+noise(W2,H2,50,160,3)*2
    mic=(noise(W2,H2,.8,2,1)+noise(W2,H2,2,.8,2))*.012
    back=mask([(412,170,1),(500,196),(588,170,1),(586,285),(500,312),(414,285)],W2,H2);part(C,back,col*.55,f*0,8,contact=0,gain=.4)
    body=[(384,164,1),(414,160,1),(430,232),(500,268),(570,232),(586,160,1),(616,164,1),(622,270),(652,372,1),(634,470),(622,560,1),(668,760),(740,1040),(800,1330,1),(660,1362),(500,1372),(340,1362),(200,1330,1),(260,1040),(332,760),(378,560,1),(366,470),(348,372,1),(378,270)]
    part(C,mask(body,W2,H2),col,f,44,micro=mic,gain=1.15)
    crease(C,[(376,562),(500,578),(624,562)],4,.5,2.4,tuple(v*.4 for v in naht));stitch(C,[(377,574),(500,590),(623,574)],naht,1,6,4,.8)
    crease(C,[(384,168),(424,240),(500,276),(576,240),(616,168)],3,.0);stitch(C,[(402,172),(428,246),(500,282),(572,246),(598,172)],naht,1,6,4,.8)
    stitch(C,[(206,1312),(500,1352),(794,1312)],naht,1,6,4,.8)
    save(C,name)
def muetze():
    C=new(W,H);col=np.array([58,36,28.])
    f=noise(W,H,50,60,4)*2.5
    an=(xx-600)/np.maximum(np.sqrt(np.maximum(1-((yy-900)/760)**2,.02)),.1)/330
    rr=np.arcsin(np.clip(an,-1,1))*330
    dome=[(292,830,1),(296,640),(370,430),(500,330),(600,312),(700,330),(830,430),(904,640),(908,830,1),(600,850)]
    v=((yy/10)%1);part(C,mask(dome,W,H),col,f+folds(W,H,[(520,360,420,760,40,.3),(690,360,780,760,40,.3)]),110,micro=rib(rr,26,.75)+np.sin(np.pi*v)*.16-.1,gain=1.2)
    cuff=[(276,770,1),(430,806),(600,816),(770,806),(924,770,1),(934,900),(922,1000,1),(770,1034),(600,1044),(430,1034),(278,1000,1),(266,900)]
    part(C,mask(cuff,W,H),col*1.12,f*.5,48,micro=rib(rr,30,.8)+np.sin(np.pi*v)*.16-.1,contact=.5,gain=1.2)
    # Bommel aus vielen Faeden
    rng=np.random.default_rng(2);o=new(W,H);cv2.circle(o,(600,232),112,(*(col*.95).tolist(),1.),-1,cv2.LINE_AA)
    for i in range(2600):
        t=rng.uniform(0,6.283);r=118*np.sqrt(rng.uniform(0,1));x,y=600+r*np.cos(t),232+r*np.sin(t)*.95
        d=rng.normal(t,.6);l=rng.uniform(16,30);b=1.25-.55*((y-120)/230)-.25*((x-480)/240)+rng.normal(0,.16)
        cv2.line(o,(int(x),int(y)),(int(x+l*np.cos(d)),int(y+l*np.sin(d))),(*(np.clip(col*1.25*max(b,.2),0,255)).tolist(),1.),4,cv2.LINE_AA)
    a=o[...,3:4];s=cv2.GaussianBlur(np.roll(o[...,3],14,0),(0,0),12)*.45;C[...,:3]*=(1-s)[...,None];C[...,:3]=C[...,:3]*(1-a)+o[...,:3]*a;C[...,3:4]=np.maximum(C[...,3:4],a)
    save(C,'teil-muetze')
def tasche(name='teil-tasche',col=(44,40,40),messing=(130,186,214)):
    C=new(W,H);col=np.array(col,float)
    grain=noise(W,H,2.2,2.2,8)*.028+noise(W,H,5,5,7)*.022
    # Riemen
    for w,k in((30,.75),(24,1.0)):
        m=np.zeros((H,W),np.uint8);q=spline([(318,560,1),(350,330),(470,170),(600,130),(730,170),(850,330),(882,560,1),(882,561,1)],40)
        cv2.polylines(m,[(q[:280]*16).astype(np.int32)],False,255,w,cv2.LINE_AA,4)
        part(C,m.astype(np.float32)/255,col*k*1.25,grain*0,9,micro=grain,contact=0)
    body=[(300,520,1),(600,508),(900,520,1),(936,740),(944,960),(912,1040,1),(600,1064),(288,1040,1),(256,960),(264,740)]
    f=noise(W,H,90,60,3)*3+folds(W,H,[(300,900,420,1020,40,.3),(900,900,780,1020,40,.3)])
    part(C,mask(body,W,H),col*1.15,f,60,micro=grain,gain=1.3)
    flap=[(288,512,1),(600,498),(912,512,1),(926,660),(900,790),(800,858),(600,880),(400,858),(300,790),(274,660)]
    part(C,mask(flap,W,H),col*1.35,f*.8,44,micro=grain,gain=1.4,contact=.6)
    stitch(C,[(292,540),(290,660),(314,776),(410,840),(600,860),(790,840),(886,776),(910,660),(908,540)],tuple(min(v*2.9,200) for v in col),2,10,6,.75)
    for x in(318,882):
        r=np.zeros((H,W),np.uint8);cv2.ellipse(r,(x,548),(26,30),0,0,360,255,9,cv2.LINE_AA);part(C,r.astype(np.float32)/255,np.array(messing,float),grain*0,5,contact=.4,gain=1.6)
    r=np.zeros((H,W),np.uint8);cv2.ellipse(r,(600,832),(30,30),0,0,360,255,-1,cv2.LINE_AA);part(C,r.astype(np.float32)/255,np.array(messing,float),grain*0,16,contact=.5,gain=1.7)
    save(C,name)

# --- Der neutrale Satz: weisser Stoff, die App legt die Farbe darueber ---
WEISS=np.array([234,236,238.]);NAHT=(176,180,184)
twill=(noise(W,H,.8,2,1)+noise(W,H,2,.8,2))*.012
def hemd():
    C=new(W,H);c=600
    f=folds(W,H,[(450,420,540,640,30,.4),(750,420,660,640,30,.4),(460,900,560,720,34,.35),(740,930,650,740,34,.35)])+noise(W,H,60,90,5)*1.8
    part(C,mask([(500,200,1),(600,176),(700,200,1),(700,300),(600,345),(500,300)],W,H),WEISS*.72,f*0,8,contact=0,gain=.5)
    sl=[(424,262,1),(340,310),(288,460),(250,700),(228,900),(222,1000,1),(270,1016),(322,1006,1),(354,860),(396,680),(446,480,1)]
    for s,P in((1,sl),(-1,mir(sl,c))):
        h=folds(W,H,[(c-s*230,420,c-s*330,560,22,.5),(c-s*220,560,c-s*345,690,24,.5),(c-s*250,700,c-s*360,800,22,.45)])
        part(C,mask(P,W,H),WEISS,h,40,micro=twill)
        cu=[(230,905,1),(220,1002,1),(270,1018),(324,1008,1),(340,918,1),(286,920)];part(C,mask(cu if s>0 else mir(cu,c),W,H),WEISS,h*0,14,micro=twill,contact=.2)
    body=[(490,212,1),(450,234),(410,262,1),(428,420),(428,620),(420,860),(414,1010,1),(500,1046),(600,1034),(700,1046),(786,1010,1),(780,860),(772,620),(772,420),(790,262,1),(750,234),(710,212,1),(600,330)]
    part(C,mask(body,W,H),WEISS,f,42,micro=twill)
    part(C,mask([(576,318,1),(624,318,1),(624,1034,1),(576,1034,1)],W,H,False),WEISS,f*0,6,micro=twill,contact=.25)
    stitch(C,[(584,330),(584,680),(584,1028)],NAHT,1,6,4,.9);stitch(C,[(616,330),(616,680),(616,1028)],NAHT,1,6,4,.9)
    part(C,mask([(660,480,1),(748,480,1),(748,580,1),(704,604,1),(660,580,1)],W,H,False),WEISS,f*0,6,micro=twill,contact=.18)
    for s in(1,-1):
        k=[(502,182,1),(470,240),(480,318,1),(560,372,1),(602,312,1),(540,262)];part(C,mask(k if s>0 else mir(k,c),W,H),WEISS*1.02,f*0,12,micro=twill,contact=.4)
    for y in(330,460,590,720,850,970):
        r=np.zeros((H,W),np.uint8);cv2.circle(r,(600,y),9,255,-1,cv2.LINE_AA);part(C,r.astype(np.float32)/255,WEISS*.86,f*0,6,contact=.5)
    save(C,'stoff-shirt')
def mantel():
    # Offen getragen: In der Mitte bleibt frei, was darunter liegt.
    H2=1500;C=new(W,H2);c=600;tw=(noise(W,H2,.9,2.4,1)+noise(W,H2,2.4,.9,2))*.016
    f=folds(W,H2,[(430,420,470,700,30,.4),(770,420,730,700,30,.4),(440,1340,470,900,40,.4),(760,1340,730,900,40,.4)])+noise(W,H2,70,100,5)*2
    part(C,mask([(490,196,1),(600,166),(710,196,1),(690,226,1),(600,204),(510,226,1)],W,H2),WEISS*.8,f*0,10,micro=tw,contact=0)
    sl=[(420,258,1),(330,310),(276,480),(236,760),(212,980),(206,1090,1),(262,1108),(322,1096,1),(352,900),(396,700),(446,500,1)]
    for s,P in((1,sl),(-1,mir(sl,c))):
        h=folds(W,H2,[(c-s*235,430,c-s*335,570,24,.5),(c-s*230,600,c-s*350,740,24,.5)])
        part(C,mask(P,W,H2),WEISS,h,46,micro=tw);e=[(214,1040),(266,1056),(330,1044)];stitch(C,e if s>0 else [(2*c-x,y) for x,y in e],NAHT,1,6,4,.9)
    L=[(492,204,1),(446,228),(404,258,1),(422,420),(414,700),(396,1100),(376,1380,1),(440,1396),(512,1392,1),(528,900),(524,560),(516,300)]
    for s in(1,-1):
        g=(lambda P:P) if s>0 else (lambda P:mir(P,c))
        part(C,mask(g(L),W,H2),WEISS,f,44,micro=tw,contact=.4)
        part(C,mask(g([(420,880,1),(506,868,1),(508,900,1),(422,914,1)]),W,H2,False),WEISS,f*0,8,micro=tw,contact=.3)
        part(C,mask(g([(492,186,1),(446,300,1),(412,430,1),(458,444,1),(446,492,1),(536,740,1),(540,520),(520,330)]),W,H2),WEISS*1.02,f*0,14,micro=tw,contact=.4)
    for y in(800,950,1100):
        r=np.zeros((H2,W),np.uint8);cv2.circle(r,(698,y),14,255,-1,cv2.LINE_AA);part(C,r.astype(np.float32)/255,WEISS*.72,f*0,9,contact=.5)
    save(C,'stoff-coat')
def kurz():
    C=new(W,H);f=folds(W,H,[(500,300,430,620,34,.4),(700,300,770,620,34,.4),(600,440,520,620,30,.5),(600,440,680,620,30,.5)])+noise(W,H,60,80,5)*2
    part(C,mask([(400,190,1),(600,206),(800,190,1),(790,240),(600,250),(410,240)],W,H),WEISS*.72,f*0,8,contact=0,gain=.5)
    L=[(396,196,1),(600,222,1),(606,470,1),(560,800,1),(420,806),(276,776,1),(318,520),(366,320)]
    for P in(mir(L,600),L): part(C,mask(P,W,H),WEISS,f,36,micro=twill,contact=.25)
    part(C,mask([(394,194,1),(600,220),(806,194,1),(816,252,1),(600,280),(384,252,1)],W,H),WEISS,f*0,12,micro=twill,contact=.25)
    r=np.zeros((H,W),np.uint8);cv2.circle(r,(600,250),13,255,-1,cv2.LINE_AA);part(C,r.astype(np.float32)/255,WEISS*.75,f*0,8,contact=.4)
    for s in(1,-1):
        for e in([(376,300),(400,350),(330,400)],[(284,744),(420,774),(560,768)]): stitch(C,e if s>0 else [(1200-x,y) for x,y in e],NAHT,1,6,4,.9)
    stitch(C,[(622,284),(626,400),(604,470)],NAHT,1,6,4,.9);save(C,'stoff-shorts')
def chino():
    # Gerade geschnitten, schraege Taschen, glatter Bund mit Knopf, kein Umschlag, kaum Falten.
    H2=1700;C=new(W,H2);c=600;Q=lambda P:[(600+(q[0]-600)*(1.2),*q[1:]) for q in P];tw=(noise(W,H2,.8,2,1)+noise(W,H2,2,.8,2))*.011
    f=folds(W,H2,[(600,470,450,600,26,.45),(600,470,750,600,26,.45),(470,900,440,1080,30,.22),(730,900,760,1080,30,.22),(420,1420,520,1500,24,.25),(780,1420,680,1500,24,.25)])+noise(W,H2,70,130,5)*1.5
    part(C,mask(Q([(424,160,1),(600,178),(776,160,1),(768,214),(600,226),(432,214)]),W,H2),WEISS*.7,f*0,8,contact=0,gain=.5)
    L=[(418,168,1),(600,194,1),(612,470,1),(592,620),(580,1000),(570,1590,1),(480,1602),(390,1590,1),(352,1000),(350,620),(376,360)]
    for P in(mir(Q(L),c),Q(L)): part(C,mask(P,W,H2),WEISS,f,40,micro=tw,contact=.25)
    part(C,mask(Q([(416,164,1),(600,190),(784,164,1),(794,232,1),(600,258),(406,232,1)]),W,H2),WEISS*1.01,f*0,11,micro=tw,contact=.28)
    for x in(444,756): part(C,mask([(x-9,170,1),(x+9,170,1),(x+9,250,1),(x-9,250,1)],W,H2,False),WEISS*1.03,f*0,6,contact=.4)
    r=np.zeros((H2,W),np.uint8);cv2.circle(r,(600,224),13,255,-1,cv2.LINE_AA);part(C,r.astype(np.float32)/255,WEISS*.72,f*0,8,contact=.4)
    for s in(1,-1):
        g=lambda P:Q([(x if s>0 else 1200-x,y) for x,y in P])
        crease(C,g([(456,250),(418,330),(382,420)]),5,.42,1.6,(70,72,76));stitch(C,g([(470,254),(432,336),(396,426)]),NAHT,1,6,4,.9)
        stitch(C,g([(394,1562),(480,1574),(566,1562)]),NAHT,1,6,4,.9)
    crease(C,[(600,262),(604,380),(608,470)],4,.4,1.6,(80,82,86));stitch(C,[(634,262),(640,390),(610,462)],NAHT,1,6,4,.9);save(C,'stoff-chino')
def stoffhose():
    # Weiter und fliessend: Buegelfalte bis zum Saum, Bundfalten, langer glatter Bund ohne Naehte.
    H2=1700;C=new(W,H2);c=600;Q=lambda P:[(600+(q[0]-600)*(1.32-.2*min(max(q[1]-250,0)/900,1)),*q[1:]) for q in P];tw=(noise(W,H2,.7,1.6,1)+noise(W,H2,1.6,.7,2))*.008
    f=noise(W,H2,90,200,5)*1.4+folds(W,H2,[(600,500,480,640,30,.3),(600,500,720,640,30,.3)])
    part(C,mask(Q([(436,150,1),(600,166),(764,150,1),(758,200),(600,212),(442,200)]),W,H2),WEISS*.68,f*0,8,contact=0,gain=.5)
    L=[(430,156,1),(600,180,1),(608,500,1),(598,800),(592,1200),(588,1600,1),(450,1614),(312,1600,1),(330,1100),(344,700),(376,400)]
    for s,P in((-1,mir(Q(L),c)),(1,Q(L))):
        k=Q([(c-s*112,250),(c-s*122,700),(c-s*138,1150),(c-s*146,1600)])
        m=mask(P,W,H2);xk=np.interp(yy2(H2)[:,0],[p[1] for p in k],[p[0] for p in k])[:,None]
        ridge=np.clip(1-np.abs(xx2(H2)-xk)/42,0,1)**1.5*13*np.clip((yy2(H2)-250)/160,0,1);ridge=ridge.astype(np.float32)
        part(C,m,WEISS,f+ridge,46,micro=tw,contact=.25);crease(C,k,3,.30,1.4,(96,98,102))
        for d in(0,34): crease(C,Q([(c-s*(96-d),250),(c-s*(100-d),310),(c-s*(106-d),380-d)]),3,.34,1.6,(90,92,96))
        crease(C,Q([(c-s*142,250),(c-s*170,330),(c-s*196,440)]),4,.34,1.6,(80,82,86))
    part(C,mask(Q([(428,152,1),(600,176),(772,152,1),(780,236,1),(600,260),(420,236,1)]),W,H2),WEISS*1.01,f*0,11,micro=tw,contact=.25)
    crease(C,[(600,264),(604,390),(608,500)],4,.34,1.6,(84,86,90));part(C,mask([(588,196,1),(640,192,1),(652,214,1),(640,236,1),(588,240,1)],W,H2,False),WEISS*1.02,f*0,6,contact=.4)
    save(C,'stoff-trousers')
yy2=lambda H2:np.mgrid[:H2,:W][0].astype(np.float32)
xx2=lambda H2:np.mgrid[:H2,:W][1].astype(np.float32)
def rock():
    C=new(W,H);f=folds(W,H,[(520,300,430,1000,30,.8),(590,300,580,1000,34,.7),(670,300,760,1000,30,.8),(470,320,330,1000,26,.6),(730,320,880,1000,26,.6)])+noise(W,H,50,140,3)*2
    part(C,mask([(420,200,1),(600,212),(780,200,1),(770,240),(600,250),(430,240)],W,H),WEISS*.72,f*0,8,contact=0,gain=.5)
    part(C,mask([(416,206,1),(600,226),(784,206,1),(830,480),(900,960,1),(600,1010),(300,960,1),(370,480)],W,H),WEISS,f,40,micro=twill)
    part(C,mask([(414,202,1),(600,222),(786,202,1),(796,264,1),(600,288),(404,264,1)],W,H),WEISS,f*0,12,micro=twill,contact=.22)
    stitch(C,[(306,934),(600,984),(894,934)],NAHT,1,6,4,.9);save(C,'stoff-skirt')
def schuhe(name,glatt):
    # Ein Paar gerade von oben, Spitzen nach unten.
    C=new(W,H);fl=noise(W,H,30,30,4)*.8;mi=twill if not glatt else noise(W,H,3,3,8)*.012
    for s in(1,-1):
        g=(lambda P:P) if s>0 else (lambda P:mir(P,600))
        so=[(470,250),(392,290),(356,430),(362,600),(330,780),(352,930),(446,990),(544,930),(574,780),(560,600),(572,430),(546,290)]
        part(C,mask(g(so),W,H),WEISS*(1.0 if not glatt else .5),fl*0,16,contact=.45)
        ob=[(470,262),(404,300),(370,430),(376,600),(346,780),(368,914),(446,966),(530,914),(558,780),(546,600),(558,430),(534,300)]
        part(C,mask(g(ob),W,H),WEISS,fl,54,micro=mi,contact=0)
        part(C,mask(g([(468,284),(418,318),(400,430),(420,528),(470,548),(522,528),(538,430),(522,318)]),W,H),WEISS*.60,fl*0,14,contact=0,gain=.7)
        part(C,mask(g([(468,310),(436,336),(424,430),(438,500),(470,512),(504,500),(516,430),(504,336)]),W,H),WEISS*.76,fl*0,20,contact=0,gain=.5)
        if glatt:
            part(C,mask(g([(384,560,1),(470,590),(546,560,1),(556,660,1),(470,690),(366,660,1)]),W,H),WEISS*1.0,fl*0,14,micro=mi,contact=.4)
            stitch(C,[(x if s>0 else 1200-x,y) for x,y in((372,690),(392,840),(452,886),(516,840),(550,690))],NAHT,2,8,5,.9)
        else:
            part(C,mask(g([(434,470,1),(506,470,1),(514,690),(468,724),(424,690)]),W,H),WEISS*1.0,fl*0,14,micro=mi,contact=.35)
            for i,y in enumerate((556,596,636,676)):
                part(C,mask(g([(414,y-8,1),(526,y-14,1),(528,y+4,1),(416,y+10,1)]),W,H,False),WEISS*1.03,fl*0,7,contact=.5)
            stitch(C,[(x if s>0 else 1200-x,y) for x,y in((352,800),(400,770),(456,786),(516,770),(556,800))],NAHT,2,8,5,.9)
    save(C,name)
def schal():
    C=new(W,H);u=folds(W,H,[(520,520,500,1080,24,.6),(570,520,565,1080,20,.5),(690,470,720,900,22,.6),(740,470,770,900,18,.5)])+noise(W,H,30,60,3)*1.6
    ri=rib(xx,16,.22)
    part(C,mask([(440,300),(480,200),(600,160),(720,200),(760,300),(700,380),(600,400),(500,380)],W,H),WEISS*.7,u*0,20,micro=ri,contact=0)
    for P,y in(([(650,400,1),(760,380,1),(806,900,1),(676,916,1)],908),([(480,430,1),(600,450,1),(600,1060,1),(450,1052,1)],1056)):
        x0,x1=P[3][0],P[2][0]
        for x in range(x0+6,x1-2,13): 
            m=np.zeros((H,W),np.uint8);cv2.line(m,(x,y-10),(x+(x%5)-2,y+52),255,6,cv2.LINE_AA);part(C,m.astype(np.float32)/255,WEISS*.97,u*0,4,contact=.2)
        part(C,mask(P,W,H),WEISS,u,36,micro=ri,contact=.4)
    ring=mask([(410,300),(440,190),(600,130),(760,190),(790,300),(740,430),(600,500),(460,430)],W,H)*(1-mask([(490,290),(520,230),(600,206),(680,230),(710,290),(670,336),(600,352),(530,336)],W,H))
    an=np.arctan2(yy-270,xx-600);rad=np.hypot(xx-600,(yy-280)*1.05);w=np.sin(rad/13+an*.7)*2.4
    part(C,ring,WEISS,w,46,micro=rib(rad,14,.16),contact=.4);save(C,'stoff-scarf')
def armband():
    C=new(W,H);m=np.zeros((H,W),np.uint8);cv2.ellipse(m,(600,600),(330,330),0,0,360,255,54,cv2.LINE_AA)
    part(C,m.astype(np.float32)/255,WEISS*.95,np.zeros((H,W),np.float32),27,contact=0,gain=2.6);save(C,'stoff-ring')
def hose(quelle):
    # Aus dem Jeansfoto: Farbe und grosse Schatten weg, Naehte und Falten bleiben.
    im=cv2.imread(str(quelle),-1).astype(np.float32);a=im[...,3]/255;g=im[...,:3]@np.array([.114,.587,.299],np.float32)
    s=22;soft=cv2.GaussianBlur(g*a,(0,0),s)/np.maximum(cv2.GaussianBlur(a,(0,0),s),.02);med=np.median(g[a>.9])
    n=np.clip(g/np.maximum(med**.3*soft**.7,1),0,2.2);n=1+(n-1)*.5;n=np.clip(n*.95,.3,1.05)
    FERTIG['stoff-jeans']=np.dstack([np.clip(n[...,None]*WEISS,0,255),im[...,3]]).astype(np.uint8)
def mild(im,k=.6,s=16):
    # Harte Falten eines Fotos mildern, Farbe und Webart bleiben.
    a=im[...,3].astype(np.float32)/255;g=im[...,:3].astype(np.float32).max(2)+1
    soft=cv2.GaussianBlur(g*a,(0,0),2.5)/np.maximum(cv2.GaussianBlur(a,(0,0),2.5),.02);wide=cv2.GaussianBlur(g*a,(0,0),s*2.5)/np.maximum(cv2.GaussianBlur(a,(0,0),s*2.5),.02)
    out=im.copy();out[...,:3]=np.clip(im[...,:3]*np.clip((wide/np.maximum(soft,1))**k,.7,2.2)[...,None],0,255);return out
def alle(jeans=None):
    shirt();pullover();kleid();muetze();tasche()
    shirt('stoff-tee',False);pullover('stoff-knit',WEISS);kleid('stoff-dress',WEISS,NAHT);tasche('stoff-bag',WEISS*.68,(150,156,162))
    hemd();mantel();kurz();chino();stoffhose();rock();schuhe('stoff-sneaker',False);schuhe('stoff-loafer',True);schal();armband()
    if jeans: hose(jeans)
    return FERTIG
if __name__=='__main__':
    sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent));import bilder
    jeans=sys.argv[1] if len(sys.argv)>1 else None   # freigestelltes Foto einer Hose, daraus wird stoff-jeans
    for name,bild in alle(jeans).items(): bilder.write(name,bild)
