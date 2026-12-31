import os,shutil,pathlib
D=pathlib.Path(__file__).parent; (D/'a').mkdir(exist_ok=True)
M='/home/user/wt/habgut/Apps/Habgut/Resources/Assets.xcassets/Moebel/'
for n in 'sofa regal regal2 lampe tisch teppich tv'.split(): shutil.copy(f'{M}m-{n}.imageset/m-{n}.png',D/'a')
from PIL import Image
im=Image.open('/home/user/wt/habgut/Apps/Habgut/Resources/DemoPhotos/demo-scan.jpg'); im.crop((620,200,1060,560)).save(D/'a/wand.jpg')
CSS='''*{box-sizing:border-box;margin:0}body{font-family:Inter,sans-serif;color:#0F1E2E;background:#fff;width:%dpx;height:%dpx;position:relative;overflow:hidden;font-size:17px;line-height:1.3;letter-spacing:-.2px}
.st{height:%dpx;display:flex;justify-content:space-between;padding:18px 32px 0 44px;font-weight:600;font-size:16px}.p{padding:0 20px}
.x{width:44px;height:44px;border-radius:50%%;background:#F2F5F9;display:grid;place-items:center;flex:none}
h1{font-size:%dpx;line-height:1.15;font-weight:600;letter-spacing:-.8px}.m{color:#56657A}.s{font-size:15px}.f{font-size:13px}
.btn{height:54px;border-radius:27px;background:#1F4E8C;color:#fff;font-weight:600;display:flex;align-items:center;justify-content:center;gap:12px}
.t{color:#1F4E8C;font-weight:600;height:44px;display:grid;place-items:center}
.n{width:28px;height:28px;border:1.5px solid #1F4E8C;border-radius:50%%;color:#1F4E8C;font-weight:600;font-size:14px;display:grid;place-items:center;flex:none}
.r{display:flex;gap:14px;align-items:center}.rule{height:1px;background:#E3E9F1}svg{fill:none;stroke:#1F4E8C;stroke-width:1.9;stroke-linecap:round;stroke-linejoin:round}
.tile{border:1px solid #D5DEEA;border-radius:16px;display:flex;flex-direction:column;justify-content:space-between;padding:14px 16px;font-weight:600}'''
X='<div class=x><svg width=16 height=16 viewBox="0 0 16 16" style="stroke:#0F1E2E;stroke-width:2.2"><path d="M2 2l12 12M14 2L2 14"/></svg></div>'
CAM='<svg width=24 height=20 viewBox="0 0 24 20" style="stroke:#fff"><path d="M3 5h4l2-3h6l2 3h4v13H3z"/><circle cx=12 cy=11 r=4 /></svg>'
IC={'Einbruch':'<path d="M7 28V4h16v24M3 28h26M18 16h1"/><path d="M23 9l6 0M26 6v6" stroke-width=0 />','Wasser':'<path d="M16 3c6 8 9 12 9 16a9 9 0 0 1-18 0c0-4 3-8 9-16z"/>','Feuer':'<path d="M16 3c1 6 9 9 9 17a9 9 0 0 1-18 0c0-4 2-6 4-8 0 3 1 4 3 5 1-5-1-9 2-14z"/>','Sturm':'<path d="M3 11h16a4 4 0 1 0-4-4M3 17h22a4 4 0 1 1-4 5M3 23h11a3 3 0 1 1-3 4"/>'}
def page(name,body):
  for se in (0,1):
    w,h=(375,667) if se else (420,912)
    (D/f'{name}{"-se" if se else ""}.html').write_text('<!doctype html><meta charset=utf-8><style>'+CSS%(w,h,20 if se else 59,28 if se else 34)+'</style><div class=st>'+('' if se else '<span>9:41</span><span>5G</span>')+'</div>'+body(se,w,h))
def z1(se,w,h):
  t=84 if se else 132
  tiles=''.join(f'<div class=tile style="height:{t}px"><svg width=30 height=30 viewBox="0 0 32 32">{IC[k]}</svg>{k}</div>' for k in IC)
  steps=''.join(f'<div class=r style="padding:{5 if se else 9}px 0"><div class=n>{i+1}</div><div class=s>{s}</div></div>' for i,s in enumerate(['Der Reihe nach das Dringende erledigen','In deiner Wohnung antippen, was betroffen ist','Schadensliste als PDF weitergeben']))
  return f'''<div class=p style="padding-top:{12 if se else 8}px"><div style="display:flex;justify-content:space-between;gap:12px"><h1>Was ist passiert?</h1>{X}</div>
<div style="margin-top:4px">Bei Gefahr zuerst raus und die Feuerwehr rufen.</div>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:{14 if se else 22}px">{tiles}</div>
<div class=tile style="flex-direction:row;height:54px;align-items:center;margin-top:10px">Anderes</div>
<div class=r style="justify-content:space-between;height:{52 if se else 64}px;margin-top:6px"><span>Tag des Schadens</span><span style="background:#F2F5F9;border-radius:8px;padding:7px 11px">31. Dez. 2026</span></div><div class=rule></div>
<div style="font-size:20px;font-weight:600;margin:{12 if se else 24}px 0 {4 if se else 8}px">So geht es weiter</div>{steps}</div>'''
def z2(se,w,h):
  W=w-40; sc=(W-6)/6.4; H=int(3.61*sc)
  def pic(n,cx,depth,l,t,wd,ht,op=1):
    fl=1.9*.669
    return f'<img src=a/m-{n}.png style="position:absolute;left:{(cx+l)*sc:.1f}px;top:{(fl+depth*.743+t)*sc:.1f}px;width:{wd*sc:.1f}px;height:{ht*sc:.1f}px;opacity:{op}">'
  room=pic('teppich',3.1,2.25,-1.26,-.629,2.52,1.26)+pic('tv',5.4,0,-.655,-1.129,1.31,.535)+pic('regal',.6,.2,-.435,-1.299,1.255,1.755)+pic('regal2',1.45,.2,-.435,-1.299,1.255,1.755)+pic('lampe',4.55,.25,-.25,-1.174,.585,1.415)+pic('sofa',3.1,.45,-1.18,-.849,2.45,1.32)+pic('tisch',3.1,2.15,-.675,-.514,1.405,.87)
  steps=''.join(f'<div class=r style="padding:{5 if se else 9}px 0"><div class=n>{i+1}</div><div class="{"s" if se else ""}">{s}</div></div>' for i,s in enumerate(['Aus einer Ecke fotografieren, dann passt am meisten drauf.','Licht an. Schranktüren auf, wenn der Inhalt mit soll.','Bitte ohne Personen, Briefe und Unterlagen im Bild.']))
  return f'''<div class=p style="padding-top:{12 if se else 8}px"><div style="display:flex;justify-content:space-between;gap:12px"><h1>Hier ist kein Hausrat zu erkennen</h1>{X}</div>
<div class=r style="margin-top:{8 if se else 14}px"><img src=a/wand.jpg style="width:{56 if se else 72}px;height:{44 if se else 56}px;border-radius:10px;object-fit:cover"><div class="m s">Dieses Foto zählt nicht mit.</div></div>
<div style="margin-top:{10 if se else 20}px;border:3px solid #5479AC;border-bottom:0;height:{H}px;position:relative;overflow:hidden;background:linear-gradient(#DDE6F1 {1.9*.669*sc:.0f}px,#F0F4F9 0)">{room}
<svg width={W-6} height={H} style="position:absolute;inset:0;stroke:none"><path d="M26 {H-26}L4 {H*.0:.0f}H{W-6}V{H*.8:.0f}Z" fill="#1F4E8C" opacity=.13 /></svg>
<div style="position:absolute;left:8px;bottom:8px;width:40px;height:40px;border-radius:50%;background:#1F4E8C;display:grid;place-items:center">{CAM}</div></div>
<div style="margin-top:{6 if se else 14}px">{steps}</div></div>
<div style="position:absolute;left:20px;right:20px;bottom:{4 if se else 34}px"><div class=btn>{CAM}Noch einmal fotografieren</div><div class=t>Von Hand eintragen</div></div>'''
page('z1',z1);page('z2',z2)
