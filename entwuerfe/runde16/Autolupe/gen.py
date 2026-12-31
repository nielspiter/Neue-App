import re,sys
D='/tmp/ez/entwuerfe16/Autolupe/';A='/home/user/wt/lupe/Apps/Autolupe/Sources/Style/'
S=open(A+'StationShape.swift',encoding='utf-8').read();K=open(A+'CarShape.swift',encoding='utf-8').read()
lay={m[1]:[l.split(' ',2) for l in (x.strip() for x in m[2].strip().split('\n'))] for m in re.finditer(r'static let (\w+) = StationLayer\.layers\("""\n(.*?)"""\)',S,re.S)}
kom=K[K.index('static let compact = CarDrawing('):K.index('static let wagon = CarDrawing(')]
car={m[1]:m[2] for m in re.finditer(r'(\w+): path\("(.*?)"\)',kom)}
crop=dict(front=(0,24,200,136),rear=(0,24,200,136),corner=(0,24,200,148),quarter=(0,24,200,142),sideCompact=(4,45,192,112),engine=(0,20,200,150),interior=(0,30,200,150),tires=(20,35,170,150),trunk=(0,10,200,165))
def cols(b):
    return dict(ink='#25323A',body=b['body'],light=b['roof'],shade=b['shade'],glass='#5C6E79',shine='rgba(255,255,255,.5)',lamp=b['lamp'],paper=b['lamp'],tail='#A7ADB0',tyre='#39444B',groove='#9AA7AE',rim='#DDE4E7',dark='#2B363D',steer='#11191E',spoke='#11191E',floor='#DBE3E6',shadow='#B7C3C8')
NEU=cols(dict(body='#E9EEF0',roof='#EDF1F3',shade='#B8BEC1',lamp='#fff'));WEISS=cols(dict(body='#F4F6F7',roof='#F6F8F8',shade='#C1C4C6',lamp='#D3E0E6'))
def sketch(g,w,h,c,mirror=False,paint=True,op=1):
    x,y,cw,ch=crop[g];inn=g in('engine','interior','tires','trunk');s=max(h/ch,w/cw) if inn else h/ch
    sl=w-200*s;l=0 if sl>0 and g=='corner' else sl if sl>0 and g=='quarter' else w/2-(x+cw/2)*s
    o=f'<svg width="{w}" height="{h}" viewBox="0 0 {w} {h}" style="display:block;opacity:{op};{"transform:scaleX(-1)" if mirror else ""}"><g transform="translate({l},{h-(y+ch)*s}) scale({s})">'
    fl=next((a[2] for a in lay[g] if a[0]=='floor'),None)
    if fl:o+=f'<rect x="-300" y="{fl.split()[2]}" width="800" height="300" fill="{c["floor"]}"/>'
    line='#7C878C' if not inn else c['ink']
    for r,st,p in lay[g]:
        f=line if r=='ink' else c[r]
        if st=='line':o+=f'<path d="{p}" fill="none" stroke="{f}" stroke-width="{dict(steer=7,spoke=6,groove=1.3).get(r,1.1)}" stroke-linecap="round" stroke-linejoin="round"/>'
        else:o+=f'<path d="{p}" fill="{f}"'+('' if st=='plain' else f' stroke="{line}" stroke-width="{1.7 if st=="strong" else 1}" stroke-linejoin="round"')+'/>'
    return o+'</g></svg>'
def top(h,c):
    f=dict(wheels='tyre',body='body',mirrors='body',roof='light',glass='glass',headlights='lamp',taillights='tail')
    o=f'<svg width="{h*616/1200}" height="{h}" viewBox="0 0 616 1200">'
    for k in('wheels','mirrors','body','glass','roof','headlights','taillights'):o+=f'<path d="{car[k]}" fill="{c[f[k]]}" stroke="#7C878C" stroke-width="7"/>'
    for k in('seams','panels','handles'):o+=f'<path d="{car[k]}" fill="none" stroke="#7C878C" stroke-width="5"/>'
    return o+'</svg>'
css='''*{box-sizing:border-box;margin:0;padding:0}body{font:400 17px/22px Inter;color:#101820;background:#fff}.s{position:relative;overflow:hidden;background:#fff;display:none}.s:target{display:block}.g{color:#55636B}
h1{font:700 28px/34px Inter;letter-spacing:-.02em}.btn{height:54px;border-radius:16px;background:#00846C;color:#fff;font-weight:600;display:flex;align-items:center;justify-content:center}.quiet{height:44px;display:flex;align-items:center;justify-content:center;font-weight:600}
.t{position:relative;border-radius:12px;overflow:hidden;background:#F1F5F6;flex:none}.t:after{content:"";position:absolute;inset:0;border:1.5px dashed #84949D;border-radius:12px}.t.n{background:rgba(0,122,100,.12)}.t.n:after{border:3px solid #00846C}
.b{position:absolute;border:1.5px solid #84949D;background:#fff;border-radius:50%;font:700 13px/21px Inter;text-align:center;z-index:2}
.row{height:52px;display:flex;align-items:center;justify-content:space-between}.tab{position:absolute;left:0;right:0;bottom:0;display:flex;border-top:1px solid #E1E7EA;background:#fff;padding-top:8px}.tab div{flex:1;text-align:center;font:600 11px/14px Inter;color:#55636B}.tab i{display:block;width:22px;height:22px;border:2px solid;border-radius:7px;margin:0 auto 4px}.st{position:absolute;top:18px;left:40px;font:600 16px Inter}
.tag{position:absolute;background:rgba(0,0,0,.62);color:#fff;font:600 14px/18px Inter;border-radius:20px;padding:5px 10px}'''
CAM='<svg width=22 height=22 viewBox="0 0 24 24" fill=none stroke=#007A64 stroke-width=2 stroke-linejoin=round><path d="M3 8h4l2-3h6l2 3h4v11H3z"/><circle cx=12 cy=13 r=3.6 /></svg>'
def z1(id,w,h):
    se=w<400;ph=240 if se else 396;cw,ch=(168,112) if se else (196,132);out=34 if se else 44
    b=f'<div style="position:relative;height:{ph}px"><img src="a/demo-scan.jpg" style="width:100%;height:100%;object-fit:cover">'
    b+=f'<div style="position:absolute;left:20px;top:{8 if se else 58}px;width:44px;height:44px;border-radius:22px;background:#fff;display:flex;align-items:center;justify-content:center"><svg width=18 height=18 viewBox="0 0 18 18" stroke=#101820 stroke-width=2.2 stroke-linecap=round><path d="M3 3l12 12M15 3L3 15"/></svg></div>'
    b+=f'<div class=tag style="right:20px;top:{8 if se else 68}px">Beispiel</div>'
    b+=f'<div style="position:absolute;right:20px;bottom:{-out}px;width:{cw}px;border-radius:16px;border:3px solid #00846C;background:#fff;overflow:hidden;box-shadow:0 6px 18px rgba(16,24,32,.18)"><div style="height:{ch}px;background:#F1F5F6">{sketch("corner",cw-6,ch,WEISS)}</div><div style="padding:6px 10px 7px;font:600 14px/18px Inter">So soll das Foto aussehen</div></div></div>'
    b+=f'<div style="padding:{12 if se else 16}px 20px 0"><div class=g style="width:{w-cw-52}px;font-size:16px;line-height:21px;min-height:{out-4}px">Station 2 · Kotflügel vorn rechts</div><h1 style="margin-top:{8 if se else 14}px">Das Foto reicht noch nicht.</h1><div style="margin-top:8px;font-weight:600">Geh zwei Schritte zurück, bis der ganze Kotflügel im Bild ist.</div><div class=g style="margin-top:8px;font-size:16px;line-height:21px">Diese Station gilt noch nicht als geprüft.</div><div class=g style="margin-top:14px;font-size:14px;line-height:18px">Beispiel mit nachgestelltem Bild: So sieht ein Ergebnis aus. Es sagt nichts über dein Auto. Kein Gutachten.</div></div>'
    b+=f'<div style="position:absolute;left:20px;right:20px;bottom:{4 if se else 38}px"><div class=btn>Neues Foto</div><div class=quiet style="margin-top:4px">Später fotografieren</div></div>'
    return f'<div class=s id={id} style="width:{w}px;height:{h}px">{b}</div>'
def board(w,H,c):
    G=6;t=(w-12)/3;q=(w-18)/4;low=max(44,H*.185);r=H-low-18
    def tl(n,g,W,Hh,mi=0):
        inn=n>8;m=20 if W<120 and not inn else 24
        if n==1:return f'<div class="t n" style="width:{W}px;height:{Hh}px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px"><div style="display:flex;gap:6px"><span style="background:#00846C;color:#fff;border-radius:50%;width:22px;height:22px;font:700 13px/22px Inter;text-align:center">1</span>{CAM}</div><b style="font:600 14px/17px Inter">Front</b></div>'
        side='right' if n in(2,6) else 'left';i=3 if inn else 6
        sk=sketch(g,W-29,Hh,c) if inn else sketch(g,W,Hh,c,mi)
        return f'<div class=t style="width:{W}px;height:{Hh}px"><div style="margin-left:{29 if inn else 0}px">{sk}</div><div class=b style="{side}:{i}px;top:{i}px;width:{m}px;height:{m}px;line-height:{m-3}px">{n}</div></div>'
    R=lambda x:f'<div style="display:flex;gap:6px;margin-bottom:6px">{x}</div>'
    a,m=r*.285,r*.43
    return R(tl(8,'corner',t,a,1)+tl(1,'front',t,a)+tl(2,'corner',t,a))+R(tl(7,'sideCompact',t,m,1)+f'<div style="width:{t}px;text-align:center">{top(m,c)}</div>'+tl(3,'sideCompact',t,m))+R(tl(6,'quarter',t,a,1)+tl(5,'rear',t,a)+tl(4,'quarter',t,a))+R(tl(9,'engine',q,low)+tl(10,'interior',q,low)+tl(11,'tires',q,low)+tl(12,'trunk',q,low))
def z2(id,w,h):
    se=w<400;H=248 if se else 400
    b=f'<div style="padding:{20 if se else 58}px 20px 0"><div class=g style="height:44px;line-height:44px;font-size:16px">Garage</div><h1>Welches Auto siehst du dir an?</h1><div class=g style="margin-top:6px;font-size:16px;line-height:21px">12 Stationen, etwa 10 Minuten. Die erste Besichtigung ist gratis.</div><div style="margin-top:12px">{board(w-40,H,NEU)}</div><div class=btn style="margin-top:8px">Besichtigung starten</div><div class=row style="margin-top:4px"><span>Fahrgestellnummer prüfen</span><span class=g>›</span></div></div>'
    t='<div class=tab style="height:%dpx">'%(50 if se else 84)+''.join(f'<div style="{"color:#101820" if i==0 else ""}"><i></i>{x}</div>' for i,x in enumerate(['Garage','Berichte','Listen','Profil']))+'</div>'
    return f'<div class=s id={id} style="width:{w}px;height:{h}px"><div class=st>9:41</div>{b}{t}</div>'
open(D+'index.html','w').write('<!doctype html><html lang=de><meta charset=utf-8><style>'+css+'</style><body>'+z1('z1',420,912)+z1('z1-se',375,667)+z2('z2',420,912)+z2('z2-se',375,667))
