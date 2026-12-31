def svg(p,s=22,w=1.9,c='currentColor'): return f'<svg width={s} height={s} viewBox="0 0 24 24" fill=none stroke="{c}" stroke-width={w} stroke-linecap=round stroke-linejoin=round>{p}</svg>'
CAM='<path d="M3 8h4l2-3h6l2 3h4v12H3z"/><circle cx=12 cy=13.5 r=3.8 />'
CH=svg('<path d="M9 5l7 7-7 7"/>',18,2.2,'#626872')
OK='<path d="M4 12.5l5 5L20 6.5"/>'
WARN='<svg width=17 height=17 viewBox="0 0 24 24"><path d="M12 2.5L23 21.5H1z" fill="#B3401F" stroke="#B3401F" stroke-width=2 stroke-linejoin=round /><path d="M12 9v6M12 18.2v.1" stroke="#fff" stroke-width=2.4 stroke-linecap=round /></svg>'
TABS=[('Rasen','<path d="M4 20h16M8 20C8 14 6.5 11 4.5 9M12 20V5M16 20c0-6 1.5-9 3.5-11"/>'),('Kalender','<rect x=4 y=5.5 width=16 height=14.5 rx=3 /><path d="M4 10.5h16M8.5 3v4M15.5 3v4"/>'),('Unkraut','<circle cx=12 cy=7.5 r=3.5 /><path d="M12 11v10M12 19c-4 0-6-2-6.5-5 3.5 0 6 1.5 6.5 5zM12 19c4 0 6-2 6.5-5-3.5 0-6 1.5-6.5 5z"/>'),('Ich','<circle cx=12 cy=12 r=9 /><circle cx=12 cy=10 r=3 /><path d="M6.5 18c1-3 10-3 11 0"/>')]
CSS='''*{box-sizing:border-box;margin:0;padding:0}html,body{width:100vw;height:100vh;overflow:hidden}body{font-family:Inter,sans-serif;color:#14171A;background:#fff;letter-spacing:-.014em;-webkit-font-smoothing:antialiased;position:relative}
.a{position:absolute}svg{display:block;flex:none}canvas{position:absolute;left:0}h1{font:600 34px/40px "Inter Display";letter-spacing:-.022em}.m{color:#626872;font-size:15px;line-height:20px}
.btn{position:absolute;left:20px;right:20px;height:54px;border-radius:27px;background:#14171A;color:#fff;font-size:17px;font-weight:600;display:flex;align-items:center;justify-content:center;white-space:nowrap}
.pill{position:absolute;background:#fff;border-radius:22px;display:flex;align-items:center;gap:8px;white-space:nowrap;font-size:15px;font-weight:600}
.row{position:absolute;left:20px;right:20px;display:flex;align-items:center;gap:8px}.row>div{flex:1}.row b{font-weight:600;font-size:17px;line-height:22px;display:block}.row p{font-size:15px;line-height:20px}
.w{color:#A33A1B;font-size:15px;line-height:20px;display:flex;gap:8px}.w svg{margin-top:1px}
.tab{position:absolute;left:0;right:0;bottom:0;display:flex;border-top:1px solid #E8EAEE;padding-top:7px;color:#5E646E;font-size:13px;line-height:16px;font-weight:600;background:#fff}.tab div{flex:1;display:flex;flex-direction:column;align-items:center;gap:2px}.tab .on{color:#14171A}'''
def page(n,body,se):
    W,H=(375,667) if se else (420,912)
    sb='<img class=a src="bild/sb-se.png" style="left:0;top:0;width:375px">' if se else '<img class=a src="bild/sb-air.png" style="left:0;top:0;width:420px">'
    tab='<div class=tab style="height:%dpx">'%(52 if se else 83)+''.join(f'<div class="{"on" if i==0 else ""}">{svg(p,24,1.8)}<span>{t}</span></div>' for i,(t,p) in enumerate(TABS))+'</div>'
    if not se: tab+='<div class=a style="bottom:8px;left:140px;width:140px;height:5px;border-radius:3px;background:#14171A"></div>'
    open(n+('-se' if se else '')+'.html','w').write(f'<!doctype html><html lang=de><meta charset=utf-8><title>Rasenrat {n}</title><style>{CSS}</style><body>{sb}{body}{tab}<script src="gras.js"></script></body></html>')
def mower(cx,cy,h): # Bild 750x450
    w=h*750/450; return f'<img class=a src="bild/MaeherQuer.png" style="left:{cx-w/2}px;top:{cy-h/2}px;width:{w}px;filter:drop-shadow(0 4px 6px rgba(0,0,0,.18))">'
def lane(y,h,m,s,W): return f'<canvas style="top:{y-26}px;width:{W}px;height:{h+26}px" data-g=\'{{"m":{m},"s":{s}}}\'></canvas>'
HG='Kinder und Tiere erst nach dem Einwässern und Abtrocknen wieder auf den Rasen.'

def a(se):
    W=375 if se else 420; t=24 if se else 60
    fs='font-size:30px;line-height:36px' if se else ''
    b=f'<div class=a style="left:20px;top:{t}px"><h1 style="{fs}">Moos ausrechen</h1><div style="font-size:17px;line-height:22px;margin-top:1px">Am Zaun, dort liegt auch Erde frei</div></div>'.replace('Am Zaun, dort liegt auch Erde frei','Am Zaun: Moos, kahle Stellen')
    b+=f'<div class=a style="right:14px;top:{t+(8 if se else 10)}px;width:44px;height:44px;display:flex;align-items:center;justify-content:center">{CH}</div>'
    py=t+(66 if se else 76); ph=226 if se else 348
    off=0.30 if se else 0.05   # Ausschnitt: Anteil oben weg
    b+=f'<div class=a style="left:0;top:{py}px;width:{W}px;height:{ph}px;background:url(bild/demo-scan.jpg) 0 {-off*W}px/{W}px {W}px"></div>'
    def mark(x,y,txt):
        X=x*W;Y=y*W-off*W+py
        return f'<div class=pill style="left:{X-17}px;top:{Y-17}px;height:34px;padding:0 13px 0 11px;border-radius:17px"><i style="width:12px;height:12px;border-radius:50%;background:#4F9120"></i>{txt}</div>'
    b+=mark(.245,.375,'Moos')+mark(.43,.70,'Lückig')
    b+=f'<div class=pill style="right:12px;top:{py+12}px;height:30px;padding:0 11px;border-radius:15px;font-size:13px">Beispiel</div>'
    b+=f'<div class=pill style="right:12px;top:{py+ph-56}px;height:44px;padding:0 16px 0 13px">{svg(CAM,21)}Neues Foto</div>'
    ly=py+ph+(12 if se else 24); lh=48 if se else 64
    # Bahn des Monats: ein Viertel gemaeht
    b+=lane(ly+(0 if se else 6),lh,W*.25+ (6 if se else 10),4,W)+mower(W*.25+(6 if se else 10),ly+lh/2+(0 if se else 6),lh*1.22)
    b+=f'<div class=pill style="right:12px;top:{ly+lh/2-17+(2 if se else 8)}px;height:34px;padding:0 13px;border-radius:17px">{"1 von 4 gemacht" if se else "September: 1 von 4 gemacht"}</div>'
    y=ly+lh+(8 if se else 22)
    b+=f'<div class=row style="top:{y}px"><div><b>Danach Schattenrasen nachsäen</b><p>200 g auf 10 m²<br>Nur ab vier Sonnenstunden am Tag</p></div>{CH}</div>'
    y+=(62+7) if se else (62+13)
    b+=f'<div class=row style="top:{y}px"><div><b>Herbstdünger bis Oktober</b><div class=w>{WARN}<span>{HG}</span></div></div>{CH}</div>'
    b+=f'<div class=btn style="bottom:{60 if se else 95}px;height:{48 if se else 54}px">Moos ausgerecht</div>'.replace('Moos ausgerecht','Erledigt')
    page('a',b,se)

def bb(se):
    W=375 if se else 420; t=24 if se else 60
    fs='font-size:30px;line-height:36px' if se else ''
    b=f'<div class=a style="left:20px;top:{t}px"><div class=m>September: 1 von 4 gemacht</div><h1 style="{fs}">Moos ausrechen</h1></div>'
    b+=f'<div class=a style="right:20px;top:{t+(6 if se else 8)}px;width:48px;height:48px;border-radius:50%;background:#F3F5F7;display:flex;align-items:center;justify-content:center">{svg(CAM,23)}</div>'
    y=t+(62 if se else 72); s=52 if se else 64
    b+=f'<div class=row style="top:{y}px;gap:12px"><img src="bild/demo-scan.jpg" style="width:{s}px;height:{s}px;border-radius:14px"><div><b>Am Zaun</b><p>Moos, kahle Stellen</p></div>{CH}</div>'
    y+=s+(20 if se else 30)
    H=[54,84,84,66] if se else [76,136,100,90]
    lanes='';lab=''
    names=[('Aerifizieren','',W+10),('','',0),('Schattenrasen nachsäen','200 g auf 10 m²<br>Nur ab vier Sonnenstunden am Tag',0),('Herbstdünger','geht bis Oktober',0)]
    for i,(n,d,m) in enumerate(names):
        h=H[i]
        if i==1:
            cx=h*.92; m=cx+4
            lanes+=lane(y,h,m,4,W); mid=mower(cx,y+h/2,h*1.12)
            lab+=mid+f'<div class=pill style="right:20px;top:{y+h/2-18}px;height:36px;padding:0 15px;border-radius:18px">Jetzt dran</div>'
        else:
            lanes+=lane(y,h,m,4+i,W)
            ic=svg(OK,18,3,'#4F9120') if i==0 else ''
            hh=36 if i==0 else (70 if i==2 else 50)
            tx=f'<div>{n}'+(f'<div style="font-weight:400;line-height:19px">{d}</div>' if d else '')+'</div>'
            lab+=f'<div class=pill style="left:20px;top:{y+h/2-hh/2}px;height:{hh}px;padding:0 10px 0 14px;border-radius:{18 if i==0 else 16}px;line-height:20px">{ic}{tx}{CH}</div>'
        y+=h
    b+=f'<div class=a style="left:0;top:{y-sum(H)+H[0]}px;width:{W}px;height:{sum(H[1:])-6}px;background:#4C8C1D"></div>'+f'<div class=a style="left:0;top:{y-sum(H)+20}px;width:{H[1]*.92}px;height:{H[0]+H[1]-20}px;background:#AFDA74"></div>'+lanes+lab
    y+=10 if se else 18
    b+=f'<div class="a w" style="left:20px;right:20px;top:{y}px">{WARN}<span><b style="font-weight:600">Herbstdünger:</b> {HG}</span></div>'
    b+=f'<div class=btn style="bottom:{60 if se else 95}px;height:{48 if se else 54}px">Erledigt</div>'
    page('b',b,se)
for se in (0,1): a(se); bb(se)
