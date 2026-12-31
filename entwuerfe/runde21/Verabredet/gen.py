from PIL import Image
Image.open('/home/user/wt/muster/Verabredet/02-woche.jpg').save('heute-entwurf.png')
Image.open('/tmp/bl/b/Verabredet/air/Verabredet-v2-abgesagt.jpg').crop((0,0,748,108)).save('bild/status-air.png')
Image.open('/tmp/bl/b/Verabredet/se/Verabredet-v2-abgesagt.jpg').crop((0,0,913,48)).save('bild/status-se.png')
CSS='''@font-face{font-family:Inter;src:url(Inter-Variable.ttf);font-weight:100 900}
*{box-sizing:border-box;margin:0;padding:0}body{font-family:Inter;color:#13201D;background:#fff;overflow:hidden;position:relative;-webkit-font-smoothing:antialiased}
.status{position:absolute;left:0;top:0;width:100%;mix-blend-mode:multiply;z-index:9}
h1{font-weight:600;letter-spacing:-.028em;line-height:1.14}h2{font-weight:600;letter-spacing:-.02em;line-height:1.2}
.foot{font-size:13px;line-height:1.4}.sub{color:#5C6A6D}.jade{color:#007565;font-weight:600}
.round{position:absolute;width:44px;height:44px;border-radius:50%;background:#F5F7F9;display:grid;place-items:center;z-index:5}
.pill{background:#007565;color:#fff;font-weight:600;font-size:17px;letter-spacing:-.012em;border-radius:99px;display:grid;place-items:center;white-space:nowrap}
.c{position:absolute;border-radius:50%;border:4px solid #fff;background:#fff;overflow:hidden}.c img{width:100%;height:100%;display:block;border-radius:50%}
.free{display:grid;place-items:center;color:#007565;font-weight:600;overflow:visible}.free svg{position:absolute;inset:0;width:100%;height:100%}
.tabs{position:absolute;left:0;right:0;bottom:0;background:#fff;border-top:1px solid #E9EDEF;display:flex;z-index:8}
.tabs div{flex:1;text-align:center;font-size:13px;letter-spacing:-.02em;font-weight:500;color:#5C6A6D;position:relative;white-space:nowrap}
.tabs i{height:30px;display:grid;place-items:center;margin:7px 0 3px;font-style:normal}
.plus{width:52px;height:30px;border-radius:15px;background:#007565;display:grid;place-items:center}
.badge{position:absolute;left:50%;margin-left:5px;top:3px;min-width:19px;height:19px;border-radius:10px;background:#007565;color:#fff;font-size:13px;font-weight:600;line-height:19px;box-shadow:0 0 0 2px #fff}
'''
def s(p,w=24,c='#5C6A6D',sw=1.7):return f'<svg width="{w}" height="{w}" viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round">{p}</svg>'
CAL='<rect x="3.5" y="4.5" width="17" height="16" rx="3"/><path d="M3.5 9.3h17M8 2.6v3.6M16 2.6v3.6"/>'
FILT=s('<path d="M4 7.5h16M7 12h10M10 16.5h4"/>',21,'#13201D',2)
CHEV=s('<path d="M9 5l7 7-7 7"/>',18,'#5C6A6D',2.2)
def tabs(se):
  h=57 if se else 91
  return f'''<div class="tabs" style="height:{h}px"><div class="jade"><i>{s(CAL,24,'#007565',2.2)}</i>Woche</div>
<div><i>{s('<path d="M3.5 13.5l3-7.5h11l3 7.5v5h-17zM3.5 13.5h5l1.2 2.4h4.6l1.2-2.4h5"/>')}</i>Anfragen<span class="badge">2</span></div>
<div style="color:#13201D"><i><span class="plus">{s('<path d="M12 5v14M5 12h14"/>',20,'#fff',2.4)}</span></i>Vorschlagen</div>
<div><i>{s('<circle cx="8.3" cy="12" r="5.6"/><circle cx="15.7" cy="12" r="5.6"/>')}</i>Treffen</div>
<div><i>{s('<circle cx="12" cy="8" r="4"/><path d="M4.5 20.5c0-4 3-6 7.5-6s7.5 2 7.5 6z"/>')}</i>Ich</div></div>'''
def page(n,se,body,css=''):
  w,h=(375,667) if se else (420,912)
  open(n+'.html','w').write(f'<!doctype html><html lang="de"><meta charset="utf-8"><style>{CSS}body{{width:{w}px;height:{h}px}}{css}</style><body><img class="status" src="bild/status-{"se" if se else "air"}.png">{body}{tabs(se)}</body></html>')
def circ(cx,cy,d,name=None,word=16,shift=0):
  st=f'left:{cx-d/2:.1f}px;top:{cy-d/2:.1f}px;width:{d}px;height:{d}px'
  if name:return f'<div class="c" style="{st}"><img src="bild/mensch-{name}.png"></div>'
  return f'<div class="c free" style="{st};font-size:{word}px"><svg viewBox="0 0 100 100"><circle cx="50" cy="50" r="47.5" fill="none" stroke="#007565" stroke-width="2.3" stroke-dasharray="6.4 5.54" stroke-linecap="round"/></svg><span style="margin-left:{shift}px">Und Sie?</span></div>'
def a(se):
  W=375 if se else 420; H=374 if se else 530; k=.513 if se else .612; m=20
  ox=W-1200*k; oy=-42 if se else 8
  X=lambda x:ox+x*k; Y=lambda y:oy+y*k
  d=88 if se else 108; cy=Y(500)
  top=26 if se else 72; fs=26 if se else 32
  faces=''.join(f'<img src="bild/mensch-{n}.png" style="width:34px;height:34px;border-radius:50%;box-shadow:0 0 0 2.5px #fff;margin-left:{0 if i==0 else -9}px">' for i,n in enumerate(['sophie','mara','nina','lukas']))
  body=f'''<div style="position:absolute;left:0;top:0;width:{W}px;height:{H}px;overflow:hidden;background:#D3CCF2">
<img src="bild/ort-reading-dusk.png" style="position:absolute;left:{ox}px;top:{oy}px;width:{1200*k}px">
{circ(X(740),cy,d,'jonas')}{circ(X(1053),cy,d,None,14 if se else 17)}</div>
<div class="round" style="right:20px;top:{top+2}px;background:#fff">{FILT}</div>
<div style="position:absolute;left:20px;top:{top}px;right:80px"><h1 style="font-size:{fs}px">Heute 19:30 ist<br>noch ein Platz frei</h1><p class="foot" style="margin-top:{4 if se else 8}px">Beispiele, keine echten Personen</p></div>
<div style="position:absolute;left:20px;right:20px;top:{H+(14 if se else 24)}px">
<h2 style="font-size:{22 if se else 28}px">Lesung im Literaturhaus</h2>
<p style="font-size:{15 if se else 17}px;line-height:1.4;margin-top:{3 if se else 6}px">mit Jonas, 36 · Neubau, 2 Std.</p>
<p class="sub" style="font-size:{15 if se else 17}px;line-height:1.4;margin-top:2px">„Ich lese zu viel und koche zu wenig.“</p>
<div class="pill" style="height:{50 if se else 54}px;margin-top:{14 if se else 24}px">Plan ansehen</div>
<div style="display:flex;align-items:center;height:{56 if se else 64}px;margin-top:{4 if se else 12}px;gap:12px"><span style="flex:1;font-size:{16 if se else 17}px;font-weight:500;white-space:nowrap;letter-spacing:-.012em">Noch 5 Pläne bis Sonntag</span><span style="display:flex">{faces}</span>{CHEV}</div></div>'''
  page('a-se' if se else 'a',se,body)
def b(se):
  W=375 if se else 420; pic=148 if se else 184; top=26 if se else 72
  iw=W-40; k=iw/1200; circle=78 if se else 86
  rows=[('Fr','29','Eislaufen am Rathausplatz','18:00 mit Sophie, 29','',['sophie']),
   ('Sa','30','Flohmarkt am Naschmarkt','11:00 mit Mara, 34',' · <span class="jade">zugesagt</span>',['mara']),
   ('','','Prater Hauptallee bis zum Lusthaus','14:00 mit Nina, 38','',['nina']),
   ('','','Bruegel-Saal im KHM','16:00 mit Lukas, 41','',['lukas']),
   ('So','31','Am Donaukanal spazieren','14:00 <span class="jade">Ihr Plan</span>',' · zwei möchten mit',['nina','lukas'])]
  rh=58 if se else 60
  R=''
  for i,(d,n,t,l,x,f) in enumerate(rows[:3] if se else rows):
    im=''.join(f'<img src="bild/mensch-{q}.png" style="width:44px;height:44px;border-radius:50%;box-shadow:0 0 0 2.5px #fff;margin-left:{0 if j==0 else -26}px">' for j,q in enumerate(f))
    line='border-top:1px solid #E9EDEF;' if d else ''
    R+=f'<div style="display:flex;align-items:center;height:{rh+(18 if se and len(t)>30 else 0)}px;{line}"><div style="width:46px;line-height:1.2"><b style="font-size:17px;font-weight:600;display:block">{d}</b><span class="sub" style="font-size:15px">{n}</span></div><div style="flex:1;min-width:0"><div style="font-size:{15.5 if se else 16}px;font-weight:600;letter-spacing:-.018em;line-height:1.3;padding-right:8px">{t}</div><div class="sub" style="font-size:15px;line-height:1.35;white-space:nowrap">{l}{x}</div></div><div style="display:flex">{im}</div></div>'
  h1='Bis Sonntag sind<br>vier Plätze frei'
  H=(110 if se else 172)
  oy=-(306 if se else 262)*k
  cy=H+pic-circle*.30
  body=f'''<div class="round" style="right:20px;top:{top+2}px">{FILT}</div>
<div style="position:absolute;left:20px;top:{top}px"><h1 style="font-size:{24 if se else 30}px">{h1}</h1><p class="foot sub" style="margin-top:{2 if se else 5}px">Beispiele, keine echten Personen</p></div>
<div style="position:absolute;left:20px;top:{H}px;width:{iw}px;height:{pic}px;border-radius:20px;overflow:hidden;background:#D3CCF2"><img src="bild/ort-reading-dusk.png" style="position:absolute;left:0;top:{oy}px;width:{iw}px"></div>
{circ(26+circle*.5+circle*.94,cy,circle,None,13 if se else 14,3)}{circ(26+circle*.5,cy,circle,'jonas')}
<div style="position:absolute;left:20px;right:20px;top:{H+pic+circle*.2+(10 if se else 14)}px"><h2 style="font-size:{20 if se else 22}px">Lesung im Literaturhaus</h2>
<p style="font-size:15px;line-height:1.4;margin-top:2px">Heute 19:30 mit Jonas, 36 · Neubau</p>
<div class="pill" style="height:48px;margin:{10 if se else 14}px 0 {10 if se else 14}px">Plan ansehen</div>{R}</div>'''
  page('b-se' if se else 'b',se,body)
for se in(0,1):a(se);b(se)
