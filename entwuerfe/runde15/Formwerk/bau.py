import re,pathlib,math
D=pathlib.Path(__file__).parent
src=open('/home/user/wt/form/Apps/Formwerk/Sources/ExampleBody.swift').read()
def arr(n): 
  s=re.search(n+r': \[Double\] = \[(.*?)\]',src,re.S).group(1); v=[float(x) for x in s.split(',')]; return list(zip(v[::2],v[1::2]))
half=arr('outer')+arr('inner'); pts=half+[(-x*1.01,y) for x,y in reversed(half)]
def path(h,cx,top):
  P=[(cx+x*h,top+y*h) for x,y in pts];n=len(P);s=f'M{P[0][0]:.1f} {P[0][1]:.1f}'
  for i in range(n):
    a,b,c,d=P[i-1],P[i],P[(i+1)%n],P[(i+2)%n]
    s+=f'C{b[0]+(c[0]-a[0])/6:.1f} {b[1]+(c[1]-a[1])/6:.1f} {c[0]-(d[0]-b[0])/6:.1f} {c[1]-(d[1]-b[1])/6:.1f} {c[0]:.1f} {c[1]:.1f}'
  return s+'Z'
CSS='''*{box-sizing:border-box;margin:0}body{font-family:Inter,sans-serif;color:#0E1116;background:#fff;width:%dpx;height:%dpx;position:relative;overflow:hidden;font-size:17px;line-height:1.3;letter-spacing:-.2px}
.st{height:%dpx;display:flex;justify-content:space-between;padding:18px 32px 0 44px;font-weight:600;font-size:16px}.p{padding:9px 24px 0}h1{font-size:34px;line-height:1.18;font-weight:600;letter-spacing:-.9px}
.m{color:#5A6170}.s{font-size:15px}.f{font-size:13px}.btn{height:56px;border-radius:28px;background:#0E1116;color:#fff;font-weight:600;display:grid;place-items:center}
.x{width:44px;height:44px;border-radius:50%%;background:#F1F3F7;display:grid;place-items:center;flex:none}.r{display:flex;gap:14px;align-items:flex-start}
.n{font-weight:600;width:28px;height:28px;border-radius:50%%;border:1.8px solid #A4ACBB;font-size:14px;display:grid;place-items:center;flex:none}.n.on{background:#0E1116;color:#fff;border-color:#0E1116}
.tab{position:absolute;left:0;right:0;border-top:1px solid #E6E9EF;display:flex;justify-content:space-around;padding-top:9px;font-size:11px;color:#5A6170;background:#fff}'''
X='<div class=x><svg width=16 height=16 viewBox="0 0 16 16" style="stroke:#0E1116;stroke-width:2.2"><path d="M2 2l12 12M14 2L2 14"/></svg></div>'
def page(name,body):
  for se in (0,1):
    w,h=(375,667) if se else (420,912)
    (D/f'{name}{"-se" if se else ""}.html').write_text('<!doctype html><meta charset=utf-8><style>'+CSS%(w,h,20 if se else 59)+'</style><div class=st>'+('' if se else '<span>9:41</span><span>5G</span>')+'</div>'+body(se,w,h))
def z1(se,w,h):
  W=w-48;H=190 if se else 260;fl=H-14;ph=W*.12;cx=W*.66+H*.26;bh=fl-4
  sk=f'''<svg width={W} height={H} fill=none stroke="#0E1116"><path d="M0 {fl}H{W}" stroke="#A4ACBB" stroke-width=1.2 /><path d="M{ph+12} {fl-90}L{cx-14} 4M{ph+12} {fl-90}L{cx-22} {fl-4}" stroke="#5A6170" stroke-dasharray="3 5"/><path d="M{ph-24} {fl-70}h48v6h-48zM{ph-18} {fl-64}V{fl}M{ph+18} {fl-64}V{fl}" stroke="#5A6170" stroke-width=1.4 /><rect x={ph} y={fl-110} width=9 height=40 rx=4 fill="#fff" stroke-width=2.2 transform="rotate(-8 {ph+4} {fl-90})"/><path d="{path(bh,cx,4)}" stroke-width=2.6 fill="#F3F5F9"/><text x="{(ph+cx)/2-6}" y="{fl-14}" fill="#0E1116" stroke=none font-size=15 font-weight=600 text-anchor=middle>2–3 m</text></svg>'''
  st=['Helles Licht von vorn, kein Fenster im Rücken.','Gerade hinstellen, ganzer Körper im Bild.','Eng anliegende Sportkleidung anziehen.']
  steps=''.join(f'<div class=r style="padding:{7 if se else 10}px 0"><div class="n {"on" if i==0 else ""}">{i+1}</div><div style="padding-top:3px;font-weight:{600 if i==0 else 400}">{s}</div></div>' for i,s in enumerate(st))
  return f'''<div class=p><div style="display:flex;justify-content:space-between"><h1>Zu dunkel</h1>{X}</div><div class=m style="margin-top:4px">Dieser Versuch zählt nicht als Auswertung.</div><div style="margin-top:{14 if se else 30}px">{sk}</div><div style="margin-top:{10 if se else 24}px">{steps}</div></div>
<div style="position:absolute;left:24px;right:24px;bottom:{4 if se else 34}px"><div class=btn>Neues Foto</div><div style="height:44px;display:grid;place-items:center;font-weight:600">Ohne KI speichern</div></div>'''
def z2(se,w,h):
  W=w-48;H=236 if se else 400;a,b=W*.25,W*.75;bh=H-52;top=4;y=H-34
  fig=f'''<svg width={W} height={H} fill=none><path d="{path(bh,a,top)}" stroke="#A4ACBB" stroke-width=2 stroke-dasharray="6 8" stroke-linecap=round /><circle cx={a} cy={top+bh*.33} r=22 fill="#fff" stroke="#0E1116" stroke-width=1.8 /><path d="M{a-8} {top+bh*.33}h16M{a} {top+bh*.33-8}v16" stroke="#0E1116" stroke-width=2.2 stroke-linecap=round />
<path d="{path(bh,b,top)}" stroke="#0E1116" stroke-width=2.6 fill="#F3F5F9"/><path d="M{a+8} {y}H{b}" stroke="#A4ACBB" stroke-width=1.6 stroke-dasharray="3 5"/><circle cx={a} cy={y} r=6 fill="#fff" stroke="#A4ACBB" stroke-width=1.8 /><circle cx={b} cy={y} r=6 fill="#0E1116"/>
<g font-size=15 font-weight=600 text-anchor=middle fill="#0E1116"><text x={a} y={H-6}>Älteres Foto</text><text x={b} y={H-6}>29. Dez.</text></g></svg>'''
  tabs=''.join(f'<div style="color:{"#0E1116" if t=="Vergleich" else ""}">{t}</div>' for t in ['Start','Vergleich','Verlauf','Ich'])
  return f'''<div class=p><h1>Zwei Fotos ergeben einen Vergleich.</h1><div class=m style="margin-top:{8 if se else 12}px">Ein Foto ist da. Mit einem älteren kannst du sofort vergleichen.</div><div style="margin-top:{12 if se else 28}px">{fig}</div>
<div class=btn style="margin-top:{12 if se else 24}px">Ältere Fotos hinzufügen</div><div class="m f" style="margin-top:8px;text-align:center">Mit dem Datum von damals, ohne KI und gratis.</div><div class=s style="margin-top:{10 if se else 20}px;text-align:center">Kein älteres da? Dein nächstes Foto: 12. Januar</div></div><div class=tab style="bottom:0;height:{51 if se else 85}px">{tabs}</div>'''
page('z1',z1);page('z2',z2)
