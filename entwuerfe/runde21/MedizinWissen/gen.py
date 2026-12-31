import json,re
d=json.load(open('/home/user/wt/medi/Apps/MedizinWissen/Resources/DemoStudy.json'));B=d['boxes'];AR=2048/1432
tab=re.search(r'<div class=tab>.*?</div></div>',open('/tmp/ez/entwuerfe9/MedizinWissen/start.html').read()).group(0)
ANS={2:(0,1),3:(1,1),4:(2,3),7:(2,5),8:(2,3),12:(2,4)}
def box(i,W):
  a,b=ANS[i];p=B[i][a];q=B[i][b];H=W*AR
  x=p[0]*W;y=min(p[1],q[1])*H;r=(q[0]+q[2])*W;h=max(p[3],q[3])*H
  return x-2,y-h*.09,r-x+3,h*1.16
def strip(x,y,w,h,kind):
  if kind=='mark':return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx=3 fill="#26C468" opacity=.3 />'
  sl=h*.07;g='g' if kind!='rest' else 'r'
  o=f'<path d="M{x+sl} {y+1.2}H{x+w}V{y+h+1.2}H{x}Z" fill="{"#0A3B20" if g=="g" else "#141822"}" opacity=".22"/><path d="M{x+sl} {y}H{x+w}V{y+h}H{x}Z" fill="url(#{g})"/>'
  if kind=='lift':
    e=x+w;f=min(h*.95,w*.3)
    o+=f'<path d="M{e} {y+3}V{y+h+2}L{e-f-2} {y+h-1}L{e-f+2} {y}Z" fill="#06331A" opacity=".34" filter="url(#b)"/><path d="M{e} {y}C{e+h*.13} {y+h*.22} {e+h*.13} {y+h*.78} {e} {y+h}L{e-f} {y+h*.86}L{e-f+sl*1.5} {y-h*.14}Z" fill="url(#u)"/>'
  return o
DEF='''<svg width=0 height=0 style="position:absolute"><defs><linearGradient id=g x2=0 y2=1><stop stop-color="#1BB25F"/><stop offset=1 stop-color="#0F9A4A"/></linearGradient><linearGradient id=r x2=0 y2=1><stop stop-color="#D3D8E1"/><stop offset=1 stop-color="#C8CED9"/></linearGradient><linearGradient id=u x1=1 x2=0><stop stop-color="#0A7A39"/><stop offset=.22 stop-color="#8ADBB0"/><stop offset=.5 stop-color="#C4F0D7"/><stop offset=1 stop-color="#A9E6C4"/></linearGradient><filter id=b x=-1 y=-1 width=3 height=3><feGaussianBlur stdDeviation=2.5 /></filter></defs></svg>'''
def crop(y0,y1,W,left,marks,extra='',H=None):
  T=W*AR;h=H or (y1-y0)*T;top=y0*T-(h-(y1-y0)*T)/2
  s=''.join(strip(*box(i,W),k) for i,k in marks)
  return f'<div class=c style="height:{h:.1f}px;{extra}"><div style="position:absolute;left:{left}px;top:{-top:.1f}px;width:{W}px;height:{T:.1f}px"><img src=seite.jpg style="width:{W}px;display:block"><svg width={W} height={T:.1f} style="position:absolute;left:0;top:0">{s}</svg></div></div>'
def line(i,W,left,H,k=None):
  y=min(b[1] for b in B[i]);h=max(b[3] for b in B[i])
  return f'<div style="height:{H}px;display:flex;align-items:center"><div style="width:100%">{crop(y-.0062,y+h+.0055,W,left,[(i,k)] if k else [])}</div></div>'
CSS='''*{box-sizing:border-box;margin:0}body{font-family:Inter,sans-serif;background:#F6F7F9;color:#14161B;font-size:17px;line-height:23px;letter-spacing:-.2px;height:100vh;overflow:hidden;position:relative;-webkit-font-smoothing:antialiased}
.sb{position:absolute;left:0;top:0;width:100%}.top{padding:0 20px}h1{text-wrap:balance;font-weight:600;letter-spacing:-.9px}.m{color:#5C616C}.c{position:relative;overflow:hidden;width:100%}
.k{height:54px;border-radius:27px;background:#14161B;color:#fff;font-weight:600;display:grid;place-items:center}.f{position:absolute;left:20px;right:20px}.h{font-size:15px;line-height:20px;text-align:center;color:#14161B;margin-bottom:12px}
.tab{position:absolute;left:0;right:0;bottom:0;display:flex;padding:7px 4px 0;font-size:13px;line-height:15px;font-weight:500;color:#5C616C;background:#fff;border-top:1px solid #E3E6EB}.tab>div{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px}.tab .on{color:#14161B;font-weight:600}
.hi{position:absolute;bottom:8px;left:50%;width:140px;height:5px;margin-left:-70px;border-radius:3px;background:#14161B}.sheet{background:#fff}'''
for se in(0,1):
  VW=375 if se else 420;tb=56 if se else 88;top=30 if se else 70;h1=(29,34) if se else (36,42)
  foot=lambda t:f'<div class=f style="bottom:{tb+(12 if se else 16)}px"><div class=h>Lernhilfe, keine Diagnose oder Behandlung.</div><div class=k>{t}</div></div>'+tab.replace('class=tab',f'class=tab style="height:{tb}px"',1)+('' if se else '<div class=hi></div>')
  head=f'<!doctype html><html lang=de><meta charset=utf-8><title>MedizinWissen</title><style>{CSS}h1{{font-size:{h1[0]}px;line-height:{h1[1]}px}}</style><body>{DEF}<img class=sb style="mix-blend-mode:{"multiply" if se else "normal"}" src=leiste-{"se" if se else "air"}.png>'
  # a: die Startseite ist schon die erste Frage
  W=467 if se else 530;left=round(20-.114*W)
  if se: pic=crop(.127,.587,W,left,[(2,'lift'),(3,'mark'),(4,'rest'),(7,'rest'),(8,'rest')])
  else: pic=crop(.116,.690,W,left,[(2,'lift'),(3,'mark'),(4,'rest'),(7,'rest'),(8,'rest'),(12,'rest')])+crop(.588,.606,W,left,[])
  A=f'<div class=top style="padding-top:{top}px"><p class=m>Frage 1 von 5 für heute</p><h1 style="margin-top:4px">Welches Hormon senkt den Blutzucker?</h1></div><div style="margin-top:{18 if se else 20}px">{pic}</div>'
  # b: nur die heute fälligen Zeilen
  W=470 if se else 535;left=round(20-.114*W);r=44 if se else 52;H=32 if se else 50
  rows=line(0,W,left,H)+line(2,W,left,r,'lift')+line(4,W,left,r,'cov')+'<div style="height:%dpx"></div>'%(2 if se else 18)+line(5,W,left,H)+line(7,W,left,r,'cov')+line(8,W,left,r,'cov')+'<div style="height:%dpx"></div>'%(5 if se else 18)+line(11,W,left,H)+line(12,W,left,r,'cov')
  Bb=f'<div class=top style="padding-top:{top}px"><h1>Diese 5 Zeilen sind heute dran.</h1><p class=m style="margin-top:6px">Etwa 2 Minuten. Prüfung in 34 Tagen.</p></div><div class=sheet style="margin-top:{12 if se else 20}px;padding:{6 if se else 10}px 0">{rows}</div>'
  s='-se' if se else ''
  open(f'a{s}.html','w').write(head+A+foot('Aufdecken'));open(f'b{s}.html','w').write(head+Bb.replace('seite.jpg','seite-weiss.jpg')+foot('Jetzt lernen'))
