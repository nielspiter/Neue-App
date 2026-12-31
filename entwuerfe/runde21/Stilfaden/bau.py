import re,pathlib
D=pathlib.Path(__file__).parent
STAT=re.search(r"STAT='''(.*?)'''",open('/tmp/ez/_hb18.py').read(),re.S)[1]
CSS='''*{box-sizing:border-box;margin:0}body{width:%dpx;height:%dpx;position:relative;overflow:hidden;background:#fff;color:#1A1A1A;font:400 17px/22px Inter;letter-spacing:-.2px;-webkit-font-smoothing:antialiased}
.st{height:54px;position:relative}.st b{position:absolute;left:48px;top:17px;font:600 17px/22px Inter}.st i{position:absolute;left:147px;top:12px;width:126px;height:37px;border-radius:19px;background:#000}.st svg{position:absolute;right:30px;top:22px}
.a{position:absolute}.m{color:#62656B}.s{font-size:15px;line-height:20px}.b{font-weight:600}.n{white-space:nowrap}
.h{font:600 30px/36px "Inter Display",Inter;letter-spacing:-.6px}
.rd{width:44px;height:44px;border-radius:22px;background:#F2F3F5;display:grid;place-items:center}
.btn{height:56px;border-radius:28px;background:#1A1A1A;color:#fff;font-weight:600;display:grid;place-items:center}
.tab{position:absolute;left:21px;right:21px;height:62px;border-radius:31px;background:#fff;box-shadow:0 6px 28px rgba(0,0,0,.13);display:flex;padding:4px;font-size:13px;line-height:15px;font-weight:500}
.tab div{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;border-radius:27px}.tab .on{background:#EDEDEE;font-weight:600}
svg{fill:none;stroke-linecap:round;stroke-linejoin:round}.st svg{fill:currentColor}
@media(max-height:700px){.st{height:20px}.st b{left:0;width:100%%;text-align:center;font-size:12px;line-height:20px;top:0}.st i,.st svg{display:none}.h{font-size:26px;line-height:30px}.btn{height:52px}.tab{height:56px}}'''
I=lambda p,s=22,w=1.8:f'<svg width={s} height={s} viewBox="0 0 24 24" stroke="currentColor" stroke-width={w} style="flex:none">{p}</svg>'
SW=lambda s=17:I('<path d="M7 20V4M3 8l4-4 4 4M17 4v16M13 16l4 4 4-4"/>',s,2.2)
CH=I('<path d="M6 9l6 6 6-6"/>',14,2.8)
PL='<div class=rd>'+I('<path d="M12 4.5v15M4.5 12h15"/>',22,2)+'</div>'
TAB=''.join(f'<div class="{"on" if i==0 else ""}">{I(p,25)}{t}</div>' for i,(t,p) in enumerate([('Heute','<path d="M8 4L3 7l2 4 2-1v10h10V10l2 1 2-4-5-3a4 4 0 0 1-8 0z"/>'),('Schrank','<path d="M12 9V8a2 2 0 1 0-2-2M12 9l9 7H3z"/>'),('Bilanz','<rect x=4 y=5 width=16 height=15 rx=2.5 /><path d="M4 9.5h16M8 3v3M16 3v3"/>'),('Ich','<circle cx=12 cy=8 r=4 /><path d="M4.5 21c.6-4.3 3.6-6.5 7.5-6.5s6.9 2.2 7.5 6.5"/>')]))
def tw(d,w=3.4):
    return (f'<path d="{d}" stroke="#000" stroke-opacity=.18 stroke-width={w} transform="translate(1 2.4)" filter="url(#s)"/><path d="{d}" stroke="#C81F22" stroke-width={w} />'
      f'<path d="{d}" stroke="#7E0F12" stroke-opacity=.5 stroke-width={w} stroke-dasharray=".8 2.8" stroke-linecap=butt /><path d="{d}" stroke="#F0504A" stroke-width=1.5 stroke-dasharray="1.5 2.1" stroke-linecap=butt />')
def needle(x,y,l,ang):
    return f'<g transform="translate({x:.1f} {y:.1f}) rotate({ang})"><path fill-rule=evenodd d="M0 0C0-2.6 5-4 11-4C25-4 {l*.6:.0f}-2 {l} 0C{l*.6:.0f} 2 25 4 11 4C5 4 0 2.6 0 0zM3 0C3 2.6 18 2.6 18 0C18-2.6 3-2.6 3 0z" fill="url(#st)" stroke="#4A4F58" stroke-width=.6 /></g>'
hole=lambda x,y:f'<ellipse cx={x:.1f} cy={y:.1f} rx=2.6 ry=2.2 fill="#1b1f2a" fill-opacity=.55 />'
def fig(cx,top,f,w,h,tail):
    X=lambda v:cx+v*f; Y=lambda v:top+v*f
    img=f'<img class=a src=bild/teil-jeans.png style="left:{X(-63):.1f}px;top:{Y(217):.1f}px;height:{316*f:.1f}px"><img class=a src=bild/teil-hemd.png style="left:{X(-106):.1f}px;top:{top}px;height:{248*f:.1f}px">'
    p=lambda *c:f'M{X(c[0]):.1f} {Y(c[1]):.1f}C'+' '.join(f'{X(c[i]):.1f} {Y(c[i+1]):.1f}' for i in(2,4,6))
    left=f'M-10 {Y(126):.1f}C{X(-110):.1f} {Y(98):.1f} {X(-90):.1f} {Y(104):.1f} {X(-62):.1f} {Y(118):.1f}'
    x,y,l,an=tail; sx,sy=X(44),Y(410)
    t=f'M{sx:.1f} {sy:.1f}C{sx+(x-sx)*.35:.1f} {sy+30*f:.1f} {x-26*f:.1f} {y+14*f:.1f} {x+10:.1f} {y-1:.1f}'
    svg=f'<svg class=a style="left:0;top:0;pointer-events:none" width={w} height={h}><defs><filter id=s x=-30% y=-60% width=160% height=220%><feGaussianBlur stdDeviation=1.2 /></filter><linearGradient id=st x2=0 y2=1><stop stop-color="#5C626B"/><stop offset=.34 stop-color="#D3D7DD"/><stop offset=.6 stop-color="#8A909A"/><stop offset=1 stop-color="#3E434B"/></linearGradient></defs>{hole(X(-62),Y(118))}{hole(X(56),Y(206))}{hole(X(46),Y(276))}{hole(sx,sy)}{tw(left)}{tw(p(56,206,125,196,130,284,46,276))}{needle(x,y,l,an)}{tw(t)}</svg>'
    return img+svg
def chrome(se,btn):
    return f'<div class="a" style="left:24px;right:24px;top:{514 if se else 756}px">{btn}</div><div class=tab style="top:{590 if se else 829}px">{TAB}</div>'
def head(se,title):
    y=22 if se else 60
    return f'<div class="a m n" style="left:24px;top:{y}px;height:44px;display:flex;align-items:center;gap:6px">Freitag, mild, Alltag {CH}</div><div class=a style="right:24px;top:{y+(2 if se else 0)}px">{PL}</div><div class="a h" style="left:24px;top:{y+(42 if se else 48)}px">{title}</div>'
def a(se,w,h):
    f=.715 if se else 1.075; cx=112 if se else 146; top=108 if se else 164; lx=226 if se else 284
    lab=lambda y,n:f'<div class=a style="left:{lx}px;top:{y:.0f}px"><div class=b>{n}</div><div class="s m n" style="display:flex;align-items:center;gap:5px;height:{30 if se else 34}px">{SW(15)}Tauschen</div></div>'
    btn='<div style="display:flex;align-items:center;gap:8px"><div class="b n" style="flex:none;width:%dpx">Andere Kombi</div><div class=btn style="flex:1">Trage ich heute</div></div>'%(122 if se else 134)
    return head(se,'Für heute vorgemerkt')+fig(cx,top,f,w,h,(cx+(92 if se else 122),top+(478 if se else 476)*f,96 if se else 112,-10))+lab(top+62*f,'Hellblaues<br>Hemd')+lab(top+306*f,'Dunkle<br>Jeans')+chrome(se,btn)
def b(se,w,h):
    f=.625 if se else .955; cx=94 if se else 130; top=(152 if se else 216)
    lx=208 if se else 268; cw=w-24-lx
    def alt(y,img,ih,n):
        return f'<div class=a style="left:{lx}px;width:{cw}px;top:{y}px"><img src=bild/{img}.png style="height:{ih}px;display:block;margin:0 auto"><div class="s b" style="display:flex;gap:6px;justify-content:center;align-items:center;margin-top:{4 if se else 8}px">{SW(15)}<span>{n}</span></div></div>'
    y=22 if se else 60
    return head(se,'Hellblaues Hemd<br>Dunkle Jeans')+f'<div class="a m s" style="left:24px;top:{y+(102 if se else 124)}px">Für heute vorgemerkt</div>'+fig(cx,top,f,w,h,(cx+(62 if se else 88),top+(512 if se else 496)*f,84 if se else 104,-8))+f'<div class="a s m n" style="left:{lx}px;width:{cw}px;text-align:center;top:{top-(6 if se else -10)}px">Tauschen gegen</div>'+alt(top+(22 if se else 40),'teil-pullover',92 if se else 128,'Strickpullover')+alt(top+(142 if se else 214),'teil-chino',98 if se else 152,'Dunkelblaue<br>Chino')+chrome(se,'<div class=btn>Trage ich heute</div>')
for n,g in(('a',a),('b',b)):
    for se in(0,1):
        w,h=(375,667) if se else(420,912)
        (D/f'{n}{"-se" if se else ""}.html').write_text(f'<!doctype html><html lang=de><meta charset=utf-8><title>Stilfaden {n}</title><style>{CSS%(w,h)}</style><body>{STAT}{g(se,w,h)}</body></html>')
