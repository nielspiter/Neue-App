import re,pathlib
from math import exp
D=pathlib.Path(__file__).parent
src=open('/home/user/wt/form/Apps/Formwerk/Sources/ExampleBody.swift').read()
old=open('/tmp/ez/entwuerfe4/Formwerk/02-start.html').read()
SIG=re.search(r'<svg width=66.*?</svg>',old,re.S).group(0)
TABS=re.findall(r'<svg[^>]*>(?:(?!</svg>).)*</svg>(?=\s*(?:<[^>]*>)?\s*(?:Start|Vergleich|Verlauf|Ich)\b)',old,re.S)
assert len(TABS)==4,len(TABS)
def arr(n):
  v=[float(x) for x in re.search(n+r': \[Double\] = \[(.*?)\]',src,re.S).group(1).split(',')];return list(zip(v[::2],v[1::2]))
O,I=arr('outer'),arr('inner')
bell=lambda y,m,w:exp(-((y-m)/w)**2)
def ramp(y,a,b):
  s=min(max((y-a)/(b-a),0),1);return s*s*(3-2*s)
bump=lambda y,m,a,b:exp(-((y-m)/(a if y<m else b))**2)
def human(x,y,i,left):
  pc='o' if i<42 else 'i' if i<len(O) else 't';lo=.008 if left else 0
  if pc=='o': out=.002*bell(y,.258+lo,.03)-.0015*bell(y,.322+lo,.03)+.0045*bell(y,.395+lo,.045)
  elif pc=='i': out=-.003*bell(y,.33+lo,.04)-.0055*bell(y,.41+lo,.045)
  else: out=.0015*bell(y,.285+lo,.03)
  out*=.8 if left else 1
  if pc!='t' and y>.24: out+=(.012 if left else -.002)*ramp(y,.26,.44)-.016*(ramp(y,.40,.52) if left else 0)
  nx=x-out if left else x+out;ny=y
  if .13<y<.5: ny+=.05*x*(1-ramp(y,.3,.5))*ramp(y,.12,.17)
  if y<.13: nx-=.002*(1-ramp(y,.06,.13))
  return nx+.001*ramp(y,.3,.5)*(1-ramp(y,.62,.95)),ny
def curve(sh=0,wa=0,st=6):
  h=[]
  for i,(x,y) in enumerate(O):
    if i<42 and x>.05 and .145<y<.36: x+=sh*bump(y,.215,.03,.06)*min(1,(x-.05)/.05)
    h.append((x,y))
  for x,y in I: h.append((x+(wa*bump(y,.378,.062,.055) if y<.54 else 0),y))
  P=[human(x,y,i,0) for i,(x,y) in enumerate(h)]
  for i,(x,y) in reversed(list(enumerate(h))):
    w=.008*(y-.3) if y>.3 and x>.107 else 0
    P.append(human(-(x+w),y*.9985+(.0015 if .14<y<.3 else 0),i,1))
  R=[];n=len(P)
  for i in range(n):
    a,b,c,d=P[i-1],P[i],P[(i+1)%n],P[(i+2)%n]
    for s in range(st):
      t=s/st;R.append(tuple(b[k]+((((3*(b[k]-c[k])-a[k]+d[k])*t+2*a[k]-5*b[k]+4*c[k]-d[k])*t+c[k]-a[k])*t)/2 for k in(0,1)))
  return R
FIRST,NOW=curve(wa=.005),curve(sh=.0078)
def edge(P,y,right,shoulder):
  f=[]
  for a,b in zip(P,P[1:]+P[:1]):
    if a[1]!=b[1] and min(a[1],b[1])<=y<max(a[1],b[1]):
      x=a[0]+(b[0]-a[0])*(y-a[1])/(b[1]-a[1])
      if (x>0)==right:f.append(abs(x))
  return (max if shoulder else min)(f)*(1 if right else -1)
def rows(a,b,s=.0025):return [a+i*s for i in range(int(round((b-a)/s))+1)]
def pth(P,z=False):return 'M'+'L'.join(f'{x:.2f} {y:.2f}' for x,y in P)+('Z' if z else '')
CSS='''*{box-sizing:border-box;margin:0}body{font-family:"SF Pro Text",Inter,sans-serif;font-feature-settings:"tnum";color:#0E1116;background:#fff;width:%dpx;height:%dpx;position:relative;overflow:hidden;font-size:17px;line-height:22px;letter-spacing:-.011em;-webkit-font-smoothing:antialiased}
h1{font-weight:650;letter-spacing:-.028em;position:absolute;left:24px;right:24px}.m{color:#5A6170}.b{font-weight:600}.s{font-size:15px;line-height:20px}.f{font-size:13px;line-height:17px;text-wrap:balance}
.sb{position:absolute;left:0;right:0;top:0;height:54px;display:flex;justify-content:space-between;align-items:center;padding:10px 30px 0 40px;font-weight:600}
.sb.se{height:20px;padding:0 8px;font-size:13px}.sb.se svg{transform:scale(.8);transform-origin:right}
.hi{position:absolute;bottom:8px;left:50%%;width:136px;height:5px;margin-left:-68px;border-radius:3px;background:#0E1116}
.tab{position:absolute;left:0;right:0;bottom:0;display:flex;padding:7px 6px 0;font-size:13px;line-height:16px;font-weight:500;color:#5A6170;background:#fff;border-top:1px solid #E6E9EF}
.tab>div{flex:1;display:flex;flex-direction:column;align-items:center;gap:1px}.tab .on{color:#0E1116;font-weight:600}
.low{position:absolute;left:24px;right:24px}.row{display:flex;align-items:center;justify-content:space-between;gap:10px}.btn{height:56px;border-radius:28px;background:#0E1116;color:#fff;font-weight:600;display:grid;place-items:center}
.fig{position:absolute;left:0}svg text{font-family:inherit;letter-spacing:-.011em}'''
CH='<svg width=9 height=14 viewBox="0 0 9 14" fill=none stroke="#5A6170" stroke-width=2 stroke-linecap=round stroke-linejoin=round><path d="M1.5 1.5L7 7l-5.500 5.500"/></svg>'
CAM='<svg width=24 height=20 viewBox="0 0 24 20" fill=none stroke="#0E1116" stroke-width=1.900 stroke-linejoin=round><path d="M2 6a2 2 0 0 1 2-2h3l1.600-2.500h6.800L17 4h3a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2z"/><circle cx=12 cy=10.800 r=4 /></svg>'
def rings(r):
  c=lambda on:f'<svg width={r} height={r} viewBox="0 0 30 30" fill=none>'+('<circle cx=15 cy=15 r=15 fill="#0E1116"/><path d="M9.500 15.500l3.800 3.800 7.500-8" stroke="#fff" stroke-width=2.200 stroke-linecap=round stroke-linejoin=round />' if on else '<circle cx=15 cy=15 r=14 stroke="#A4ACBB" stroke-width=1.600 />')+'</svg>'
  return '<div style="display:flex;gap:7px">'+c(1)*2+c(0)*2+'</div>'
def tab(se):
  return f'<div class=tab style="height:{50 if se else 84}px">'+''.join(f'<div class="{"on" if n=="Start" else ""}">{t}<span>{n}</span></div>' for t,n in zip(TABS,['Start','Vergleich','Verlauf','Ich']))+'</div>'+('' if se else '<div class=hi></div>')
def low(se,extra=''):
  hp=48 if se else 56
  return f'''<div class=low style="bottom:{58 if se else 98}px">{extra}<div class=row style="height:{hp}px"><div><div class=b>Training diese Woche</div><div class="m s">Schultern, Rumpf</div></div>{rings(28)}</div><div class=btn style="margin-top:{8 if se else 12}px">Einheit erledigt</div><div class="m f" style="margin-top:{8 if se else 12}px">Formwerk schätzt aus Fotos und ersetzt keine ärztliche Beratung.</div></div>'''
def out(n,se,h1,top,svg,rest):
  w,h=(375,667) if se else (420,912)
  (D/f'{n}{"-se" if se else ""}.html').write_text(f'<!doctype html><html lang=de><meta charset=utf-8><title>Formwerk {n}</title><style>{CSS%(w,h)}</style><body>{svg}<div class="sb{" se" if se else ""}"><span>9:41</span>{SIG}</div>{h1}{rest}{tab(se)}</body></html>')

def a(se):
  # eine Schulter, bildfuellend, Spalt massstaeblich
  w=375 if se else 420; T=100 if se else 150; H=262 if se else 384
  S=2600 if se else 3560; ax=(-34 if se else -128); cy=T-(.146 if se else .141)*S
  M=lambda p:(ax+p[0]*S,cy+p[1]*S)
  new=[M(p) for p in NOW]; f=[M(p) for p in FIRST]
  rr=rows(.16,.34); o=[];nn=[]
  for i,y in enumerate(rr):
    A,B=edge(FIRST,y,1,1),edge(NOW,y,1,1);e=min(1,min(i,len(rr)-1-i)/12)
    o.append(M((A,y)));nn.append(M((A+(B-A)*e,y)))
  ry=.215;L=M((edge(FIRST,ry,1,1),ry));R=M((edge(NOW,ry,1,1),ry));Y=L[1]
  tx=24
  svg=f'''<svg class=fig style="top:0" width={w} height={T+H+5} fill=none><defs><linearGradient id=g x1=0 y1=0 x2=0 y2=1><stop offset=0 stop-color="#fff" stop-opacity=0 /><stop offset=1 stop-color="#fff"/></linearGradient><clipPath id=c><path d="{pth(new,1)}"/></clipPath></defs>
<path d="{pth(new,1)}" fill="#F3F5F9"/><path d="{pth(o+nn[::-1],1)}" fill="#3D3DF5"/><path d="{pth(f,1)}" stroke="#A4ACBB" stroke-width=1.6 clip-path="url(#c)"/><path d="{pth(new,1)}" stroke="#0E1116" stroke-width=3.4 />
<rect width={w} height={T} fill="#fff"/><rect y={T-1} width={w} height=50 fill="url(#g)" transform="rotate(180 {w/2} {T+24})"/><rect x=0 y={T+H-60} width={w} height=60 fill="url(#g)"/><rect y={T+H-1} width={w} height=9 fill="#fff"/>
</svg>'''
  lab=f'''<div style="position:absolute;right:{w-L[0]+14:.0f}px;top:{Y-24:.0f}px;text-align:right"><div class=b style="color:#3D3DF5">Blau: breiter</div><div class="m s">seit dem 11. November</div><div class="m f" style="margin-top:2px">Beispielwerte</div></div>'''
  hs=30 if se else 36
  h1=f'<h1 style="top:{28 if se else 66}px;font-size:{hs}px;line-height:{hs+5}px">Deine Schultern<br>sind 4&nbsp;% breiter.</h1>'
  ex=f'''<div class=row style="height:{40 if se else 48}px"><span>Taille</span><span class=row><b class=b>5 % schmaler</b>{CH}</span></div><div class=row style="height:{40 if se else 48}px;border-top:1px solid #E6E9EF;border-bottom:1px solid #E6E9EF"><span>Nächstes Foto</span><span class=row><b class=b>in 12 Tagen</b>{CAM}</span></div>'''
  out('a',se,h1,0,svg,lab+low(se,ex))

def b(se):
  # ganzer Oberkoerper; links angelegt, rechts steht der ganze Unterschied; Zeitachse traegt den naechsten Termin
  w=375 if se else 420
  T=128 if se else 196; H=212 if se else 340; S=1010 if se else 1180; ax=w/2-6; cy=T-(.128)*S
  M=lambda p:(ax+p[0]*S,cy+p[1]*S)
  new=[M(p) for p in NOW]
  rr=rows(.155,.34);o=[];nn=[]
  for i,y in enumerate(rr):
    d=(edge(NOW,y,1,1)-edge(FIRST,y,1,1))+(edge(FIRST,y,0,1)-edge(NOW,y,0,1));B=edge(NOW,y,1,1);e=min(1,min(i,len(rr)-1-i)/12)
    o.append(M((B-d*e,y)));nn.append(M((B,y)))
  ry=.216;xl=M((edge(NOW,ry,0,1),ry))[0];xr=M((edge(NOW,ry,1,1),ry))[0]
  d=(edge(NOW,ry,1,1)-edge(FIRST,ry,1,1))+(edge(FIRST,ry,0,1)-edge(NOW,ry,0,1));xo=xr-d*S
  y1=M((0,.216))[1];y2=y1+(46 if se else 58)
  bar=lambda x0,x1,y,c,sw:f'<path d="M{x0:.1f} {y:.1f}H{x1:.1f}M{x0:.1f} {y-7:.1f}v14M{x1:.1f} {y-7:.1f}v14" stroke="{c}" stroke-width={sw} />'
  # Achse
  yA=T+H+(18 if se else 30);X0,X1=50,w-60;days={'11. Nov.':0,'25. Nov.':14,'23. Dez.':42,'6. Jan.':56}
  px=lambda k:X0+(X1-X0)*days[k]/56
  ax_=f'<path d="M{X0} {yA}H{px("23. Dez.")}" stroke="#0E1116" stroke-width=2 /><path d="M{px("23. Dez.")+8:.1f} {yA}H{X1-22}" stroke="#A4ACBB" stroke-width=2 stroke-dasharray="3 5"/>'
  for k in days:
    ax_+=f'<circle cx={px(k):.1f} cy={yA} r={8 if k=="23. Dez." else 6} fill="{"#fff" if k=="6. Jan." else "#0E1116"}" stroke="#0E1116" stroke-width=2 /><text x={px(k):.1f} y={yA+34} text-anchor=middle font-size=14 font-weight={600 if k in("23. Dez.","6. Jan.") else 400} fill="{"#0E1116" if k in("23. Dez.","6. Jan.") else "#5A6170"}">{k}</text>'
  sub={'11. Nov.':'Start','6. Jan.':'in 12 Tagen'}
  ax_+=f'<circle cx={X1} cy={yA} r=19 fill="#F1F3F7"/><g transform="translate({X1-10.8:.1f} {yA-9:.1f}) scale(.9)">{re.sub("</?svg[^>]*>","",CAM).replace("<path","<path stroke=#0E1116 stroke-width=2").replace("<circle","<circle stroke=#0E1116 stroke-width=2")}</g>'
  for k,v in sub.items(): ax_+=f'<text x={px(k):.1f} y={yA+51} text-anchor=middle font-size=13 fill="#5A6170">{v}</text>'
  ht=''
  for right in (0,1):
    for y in rows(.33,.43,.0048):
      p,q=M((edge(FIRST,y,right,0),y)),M((edge(NOW,y,right,0),y))
      if abs(p[0]-q[0])>1: ht+=f'M{p[0]:.1f} {p[1]:.1f}L{q[0]:.1f} {q[1]+2.5:.1f}'
  wl=''.join(f'<path d="{pth([M((edge(FIRST,y,r,0),y)) for y in rows(.30,.44)])}" stroke="#A4ACBB" stroke-width=1.4 />' for r in (0,1))
  yw=M((0,.345))[1]
  svg=f'''<svg class=fig style="top:0" width={w} height={yA+60} fill=none><defs><linearGradient id=g x1=0 y1=0 x2=0 y2=1><stop offset=0 stop-color="#fff" stop-opacity=0 /><stop offset=1 stop-color="#fff"/></linearGradient></defs>
<path d="{pth(new,1)}" fill="#F3F5F9"/>{wl}<path d="{ht}" stroke="#0E1116" stroke-width=1.3 /><path d="{pth(o+nn[::-1],1)}" fill="#3D3DF5"/><path d="{pth(o)}" stroke="#A4ACBB" stroke-width=1.4 /><path d="{pth(new,1)}" stroke="#0E1116" stroke-width=2.8 />
<path d="M{xl:.1f} {y1:.1f}H{xo:.1f}" stroke="#0E1116" stroke-width=2 />
<text x={(xl+xr)/2:.1f} y={y1-12:.1f} text-anchor=middle font-size=17 font-weight=600 fill="#0E1116">Schultern</text>
<text x={(xl+xr)/2:.1f} y={y1+24:.1f} text-anchor=middle font-size=15 font-weight=600 fill="#3D3DF5">{"Blau: beide Seiten" if se else "Blau: beide Seiten zusammen"}</text>
<text display={"none" if se else "inline"} x={(xl+xr)/2:.1f} y={yw:.1f} text-anchor=middle font-size=15 fill="#0E1116">Taille<tspan x={(xl+xr)/2:.1f} dy=19 font-weight=600>5 % schmaler</tspan></text>
<rect width={w} height={T} fill="#fff"/><rect y={T-1} width={w} height=26 fill="url(#g)" transform="rotate(180 {w/2} {T+12})"/><rect x=0 y={T+H-50} width={w} height=50 fill="url(#g)"/><rect y={T+H-1} width={w} height=140 fill="#fff"/>{ax_}
</svg>'''
  big=64 if se else 84
  h1=f'''<h1 style="top:{24 if se else 60}px;display:flex;align-items:center;gap:16px"><span style="font-size:{big}px;line-height:{big+4}px;letter-spacing:-.05em;color:#3D3DF5;white-space:nowrap">4 %</span><span style="font-size:{22 if se else 26}px;line-height:{27 if se else 31}px">breitere<br>Schultern</span></h1><div class="m s" style="position:absolute;left:24px;top:{94 if se else 152}px">Seit dem 11. November, Beispielwerte</div>'''
  out('b',se,h1,0,svg,low(se,'<div class=row style="height:34px"><span>Taille</span><b class=b>5 % schmaler</b></div>' if se else ''))
a(0);a(1);b(0);b(1)
