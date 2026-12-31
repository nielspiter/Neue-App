import re
K=open('/tmp/ez/entwuerfe18/Kartenwert/a-se.html').read()
SVG=re.search(r'<svg width=78.*?</svg>',K,re.S).group(0)
CSS='''*{box-sizing:border-box;margin:0;padding:0}html,body{width:100vw;height:100vh;overflow:hidden}body{position:relative;font-family:Inter,sans-serif;-webkit-font-smoothing:antialiased;letter-spacing:-.011em;font-size:17px;line-height:22px;background:#fff;color:#14181F}
.a{position:absolute}.st{position:absolute;inset:0 0 auto;height:54px}.st b,.stse b{font-weight:600}.st b{position:absolute;left:44px;top:19px}.st i{position:absolute;left:147px;top:13px;width:126px;height:37px;border-radius:19px;background:#000}.st svg{position:absolute;right:28px;top:23px}
.stse{position:absolute;inset:0 0 auto;height:20px;font-size:12px;line-height:20px;text-align:center}.stse span{position:absolute;right:4px;top:4px;transform:scale(.8);transform-origin:right top;line-height:0}
.home{position:absolute;left:50%;margin-left:-70px;width:140px;height:5px;border-radius:3px;bottom:8px;background:#14181F}
.k{position:absolute;width:44px;height:44px;border-radius:22px;background:#F5F7FA;display:grid;place-items:center}.m{color:#5B6673;font-size:15px;line-height:20px}.b{font-weight:600}.w{font-weight:300;letter-spacing:-.045em;white-space:nowrap;font-variant-numeric:tabular-nums}
.btn{position:absolute;left:20px;right:20px;height:54px;border-radius:27px;background:#1466B8;color:#fff;font-weight:600;display:flex;align-items:center;justify-content:center;gap:10px;white-space:nowrap}
.row{position:absolute;left:20px;right:20px;height:48px;display:flex;align-items:center;gap:10px;white-space:nowrap}.row svg{margin-left:auto}
.seg{position:absolute;left:20px;right:20px;height:44px;border-radius:22px;background:#EAEEF3;display:flex;padding:3px}.seg div{display:grid;place-items:center;border-radius:19px;white-space:nowrap;color:#4B5562}.seg .on{background:#fff;color:#14181F;font-weight:600;box-shadow:0 1px 4px rgba(10,27,51,.16)}'''
X='<svg width=16 height=16 viewBox="0 0 16 16" stroke=#14181F stroke-width=1.9 stroke-linecap=round><path d="M2 2l12 12M14 2L2 14"/></svg>'
P='<svg width=18 height=4 viewBox="0 0 18 4" fill=#14181F><circle cx=2 cy=2 r=2 /><circle cx=9 cy=2 r=2 /><circle cx=16 cy=2 r=2 /></svg>'
CH='<svg width=9 height=15 viewBox="0 0 9 15" fill=none stroke=#5B6673 stroke-width=1.8 stroke-linecap=round stroke-linejoin=round><path d="M1.5 1.5l6 6-6 6"/></svg>'
def cam(c,s=22):return f'<svg width={s} height={s*.84:.1f} viewBox="0 0 24 20" fill=none stroke={c} stroke-width=1.9 stroke-linejoin=round><path d="M2 5.5h4.6L8.4 2h7.2l1.8 3.5H22V18H2z"/><circle cx=12 cy=11.3 r=4 /></svg>'
def brett(x,y,w,t,k,von=0,bis=1):
    """x,y = hintere linke Kante; t Tiefe, k Kante"""
    e=.42*t; H=t+k
    def X_(f,hinten): return (e+f*(w-2*e)) if hinten else f*w
    a,b=von,bis; g=a>0 or b<1
    s=f'<svg class=a style="left:{x}px;top:{y}px;overflow:visible" width={w} height={H+16}><defs><linearGradient id=f x1=0 y1=0 x2=0 y2=1><stop stop-color=#A9CDEF stop-opacity=.75 /><stop offset=1 stop-color=#6FACE4 /></linearGradient><linearGradient id=v x1=0 y1=0 x2=0 y2=1><stop stop-color=#2F80D0 /><stop offset=1 stop-color=#0E559E /></linearGradient><linearGradient id=h x1=0 y1=0 x2=0 y2=1><stop stop-color=#E6EAF0 /><stop offset=1 stop-color=#F3F5F8 /></linearGradient><linearGradient id=u x1=0 y1=0 x2=0 y2=1><stop stop-color=#DEE3EA /><stop offset=1 stop-color=#C6CDD7 /></linearGradient><filter id=bl x=-20% y=-200% width=140% height=500%><feGaussianBlur stdDeviation=5 /></filter></defs>'
    s+=f'<rect x={6} y={H+3} width={w-12} height=8 rx=4 fill=#0A1B33 opacity=.16 filter=url(#bl) />'
    if g: s+=f'<path d="M{e} 0H{w-e}L{w} {t}H0Z" fill=url(#h) /><rect y={t} width={w} height={k} fill=url(#u) />'
    s+=f'<path d="M{X_(a,1)} 0H{X_(b,1)}L{X_(b,0)} {t}H{X_(a,0)}Z" fill=url(#f) /><rect x={X_(a,0)} y={t} width={X_(b,0)-X_(a,0)} height={k} fill=url(#v) />'
    return s+'</svg>'
R=545/900
def vase(cx,fuss,h):
    w=h*R
    return f'<div class=a style="left:{cx-w*.33}px;top:{fuss-h*.022}px;width:{w*.72}px;height:{h*.035}px;border-radius:50%;background:#06283A;opacity:.5;filter:blur(5px)"></div><img class=a src=img/frei-vase.png style="left:{cx-w/2}px;top:{fuss-h}px;width:{w}px;height:{h}px">'
def kopf(se,titel):
    st=f'<div class=stse><b>9:41</b><span>{SVG}</span></div>' if se else f'<div class=st><b>9:41</b><i></i>{SVG}</div>'
    return f'<!doctype html><html lang=de><meta charset=utf-8><title>{titel}</title><style>{CSS}</style><body>{st}'+('' if se else '<div class=home></div>')
def T(x,y,t,c='',s=''):return f'<div class="a {c}" style="left:{x}px;top:{y}px;white-space:nowrap;{s}">{t}</div>'
def a(se):
    W=375 if se else 420;B=W-40;o=24 if se else 58
    h=kopf(se,'Estimaro Ergebnis a')+f'<div class=k style="left:20px;top:{o}px">{X}</div><div class=k style="right:20px;top:{o}px">{P}</div>'
    y=70 if se else 112;fs=52 if se else 66
    h+=T(17,y,'150–400 €','w',f'font-size:{fs}px;line-height:{fs+4}px'); y+=fs+8
    h+=T(20,y,'Keramikvase mit Blattrelief','b')+T(20,y+22,'um 1950 bis 1970','m')
    # unten
    btn=(667-14-54) if se else (912-34-54-4)
    hin=btn-(28 if se else 34); row=hin-(50 if se else 60); seg=row-(48 if se else 56); ax=seg-(28 if se else 34)
    t,k=(28,11) if se else (36,14); by=ax-6-k-t
    fuss=by+t*.62; top=y+(46 if se else 60); hv=fuss-top
    cx=20+B*(150+400)/2/600
    h+=brett(20,by,B,t,k,150/600,400/600)+vase(cx,fuss,hv)
    h+=T(20,ax,'0 €','m','font-size:13px')+f'<div class="a m" style="right:20px;top:{ax}px;font-size:13px">600 €</div>'
    h+=f'<div class="a m" style="left:{cx-80}px;width:160px;text-align:center;top:{ax}px;font-size:13px">wie auf dem Foto</div>'
    f=15 if not se else 14
    h+=f'<div class=seg style="top:{seg}px;font-size:{f}px"><div style="flex:1.25">stark beschädigt</div><div class=on style="flex:1">gebraucht</div><div style="flex:.8">sehr gut</div></div>'
    h+=f'<div class=row style="top:{row+(2 if se else 4)}px"><i style="width:9px;height:9px;border-radius:5px;background:#E0A100"></i>Nachbau möglich, Marke prüfen{CH}</div>'
    h+=T(20,hin,'Beispiel. KI-Schätzung aus Fotos, kein Gutachten.','m','font-size:13px')
    return h+f'<div class=btn style="top:{btn}px">In die Sammlung</div>'
def b(se):
    W=375 if se else 420;B=W-40;o=24 if se else 58
    h=kopf(se,'Estimaro Ergebnis b')+f'<div class=k style="left:20px;top:{o}px">{X}</div><div class=k style="right:20px;top:{o}px">{P}</div><div class=k style="right:72px;top:{o}px;width:auto;padding:0 18px;font-weight:600;font-size:15px">In die Sammlung</div>'
    y=74 if se else 118;fs=28 if se else 32
    h+=T(20,y,'Die Marke entscheidet',"b",f'font-size:{fs}px;line-height:{fs+6}px;letter-spacing:-.03em'); y+=fs+9
    h+=T(20,y,'Keramikvase mit Blattrelief, um 1950 bis 1970','m')
    btn=(667-14-54) if se else (912-34-54-4)
    hin=btn-(42 if se else 52); nz=46 if se else 60; pr=hin-(nz+8 if se else nz+18)
    t,k=(30,12) if se else (40,15); by=pr-4-k-t
    fuss=by+t*.62; top=y+(32 if se else 44); hv=min(fuss-top,395); w=hv*R
    cx=22+w/2
    h+=brett(20,by,B,t,k)+vase(cx,fuss,hv)
    h+=f'<div class="a w" style="left:18px;top:{pr}px;font-size:{nz-8}px;line-height:{nz}px">150 €</div><div class="a w" style="right:18px;top:{pr}px;font-size:{nz-8}px;line-height:{nz}px">400 €</div>'
    # Schaden: Ring genau an der Abplatzung, Text daneben
    x0,y0=cx-w/2,fuss-hv; rx,ry=x0+w*.663,y0+hv*.047; r=13
    lx=max(rx+r+12, W-20-(150 if not se else 140))
    h+=f'<svg class=a style="left:0;top:0" width={W} height=912 fill=none><circle cx={rx} cy={ry} r={r} stroke=#fff stroke-width=5 /><circle cx={rx} cy={ry} r={r} stroke=#14181F stroke-width=2 /><path d="M{rx+r+1} {ry}H{lx-6}" stroke=#14181F stroke-width=1.5 /></svg>'
    h+=f'<div class=a style="left:{lx}px;top:{ry-10}px;font-size:15px;line-height:20px"><b class=b>Abplatzung</b><br><span class=m>am oberen Rand</span></div>'
    # fehlende Marke: leerer Platz auf dem Brett neben dem Fuß
    d=76 if se else 96; mx=W-20-d/2-6; my=fuss-d/2
    h+=f'<svg class=a style="left:{mx-d/2}px;top:{my-d/2}px" width={d} height={d}><circle cx={d/2} cy={d/2} r={d/2-1.5} fill=#fff stroke=#1466B8 stroke-width=2 stroke-dasharray="5 5" /></svg><div class=a style="left:{mx-14}px;top:{my-12}px">{cam("#1466B8",28)}</div>'
    h+=f'<div class=a style="right:20px;white-space:nowrap;text-align:right;top:{my-d/2-(44 if not se else 42)}px;font-size:15px;line-height:20px"><b class=b>Nachbau möglich</b><br><span class=m>Marke ungeprüft</span></div>'
    h+=f'<div class="a m" style="left:20px;right:20px;top:{hin}px;font-size:13px;line-height:18px">Beispiel. KI-Schätzung aus Fotos, kein Gutachten.<br>Das neue Foto zählt als neue Einschätzung.</div>'
    return h+f'<div class=btn style="top:{btn}px">{cam("#fff")}Marke fotografieren</div>'
for n,f in(('a',a),('b',b)):
    for se in(0,1): open(n+('-se' if se else '')+'.html','w').write(f(se))
