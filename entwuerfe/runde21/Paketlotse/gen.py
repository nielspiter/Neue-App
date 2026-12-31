import math
CSS='''@font-face{font-family:I;src:url(Inter-Variable.ttf);font-weight:100 900}*{box-sizing:border-box;margin:0;padding:0}
body{font-family:I,Inter,sans-serif;background:#fff;color:#10151F;overflow:hidden;position:relative;letter-spacing:-.012em;-webkit-font-smoothing:antialiased}
.a{position:absolute;white-space:nowrap}.b{position:absolute;display:flex;align-items:center;justify-content:center;background:#10151F;color:#fff;border-radius:99px;font-weight:600;font-size:17px}svg{position:absolute;left:0;top:0}img{position:absolute;left:0;top:0;width:100%}'''
INK='#10151F';MU='#586273';NB='#33415C';TAPE='#FF6A4D';TAPEV='#F0552F'
def t(x,y,s,size=17,w=400,c=INK,right=False,ls=None):
    pos=f'right:{x}px' if right else f'left:{x}px'
    l=f';letter-spacing:{ls}em' if ls else ''
    return f'<div class=a style="{pos};top:{y}px;font-size:{size}px;line-height:{round(size*1.3)}px;font-weight:{w};color:{c}{l}">{s}</div>'
def poly(p,f,extra=''): return '<polygon points="'+' '.join(f'{x:.1f},{y:.1f}' for x,y in p)+f'" fill="{f}" {extra}/>'
def chev(x,y,c=NB): return f'<path d="M{x} {y-6}l6 6-6 6" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
def tape(x,y,w,h,n=7):
    f=w/n;z=6
    p=[(x,y),(x+w,y),(x+w,y+h),(x,y+h)]+[(x+(0 if i%2==0 else 5),y+h-h*i/z) for i in range(1,z)]
    return poly(p,TAPE)+''.join(f'<rect x="{x+f*i-.75:.1f}" y="{y}" width="1.5" height="{h}" fill="#fff"/>' for i in range(1,n))
def page(name,se,body,svg,title):
    W,H=(375,667) if se else (420,912)
    hy=26 if se else 66
    nav=H-(34 if se else 63); r=26
    s=f'<svg width={W} height={H} viewBox="0 0 {W} {H}">'
    s+=svg
    px=W-32;py=hy+23
    s+=f'<g fill="none" stroke="{INK}" stroke-width="1.8" stroke-linecap="round"><circle cx="{px}" cy="{py-5}" r="4.6"/><path d="M{px-8} {py+10}c0-9 16-9 16 0z" stroke-linejoin="round"/></g>'
    cx=W-24-r
    s+=f'<circle cx="{cx}" cy="{nav}" r="{r}" fill="{INK}"/><path d="M{cx-8} {nav}h16M{cx} {nav-8}v16" stroke="#fff" stroke-width="2.2" stroke-linecap="round"/></svg>'
    k=t(24,hy+13,'Donnerstag, 31. Dezember',15,400,MU)
    k+=t(24,hy+(40 if se else 52),'<span style="word-spacing:.09em">'+title+'</span>',30 if se else 34,600,ls=-.028)
    gap=(W-24-52-24)
    n=t(24,nav-11,'Sendungen',17 if not se else 16,600)+t(146 if not se else 128,nav-11,'Abholen',17 if not se else 16,400,MU)+t(241 if not se else 212,nav-11,'Retouren',17 if not se else 16,400,MU)
    open(name+'.html','w').write(f'<!doctype html><html lang=de><meta charset=utf-8><title>Pakuno {name}</title><style>{CSS}body{{width:{W}px;height:{H}px}}</style><body><img src="leiste-{"se" if se else "air"}.png" alt="">{s}{k}{n}{body}')

# ---------- a: ein echtes Paket, darunter zwei flache
def a(se):
    W=375 if se else 420
    x0=24; xr=W-24
    dx,dy=(24,32) if se else (38,50)      # Tiefe des obersten Pakets
    top=122 if se else 184                 # Hinterkante Deckel
    f0=top+dy; fh=242 if se else 326
    fr=xr-dx; s=''
    f1=f0+fh; h2=70 if se else 92; h3=56 if se else 68
    y2=f1; y3=f1+h2; end=y3+h3
    def box(y,h,v,d,e,ddx,ddy,l=x0,r=None):
        r=r or xr-ddx
        return poly([(l,y),(l+ddx,y-ddy),(r+ddx,y-ddy),(r,y)],d)+poly([(r,y),(r+ddx,y-ddy),(r+ddx,y+h-ddy),(r,y+h)],e)+poly([(l,y),(r,y),(r,y+h),(l,y+h)],v)
    # gleiche Tiefe fuer alle: eine Kante, ein Stapel
    for y,h,c in [(y3,h3,('#DCE8FC','#EDF3FE','#C6D8F6')),(y2,h2,('#B9D1FB','#D3E2FD','#9DBBF1')),(f0,fh,('#86AFF8','#A9C8FC','#6E9AEA'))]:
        s+=box(y,h,*c,dx,dy)
        s+=f'<rect x="{x0}" y="{y+h-1.5}" width="{fr-x0}" height="1.5" fill="#fff"/>' if y!=y3 else ''
    # Klebeband ueber Deckel und Vorderseite
    tw=52 if se else 62; tx=(x0+fr)/2-tw/2; th=52 if se else 76
    s+=poly([(tx,f0),(tx+dx,top),(tx+tw+dx,top),(tx+tw,f0)],'#FF8468')
    z=8; s+=poly([(tx,f0),(tx+tw,f0)]+[(tx+tw-tw*i/z,f0+th-(0 if i%2==0 else 6)) for i in range(z+1)],TAPE)
    p_=14 if se else 20; g=16 if se else 17; g2=14 if se else 15; i=x0+p_
    bh=48 if se else 54; by=f1-(16 if se else 20)-bh
    ns=40 if se else 50
    b=t(i,by-(88 if se else 112),'Laufschuhe',ns,600,ls=-.035)
    b+=t(i,by-(38 if se else 46),'mit DPD',20 if not se else 18,500)
    b+=f'<div class=b style="left:{i}px;top:{by}px;width:{fr-x0-2*p_}px;height:{bh}px">Ist angekommen</div>'
    # Abholung: eine Zeile, Band = Tage
    ty=y2+(11 if se else 17)
    b+=t(i,ty,'Winterjacke abholen',g,600)+t(W-fr+p_+15,ty+1,'noch 6 Tage',g2,600,right=True)
    s+=chev(fr-p_-7,ty+11)
    s+=tape(i,ty+(32 if se else 36),fr-x0-2*p_,14 if se else 18).replace('#fff','#B9D1FB')
    ty=y3+h3/2-11
    b+=t(i,ty,'3 weitere Pakete',g,600)+t(W-fr+p_+15,ty+1,'nächstes morgen',g2,400,right=True)
    s+=chev(fr-p_-7,ty+11)
    y=end+(18 if se else 30)
    b+=t(24,y,'Zugestellt (6)',17,400,MU); s+=chev(W-31,y+11,MU)
    page('a-se' if se else 'a',se,b,s,'Heute kommt 1 Paket')
    print('a',end)

# ---------- b: Laufband der Woche, echte Perspektive
def b(se):
    W=375 if se else 420
    cam=(3.3,8.2,-6.2); pitch=.68; yaw=-.13
    F,ox,oy=1,0,0
    def P(x,y,z):
        X,Y,Z=x-cam[0],y-cam[1],z-cam[2]
        X,Z=X*math.cos(yaw)-Z*math.sin(yaw), X*math.sin(yaw)+Z*math.cos(yaw)
        Y,Z=Y*math.cos(pitch)+Z*math.sin(pitch), -Y*math.sin(pitch)+Z*math.cos(pitch)
        return (ox+F*X/Z, oy-F*Y/Z)
    D=1.75; s='';HL=('#B9D1FB','#D3E2FD','#9DBBF1'); bw=2.5; z0=-.25; zn=6*D+z0
    ya,ye,xl=(196,592,24) if not se else (136,428,24)
    top_=P(0,1.0,5*D+.2)[1]; bot=P(bw,-.16,z0)[1]; F=(ye-ya)/(bot-top_)
    ox=xl-F*P(0,0,z0)[0] if F==1 else 0; ox=0; oy=0
    ox=xl-min(P(0,0,z0)[0],P(0,-.16,z0)[0]); oy=ya-P(0,1.0,5*D+.2)[1]
    s+=poly([P(0,0,z0),P(bw,0,z0),P(bw,0,zn),P(0,0,zn)],'#E4EDFC')
    s+=poly([P(0,0,z0),P(bw,0,z0),P(bw,-.16,z0),P(0,-.16,z0)],'#B9D1FB')
    s+=poly([P(bw,0,z0),P(bw,-.16,z0),P(bw,-.16,zn),P(bw,0,zn)],'#C6D8F6')
    for d in range(1,6):
        p,q=P(0,0,d*D+z0),P(bw,0,d*D+z0)
        s+=f'<path d="M{p[0]:.1f} {p[1]:.1f}L{q[0]:.1f} {q[1]:.1f}" stroke="#fff" stroke-width="{max(1.5,4-d*.4)}"/>'
    def box(day,w,h,dp,c):
        x=(bw-w)/2; z=day*D+z0+(D-dp)/2; X,Z=x+w,z+dp
        o=poly([P(x,h,z),P(X,h,z),P(X,h,Z),P(x,h,Z)],c[1])+poly([P(X,0,z),P(X,h,z),P(X,h,Z),P(X,0,Z)],c[2])+poly([P(x,0,z),P(X,0,z),P(X,h,z),P(x,h,z)],c[0])
        m=x+w/2;tw=w*.09
        o+=poly([P(m-tw,h,z),P(m+tw,h,z),P(m+tw,h,Z),P(m-tw,h,Z)],'#FF8468')
        n=8
        o+=poly([P(m-tw,h,z),P(m+tw,h,z)]+[P(m+tw-2*tw*i/n,h*.62+(0 if i%2==0 else .035),z) for i in range(n+1)],TAPE)
        return o,(max(P(X,h*.5,Z)[0],P(bw,0,z)[0]+(0 if day else -6)),P(X,h*.5,Z)[1])
    K=('#86AFF8','#A9C8FC','#6E9AEA')
    b_=''
    def lab(p,wann,name,x=None):
        lx=x or p[0]+24; return t(round(lx),round(p[1]-23),wann,15,400,MU)+t(round(lx),round(p[1]-3),name,17,600)
    o,p=box(5,1.5,1.0,1.0,HL); s+=o; b_+=lab(p,'Di. 5. Jan.','Stehlampe')
    o,p=box(1,1.7,.55,1.1,HL); s+=o; b_+=lab(p,'Morgen','Bücher für Lena')
    o,p=box(0,2.1,.95,1.35,K); s+=o
    q=P((bw-1.9)/2+1.9,.45,.8)
    b_+=lab((P(bw,0,z0+.5)[0]+2,P(bw,0,z0+.5)[1]-(30 if se else 34)),'Heute','DPD')
    for d,n in ((2,'Sa'),(3,'So'),(4,'Mo')):
        c=P(bw/2,0,d*D+z0+D/2); b_+=f'<div class=a style="left:{c[0]-20:.0f}px;width:40px;text-align:center;top:{c[1]-9:.0f}px;font-size:13px;line-height:18px;color:{MU}">{n}</div>'
    front=max(P(0,-.16,z0)[1],P(bw,-.16,z0)[1]); print('b',front,P(0,0,zn),P(0,0,z0),P(bw,0,z0))
    by=480 if se else 620; bh=48 if se else 54
    if se: by=450
    b_+=f'<div class=b style="left:24px;top:{by}px;width:{W-48}px;height:{bh}px">Ist angekommen</div>'
    y=by+bh+(16 if se else 26)
    b_+=t(24,y,'Winterjacke abholen',17,600)+t(46,y+1,'noch 6 Tage',15,600,right=True); s+=chev(W-31,y+11)
    s+=tape(24,y+(30 if se else 34),W-48,12 if se else 16)
    y+=(54 if se else 68)
    b_+=t(24,y,'Alle Pakete',17,400,MU); s+=chev(W-31,y+11,MU)
    page('b-se' if se else 'b',se,b_,s,'Heute: Laufschuhe')
for f in (a,b):
    for se in (0,1): f(se)
