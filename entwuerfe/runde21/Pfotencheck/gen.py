import math,os
D=os.path.dirname(os.path.abspath(__file__))
def ic(p,s=20,w=2):return f'<svg width={s} height={s} viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width={w} stroke-linecap=round stroke-linejoin=round>{p}</svg>'
X=ic('<path d="M5 5l14 14M19 5L5 19"/>');TEL=ic('<path d="M6 3h3l2 5-2.500 2a12 12 0 0 0 5.500 5.500L16 13l5 2v3a3 3 0 0 1-3 3A15 15 0 0 1 3 6a3 3 0 0 1 3-3z"/>',21,1.8);CH=ic('<path d="M9 5l7 7-7 7"/>',18,2.2)
CSS='''@font-face{font-family:I;src:url(quelle/Inter-Variable.ttf);font-weight:100 900}*{box-sizing:border-box;margin:0;padding:0}
body{position:relative;overflow:hidden;background:#fff;color:#10233A;font:17px/23px I;letter-spacing:-.3px}
.a{position:absolute}.p{position:absolute;left:24px;right:24px}h1{font-weight:600;letter-spacing:-1px}.b{font-weight:600}.m{color:#56677C;font-size:15px;line-height:20px}
.x{position:absolute;left:24px;width:44px;height:44px;border-radius:22px;background:#F1F5F9;display:flex;align-items:center;justify-content:center;box-shadow:0 0 0 2px #fff}
.k{height:54px;border-radius:27px;background:#1467C8;color:#fff;font-weight:600;display:flex;align-items:center;justify-content:center;gap:9px}
.t{height:44px;color:#1467C8;font-weight:600;display:flex;align-items:center;justify-content:center}
.r{color:#CC2B2B;font-weight:600}.w{display:flex;flex-direction:column;gap:4px}.row{display:flex;justify-content:space-between;align-items:center;font-weight:600;height:44px}
.se{font-size:16px;line-height:21px}.home{position:absolute;left:50%;margin-left:-70px;bottom:8px;width:140px;height:5px;border-radius:3px;background:#10233A}'''
def wrap(name,W,H,body):
    se=H<700
    bar=f'<img class=a style="left:0;top:0;width:{W}px" src=quelle/leiste-{"se" if se else "air"}.png>'
    open(f'{D}/{name}.html','w').write(f'<!doctype html><html lang=de><meta charset=utf-8><style>{CSS}body{{width:{W}px;height:{H}px}}</style><body class="{"se" if se else ""}">{body}{bar}{"" if se else "<div class=home></div>"}')
WARN='''<div class=w><div class=r>Sofort zum Tierarzt, wenn eins zutrifft</div><div>Die Stelle eitert, blutet oder wächst schnell.</div><div>Dein Hund belastet die Pfote nicht mehr.</div></div>'''
def foot(se):
    return f'<div class=p style="bottom:{4 if se else 26}px"><div class=k>{TEL}Praxis anrufen</div><div class=t style="height:{38 if se else 46}px">In der Akte ansehen</div></div>'
def a(W,H):
    se=H<700;top=20 if se else 62;ph=226 if se else 322;R=W*.66;cx=W/2;by=top+ph-10;cy=by-R
    def pt(d,r=R):t=math.radians(d);return cx+r*math.sin(t),cy+r*math.cos(t)
    # vier gleich breite Stufen auf dem unteren Bogen
    edge=math.degrees(math.asin(min(1,(W/2+6)/R)));
    xs=[-W/2-6,-W/4,0,W/4,W/2+6];an=[math.degrees(math.asin(x/R)) for x in xs]
    def arc(i,g=1.1):
        a0=an[i]+(g if i else 0);a1=an[i+1]-(g if i<3 else 0);x0,y0=pt(a0);x1,y1=pt(a1)
        return f'M{x0:.1f} {y0:.1f}A{R} {R} 0 0 0 {x1:.1f} {y1:.1f}'
    s=f'<svg class=a style="left:0;top:0" width={W} height={H}><defs><clipPath id=c><path d="M0 {top}H{W}V{H}H0z" /></clipPath><clipPath id=l><circle cx={cx} cy={cy} r={R-5} /></clipPath></defs>'
    iw=(560 if not se else 450);ih=iw*903/1200;fx,fy=640/1200,300/903
    ty=top+ph*(.46 if not se else .44);ix=min(0,max(W-iw,cx-iw*fx));iy=min(top,max(by-ih,ty-ih*fy))
    s+=f'<g clip-path=url(#c)><g clip-path=url(#l)><image href=quelle/demo-pfote-befund.jpg x={ix} y={iy} width={iw} height={ih} /></g>'
    for i in (0,2,3,1): s+=f'<path d="{arc(i)}" fill=none stroke="{"#E39A00" if i==1 else "#CBD5E1"}" stroke-width={14 if i==1 else 7} />'
    s+='</g>'
    for i,n in enumerate(['Beobachten','Bald','Heute','Sofort']):
        mx=(max(0,cx+xs[i])+min(W,cx+xs[i+1]))/2;d=math.degrees(math.asin((mx-cx)/R));y=pt(d)[1]+(28 if i==1 else 25)
        if i in(0,3): mx=W/8+3 if i==0 else W*7/8+4;e=mx+(44 if i==0 else -28);y=cy+math.sqrt(R*R-(e-cx)**2)+22
        s+=f'<text x={mx:.1f} y={y:.1f} text-anchor=middle font-family=I font-size={17 if i==1 else 14} letter-spacing=-.3 font-weight={700 if i==1 else 500} fill="{"#10233A" if i==1 else "#56677C"}">{n}</text>'
    s+='</svg>'
    y=by+(40 if se else 46)
    more=f'<div class=row style="margin-top:{0 if se else 8}px">Bis zum Termin{CH}</div>'
    return s+f'''<div class=x style="top:{top+8}px">{X}</div><div class=p style="top:{y}px"><h1 style="font-size:{27 if se else 34}px;line-height:{32 if se else 40}px">In den nächsten Tagen<br>zum Tierarzt</h1>
<div style="margin-top:{6 if se else 10}px">Gerötete Haut zwischen den Ballen. Schmerz zeigt ein Foto nicht.</div><div style="height:{9 if se else 18}px"></div>{WARN}<div class=m style="margin-top:{7 if se else 14}px">Einschätzung nach Foto, keine Diagnose.</div>{more}</div>'''+foot(se)
def b(W,H):
    se=H<700;top=20 if se else 62
    hy=top+(56 if se else 64);fs,lh=(27,32) if se else (34,40)
    sy=hy+2*lh+(10 if se else 16);sh=262 if se else 336;L=150 if se else 196
    s=(sh+(16 if se else 26))/1399;s=(sh-(14 if se else 22))/1399
    ox=W-(14 if se else 12)-882*s;oy=sy+sh-(4 if se else 10)-1467*s
    px,py=ox+499*s,oy+1415*s
    lx=24+L/2;ly=sy+(12 if se else 20)+L/2
    dx,dy=px-lx,py-ly;n=math.hypot(dx,dy);ux,uy=dx/n,dy/n;rr=13 if se else 17
    q=f'<svg class=a style="left:0;top:0" width={W} height={H}><rect y={sy} width={W} height={sh} fill="#F1F5F9"/><image href=quelle/demo-hund-frei.webp x={ox} y={oy} width={1024*s} height={1536*s} />'
    x1,y1,x2,y2=lx+ux*L/2,ly+uy*L/2,px-ux*rr,py-uy*rr
    for c,w in (('#fff',7),('#E39A00',3)): q+=f'<path d="M{x1} {y1}L{x2} {y2}" stroke="{c}" stroke-width={w} />'
    q+=f'<circle cx={px} cy={py} r={rr} fill=none stroke=#fff stroke-width=9 /><circle cx={px} cy={py} r={rr} fill=none stroke="#E39A00" stroke-width=4.500 />'
    iw=L*1.75;ih=iw*903/1200
    q+=f'<clipPath id=l><circle cx={lx} cy={ly} r={L/2-8} /></clipPath><circle cx={lx} cy={ly} r={L/2+2} fill=#fff /><circle cx={lx} cy={ly} r={L/2-3} fill=#fff stroke="#E39A00" stroke-width=6 /><image clip-path=url(#l) href=quelle/demo-pfote-befund.jpg x={lx-iw*.53} y={min(ly-L/2,ly-ih*.38)} width={iw} height={ih} /></svg>'
    cap=f'<div class=a style="left:24px;width:{L+(2 if se else -10)}px;top:{ly+L/2+(7 if se else 14)}px"><div class=b>Gerötete Haut zwischen den Ballen</div></div>'
    y=sy+sh+(9 if se else 18)
    return f'''<div class=x style="top:{top+6}px">{X}</div><div class="a b" style="left:82px;top:{top+17}px">Bello, Pfote links</div><h1 class=p style="top:{hy}px;font-size:{fs}px;line-height:{lh}px">In den nächsten Tagen<br>zum Tierarzt</h1>{q}{cap}<div class=p style="top:{y}px">{WARN}<div class=m style="margin-top:{7 if se else 14}px">Einschätzung nach Foto, keine Diagnose. Schmerz zeigt ein Foto nicht.</div>{"" if se else f'<div class="row r" style="margin-top:6px">Notdienst in der Nähe finden{CH}</div>'}</div>'''+foot(se)
for n,f in (('a',a),('b',b)):
    wrap(n,420,912,f(420,912));wrap(n+'-se',375,667,f(375,667))
