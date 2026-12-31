import math,os;os.chdir('/tmp/ez/entwuerfe18')
import math
from PIL import Image
K='/home/user/wt/karten/Apps/Kartenwert/Resources/DemoPhotos/';G='/home/user/wt/gain/Apps/GainPlate/Resources/DemoPhotos/'
for n in('sample-1','sample-2','sample-3','sample-7'):Image.open(K+n+'.jpg').convert('RGB').resize((400,559),3).save(f'Kartenwert/img/{n}.jpg',quality=92)
for n in('oats','eggs','tofu','curry','chicken','salmon','avocado'):Image.open(G+f'essen-{n}.jpg').convert('RGB').resize((480,480),3).save(f'GainPlate/img/{n}.jpg',quality=92)
def ic(d,s=24,w=1.9):return f'<svg width={s} height={s} viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width={w} stroke-linecap=round stroke-linejoin=round>{d}</svg>'
WB='<svg width=78 height=14 viewBox="0 0 78 14" fill=currentColor><rect x=0 y=8 width=3.4 height=5 rx=1 /><rect x=5 y=6 width=3.4 height=7 rx=1 /><rect x=10 y=3.5 width=3.4 height=9.5 rx=1 /><rect x=15 y=1 width=3.4 height=12 rx=1 /><path d="M33.5 2.2c2.9 0 5.5 1.1 7.4 3l1.2-1.3C39.9 1.7 36.9.4 33.5.4s-6.4 1.3-8.6 3.5l1.2 1.3c1.9-1.9 4.5-3 7.4-3zm0 4c1.8 0 3.4.7 4.6 1.8l1.2-1.3a8.4 8.4 0 0 0-11.6 0l1.2 1.3a6.6 6.6 0 0 1 4.6-1.8zm0 3.9c-1 0-1.8.4-2.5 1l2.5 2.6 2.5-2.6c-.7-.6-1.5-1-2.5-1z"/><rect x=50.5 y=1 width=23 height=12 rx=3.6 fill=none stroke=currentColor opacity=.4 /><rect x=52.3 y=2.8 width=19.4 height=8.4 rx=2.1 /><rect x=75 y=5 width=1.5 height=4 rx=.8 opacity=.5 /></svg>'
def st(se,t):
  return f'<div class=stse><b>{t}</b><span>{WB}</span></div>' if se else f'<div class=st><b>{t}</b><i></i>{WB}</div>'
B='''*{box-sizing:border-box;margin:0;padding:0}html,body{width:100vw;height:100vh;overflow:hidden}body{position:relative;font-family:Inter,sans-serif;-webkit-font-smoothing:antialiased;letter-spacing:-.011em;font-size:17px;line-height:22px}.a{position:absolute}
.st{position:absolute;inset:0 0 auto;height:54px}.st b,.stse b{font-weight:600}.st b{position:absolute;left:44px;top:19px}.st i{position:absolute;left:147px;top:13px;width:126px;height:37px;border-radius:19px;background:#000}.st svg{position:absolute;right:28px;top:23px}
.stse{position:absolute;inset:0 0 auto;height:20px;font-size:12px;line-height:20px;text-align:center}.stse span{position:absolute;right:4px;top:4px;transform:scale(.8);transform-origin:right top;line-height:0}
.tab{position:absolute;left:0;right:0;bottom:0;border-top:1px solid #e6e9ef;display:flex;font-size:11px;line-height:14px;font-weight:500}.tab>div{flex:1;text-align:center;padding-top:9px}.tab svg{display:block;margin:0 auto 2px}.tab .on{font-weight:600}.home{position:absolute;left:50%;margin-left:-70px;width:140px;height:5px;border-radius:3px;bottom:8px;background:#111317}
.ch{color:var(--mu);display:flex}'''
P=dict(home='<path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z"/>',grid='<rect x=4 y=4 width=6.5 height=6.5 rx=1 /><rect x=13.5 y=4 width=6.5 height=6.5 rx=1 /><rect x=4 y=13.5 width=6.5 height=6.5 rx=1 /><rect x=13.5 y=13.5 width=6.5 height=6.5 rx=1 />',cam='<path d="M3 8h4l2-3h6l2 3h4v11H3z"/><circle cx=12 cy=13 r=3.5 />',line='<path d="M3 17l5-6 4 3 8-9"/>',me='<circle cx=12 cy=8 r=4 /><path d="M4.5 20c.8-4 4-6 7.5-6s6.700 2 7.500 6"/>',r='<path d="M9 5l7 7-7 7"/>',d='<path d="M5 9l7 7 7-7"/>',plus='<path d="M12 5v14M5 12h14"/>',s='<circle cx=11 cy=11 r=6.5 /><path d="M16 16l5 5"/>',code='<path d="M4 8V5h3M17 5h3v3M20 16v3h-3M7 19H4v-3M8 9v6M11 9v6M14 9v6M16.500 9v6"/>',fork='<path d="M6 3v5a2.500 2.500 0 0 0 5 0V3M8.500 3v18M17 21V3c-2 1-3 4-3 7s1 4 3 4"/>',prog='<path d="M4 4v16h16M7 15l4-5 3 3 5-6"/>')
def doc(t,css,b):return f'<!doctype html><html lang=de><meta charset=utf-8><title>{t}</title><style>{B}{css}</style><body>{b}</body></html>'
# ---------- Kartenwert
def karten(se,few):
  W,H=(375,667)if se else(420,912);S=16 if se else 20;tb=58 if se else 84
  css=':root{--mu:#5F6673}body{background:#fff;color:#111317}.tab{color:#5F6673;background:#fff}.tab .on{color:#111317}.m{color:var(--mu);font-size:15px;line-height:20px}.b{font-weight:600}.big{font-weight:300;letter-spacing:-.045em;white-space:nowrap}.c{position:absolute;border-radius:5px;box-shadow:0 3px 10px rgba(17,19,40,.28)}.row{position:absolute;display:flex;align-items:center;gap:10px;border-top:1px solid #E9EAEE}.row>div:first-child{flex:1}.v{font-size:20px;font-weight:500}'
  o=st(se,'9:41')
  y=28 if se else 62;fs=66 if se else 84
  lab,num,sub=('Deine Sammlung','58 €','1 Stück mit Preis')if few else('Seit Juli im Preis gestiegen','+17 €','Deine Sammlung: 229 €')
  o+=f'<div class="a b" style="left:{S}px;top:{y}px">{lab}</div><div class="a big" style="left:{S-4}px;top:{y+22}px;font-size:{fs}px;line-height:{fs}px">{num}</div><div class="a m" style="left:{S}px;top:{y+26+fs}px">{sub}</div>'
  bot=490 if se else 652;base=62 if se else 74;e=7 if se else 11.6;cw=(W-2*S)/3;w=90 if se else 108
  D=[('sample-1',1,'Milo Tarven','86 → 96 €',10),('sample-2',2,'2 × Lepus Magus','38 → 42 €',4),('sample-3',3,'3 × Pharos Ignis','24 → 27 €',3)]
  cum=0
  for i,(im,k,n,ft,g) in enumerate(D):
    x=S+i*cw;top=bot-base-(cum+g)*e;rh=g*e
    if few:
      cw=[172,104,104][i];x=S+[0,172,276][i];w=152;top=bot-base-[0,60,120][i]*(.72 if se else 1)
      if i==0:
        o+=f'<div class=a style="left:{x}px;top:{top}px;width:{cw}px;height:{bot-top}px;background:#E4E7FF;border-top:5px solid #4F5BFF;border-radius:4px 0 0 0;padding:9px 0 0 10px"><div style="font-size:13px;line-height:17px;font-weight:600">Vulcanus</div><div style="font-size:13px;line-height:18px">Solara 110/180</div></div>'
        h=w/.716;o+=f'<img class=c src=img/sample-7.jpg style="left:{x+(cw-w)/2}px;top:{top-h}px;width:{w}px;height:{h}px">'
      else:
        o+=f'<svg class=a style="left:{x}px;top:{top}px" width={cw} height={bot-top}><path d="M1 {bot-top}V1H{cw-1}{f"V{bot-top-1}" if i==2 else f"M{cw} {bot-top-1}"}H1" fill=none stroke=#8A93A6 stroke-width=2 stroke-dasharray="5 6"/></svg>'
      continue
    o+=f'<div class=a style="left:{x}px;top:{top}px;width:{cw+(.5 if i<2 else 0)}px;height:{bot-top}px;background:#E4E7FF"><div style="height:{rh}px;background:#4F5BFF;color:#fff;font-weight:600;font-size:{17 if rh>24 else 15}px;display:flex;align-items:center;padding-left:10px"></div></div><div class="a b" style="z-index:3;color:#fff;left:{x+10}px;top:{top}px;line-height:{rh}px;font-size:{17 if rh>24 else 15}px">+{g} €</div><div class=a style="left:{x+10}px;top:{bot-base+9}px;font-size:13px;line-height:17px;white-space:nowrap"><b class=b>{n}</b><br><span style="line-height:20px">{ft}</span></div>'
    h=w/.716;wd=w-(k-1)*5;h=wd/.716;x0=x+(cw-w)/2
    for j in range(k-1,-1,-1):o+=f'<img class=c src=img/{im}.jpg style="left:{x0+j*5}px;top:{top-h-j*5}px;width:{wd}px;height:{h}px;{"filter:brightness(.75)" if j else ""}">'
    cum+=g
  if few:rows=[('Kaufpreis eintragen','Dann siehst du, was sie dazugewonnen hat','')]
  else:rows=[('Preisverlauf','148 € im Juli, jetzt 165 € für 6 von 8 Stück',''),('Mehr wert als bezahlt','Milo Tarven und Lepus Magus','+48 €')]
  yy=bot+(0 if not few else 0);rh=60 if se else 66
  if few:
    o+=f'<div class="a" style="left:{S}px;right:{S}px;top:{bot+(12 if se else 18)}px;font-size:{15 if se else 17}px;line-height:{20 if se else 23}px">Die erste Stufe kommt, sobald es Preise aus zwei Monaten gibt.</div>';yy+=60 if se else 80
  for i,(a,b,c) in enumerate(rows[:1 if se else 2]):
    o+=f'<div class=row style="left:{S}px;right:{S}px;top:{yy+i*rh}px;height:{rh}px;{"border:0" if i==0 and not few else ""}"><div><div class=b>{a}</div><div class=m style="white-space:nowrap;{"font-size:14px" if se else ""}">{b}</div></div><span class=v>{c}</span><span class=ch>{ic(P["r"],16,2.4)}</span></div>'
    end=yy+i*rh+rh
  if not few or not se:
    o+=f'<div class="a b" style="left:0;right:0;top:{(end+H-tb)/2-11}px;font-size:15px;display:flex;justify-content:center;gap:5px;align-items:center">Mehr {ic(P["d"],14,2.6)}</div>'
  o+=f'<div class=tab style="height:{tb}px"><div>{ic(P["home"])}Start</div><div>{ic(P["grid"])}Sammlung</div><div style="flex:1.35;padding-top:4px"><div style="background:#111317;color:#fff;height:{48 if se else 52}px;border-radius:26px;font-size:17px;font-weight:600;display:flex;align-items:center;justify-content:center;gap:8px"><span>{ic(P["cam"],22)}</span>Foto</div></div><div class=on>{ic(P["line"])}Wert</div><div>{ic(P["me"])}Profil</div></div>'+('' if se else '<div class=home></div>')
  return doc('Kartenwert Wert',css,o)
# ---------- Kalorama
def mini(se,few):
  R=27;out='';a=0;c=[('oats',530),('eggs',370),('tofu',600),('curry',350)]
  if few:c=[('tofu',600)]
  s=f'<svg width=60 height=60 viewBox="-30 -30 60 60" style="overflow:visible"><circle r=29 fill=#fff style="filter:drop-shadow(0 2px 3px rgba(40,60,110,.25))"/><circle r=22 fill=#F3F5F9 />'
  pt=lambda t,r:(r*math.sin(t*2*math.pi),-r*math.cos(t*2*math.pi))
  for i,(n,k) in enumerate(c):
    b=a+k/3000;p,q=pt(a,22),pt(b,22);m=pt((a+b)/2,11)
    s+=f'<clipPath id=q{i}><path d="M0 0L{p[0]} {p[1]}A22 22 0 0 1 {q[0]} {q[1]}Z"/></clipPath><image href=img/{n}.jpg x={m[0]-14} y={m[1]-14} width=28 height=28 clip-path=url(#q{i}) /><path d="M0 0L{p[0]} {p[1]}" stroke=#fff stroke-width=1.2 />';a=b
  p,q=pt(.913,25.5),pt(1,25.5)
  return s+f'<path d="M{p[0]} {p[1]}A25.5 25.5 0 0 1 {q[0]} {q[1]}" fill=none stroke=#22A05A stroke-width=3.500 stroke-linecap=round /></svg>'
def kal(se,few):
  W,H=(375,667)if se else(420,912);S=20;tb=60 if se else 84
  pl=(122 if se else 160)if few else(92 if se else 118)
  css=f''':root{{--mu:#56607A}}body{{background:#F5F7FA;color:#111A33}}.tab{{background:#fff;color:#56607A}}.tab .on{{color:#111A33}}h1{{font-size:{30 if se else 34}px;line-height:{36 if se else 41}px;letter-spacing:-.03em;font-weight:700}}h2{{font-size:{20 if se else 22}px;line-height:28px;font-weight:700;letter-spacing:-.02em}}
.pg{{position:absolute;left:{S}px;right:{S}px;top:{24 if se else 58}px}}.hd{{display:flex;justify-content:space-between;align-items:center;height:{38 if se else 46}px}}.hd>svg{{{'width:42px;height:42px' if se else 'width:50px;height:50px'}}}
.se{{height:44px;border-radius:22px;background:#fff;display:flex;align-items:center;gap:10px;padding:0 14px;color:var(--mu);margin-top:{6 if se else 10}px}}.se span{{flex:1}}
.sg{{height:{36 if se else 38}px;border-radius:19px;background:#E6EBF2;display:flex;padding:3px;margin-top:{8 if se else 10}px;font-size:15px;color:var(--mu)}}.sg div{{flex:1;display:grid;place-items:center}}.sg .on{{background:#fff;border-radius:16px;color:#111A33;font-weight:600;box-shadow:0 1px 3px rgba(20,30,60,.15)}}
.r{{height:{44 if se else 46}px;display:flex;align-items:center;gap:10px;font-weight:600}}.r b{{flex:1;font-weight:600}}.r+.r{{border-top:1px solid #E1E6EE}}.r .ph{{display:flex}}.r img{{width:32px;height:32px;border-radius:50%;object-fit:cover;border:2px solid #fff;margin-left:-9px;box-shadow:0 1px 3px rgba(20,30,60,.2)}}.r .m{{font-weight:400;color:var(--mu);font-size:15px}}.lk{{color:#2447D6;font-weight:600;font-size:15px}}
.g{{display:grid;grid-template-columns:1fr 1fr;gap:{6 if se else 10}px 12px;margin-top:{4 if se else 8}px}}.d{{text-align:center}}.pt{{position:relative;width:{pl}px;height:{pl}px;margin:0 auto {5 if se else 6}px;border-radius:50%;background:linear-gradient(145deg,#fff,#E9EDF4);box-shadow:0 5px 12px rgba(40,60,110,.2);padding:{pl*.075}px}}.pt img{{width:100%;height:100%;border-radius:50%;object-fit:cover;display:block;box-shadow:0 0 0 1px #DCE2EC}}
.pl{{position:absolute;right:-13px;bottom:-1px;width:44px;height:44px;border-radius:50%;background:#2447D6;border:3px solid #F5F7FA;color:#fff;display:grid;place-items:center}}.n{{font-size:15px;line-height:{18 if se else 19}px;font-weight:600;text-wrap:balance}}.k{{font-size:15px;line-height:{18 if se else 20}px;color:var(--mu)}}.d .k{{color:#111A33}}
.em{{background:none;box-shadow:none;border:2px dashed #76819B;display:grid;place-items:center;color:#2447D6}}
.cam{{position:absolute;left:50%;margin-left:-32px;width:64px;height:64px;border-radius:32px;background:#2447D6;color:#fff;display:grid;place-items:center;bottom:{12 if se else 32}px;box-shadow:0 0 0 4px #fff}}'''
  dish=lambda i,n,k:f'<div class=d><div class=pt><img src=img/{i}.jpg><div class=pl>{ic(P["plus"],20,2.4)}</div></div><div class=n>{n}</div><div class=k>{k}</div></div>'
  row=lambda t,im:f'<div class=r><b>{t}</b><span class=ph>{"".join(f"<img src=img/{x}.jpg>" for x in im)}</span><span class=ch>{ic(P["d"],16,2.4)}</span></div>'
  er=lambda t:f'<div class=r><b>{t}</b><span class=lk>Eintragen</span></div>'
  other=f'<div class=d><div class="pt em">{ic(P["plus"],30,2)}</div><div class=n>Andere Mahlzeit</div><div class=k>eintragen</div></div>'
  plan=f'<div class=r><b>Planen</b><span class=m>Woche und Einkauf</span><span class=ch>{ic(P["r"],16,2.4)}</span></div>'
  o=st(se,'14:32')+f'<div class=pg><div class=hd><h1>Mahlzeiten</h1>{mini(se,few)}</div><div class=se>{ic(P["s"],20,2)}<span>Mahlzeit suchen</span><i style="color:#111A33;display:flex">{ic(P["code"],24)}</i></div><div class=sg><div class=on>Alle</div><div>Zuletzt</div><div>Gemerkt</div></div><div style="height:{4 if se else 8}px"></div>'
  o+=er('Frühstück')if few else row('Frühstück',['oats','eggs','avocado'])
  o+=f'<h2 style="margin-top:{2 if se else 6}px">Mittag</h2><div class=g>'+(dish('tofu','Tofu-Pfanne mit Gemüse','ca. 600 kcal') if few else dish('curry','Kichererbsen-Curry mit Reis','350 kcal')+dish('tofu','Tofu-Pfanne mit Gemüse','ca. 600 kcal')+dish('chicken','Hähnchen mit Kartoffeln und Bohnen','615 kcal'))+other+'</div>'
  if few:o+=f'<div class=k style="text-align:center;margin:{12 if se else 22}px 0 {8 if se else 18}px;font-size:{15 if se else 17}px;line-height:{20 if se else 23}px">Was du einmal eingetragen hast, trägst du hier mit einem Tipp wieder ein.</div>'
  o+=f'<div style="height:{2 if se else 6}px"></div>'+(er('Abend')if few else row('Abend',['salmon']))
  if not se:o+=(er('Sonstige Mahlzeit')if few else row('Sonstige Mahlzeit',['curry']))+plan
  elif few:o+=er('Sonstige Mahlzeit')
  o+='</div>'+f'<div class=tab style="height:{tb}px"><div>{ic(P["home"])}Heute</div><div class=on>{ic(P["fork"])}Mahlzeiten</div><div></div><div>{ic(P["prog"])}Fortschritt</div><div>{ic(P["me"])}Profil</div></div><div class=cam>{ic(P["cam"],30,1.8)}</div>'+('' if se else '<div class=home></div>')
  return doc('Kalorama Mahlzeiten',css,o)
for app,f in(('Kartenwert',karten),('GainPlate',kal)):
  open(f'{app}/a.html','w').write(f(0,0));open(f'{app}/a-se.html','w').write(f(1,0));open(f'{app}/a-wenig.html','w').write(f(0,1))
