import re,os
D=os.path.dirname(os.path.abspath(__file__))
old=open('/tmp/ez/entwuerfe5/Wohnidee/02-start.html').read()
SB=re.search(r'(<svg width=66.*?</svg>)',old,re.S).group(1)
TAB=re.search(r'(<div class=tab>.*?</div></div>)<div class=sb>',old,re.S).group(1)
CK='<svg width=16 height=16 viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width=3 stroke-linecap=round stroke-linejoin=round><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>'
CH='<svg class=ch width=15 height=15 viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width=2.6 stroke-linecap=round stroke-linejoin=round><path d="M9 5l7 7-7 7"/></svg>'
def css(w,h,se):
  return f'''@font-face{{font-family:SG;src:url(a_bilder/SchibstedGrotesk-Regular.ttf);font-weight:400}}@font-face{{font-family:SG;src:url(a_bilder/SchibstedGrotesk-SemiBold.ttf);font-weight:600}}
*{{box-sizing:border-box;margin:0;padding:0}}html,body{{width:{w}px;height:{h}px;overflow:hidden;background:#fff}}body{{position:relative;font:400 17px/22px SG;color:#111318;-webkit-font-smoothing:antialiased}}
.a{{position:absolute}}.n{{white-space:nowrap}}.b{{font-weight:600}}.m{{color:#5F6672}}
.sb{{position:absolute;z-index:9;left:0;right:0;top:0;height:54px;display:flex;justify-content:space-between;align-items:center;padding:10px 30px 0 40px;font-weight:600;font-family:Inter}}
.sbs{{position:absolute;z-index:9;left:0;right:0;top:0;height:20px;text-align:center;font:600 13px/20px Inter}}
.hi{{position:absolute;bottom:8px;left:50%;width:136px;height:5px;margin-left:-68px;border-radius:3px;background:#111318}}
.tab{{position:absolute;left:0;right:0;bottom:0;height:{58 if se else 84}px;display:flex;padding:{6 if se else 8}px 6px 0;font-size:13px;line-height:16px;color:#5F6672;background:#fff;border-top:1px solid #E4E6EB}}
.tab>div{{flex:1;display:flex;flex-direction:column;align-items:center;gap:2px}}.tab .on{{color:#111318;font-weight:600}}
.btn{{position:absolute;left:20px;right:20px;height:54px;border-radius:27px;display:flex;align-items:center;justify-content:center;font-weight:600;background:#2B3BE8;color:#fff}}
.pill{{position:absolute;height:44px;border-radius:22px;background:#fff;box-shadow:0 1px 6px rgba(0,0,0,.16);padding:0 16px;display:flex;align-items:center;gap:8px;font-weight:600}}
.tag{{position:absolute;height:32px;border-radius:16px;background:#fff;padding:0 13px;display:flex;align-items:center;font-weight:600;font-size:15px}}
.bar{{position:absolute;left:0;right:0;display:flex;gap:2px;background:#fff}}.bar>div{{display:flex;align-items:center;justify-content:center;font-weight:600;font-size:16px;gap:9px}}
.t{{font-weight:600;letter-spacing:-.5px;text-wrap:balance}}.ph{{position:absolute;overflow:hidden;background-repeat:no-repeat}}.ch{{flex:none}}'''
def bar(w,top,h,mid):
  u=w/800;f=[(85,'#2B3BE8','#fff',CK),(75,'#2B3BE8','#fff',CK),(300,'#111318','#fff',mid),(160,'#DFE2E9','#111318','4'),(80,'#DFE2E9','#111318','5')]
  return f'<div class=bar style="top:{top}px;height:{h}px">'+''.join(f'<div style="width:{v*u-2:.1f}px;background:{b};color:{c}">{t}</div>' for v,b,c,t in f)+'<div style="flex:1;background:#F1F2F6"></div></div>'
def frame(w,h,se,body,name):
  s='<div class=sbs>9:41</div>' if se else f'<div class=sb><span>9:41</span>{SB}</div>'
  open(f'{D}/{name}{"-se" if se else ""}.html','w').write(f'<!doctype html><html lang=de><meta charset=utf-8><style>{css(w,h,se)}</style><body>{body}{TAB}{s}{"" if se else "<div class=hi></div>"}</body></html>')
T='Flacher Couchtisch aus heller Eiche'
for se,w,h in((0,420,912),(1,375,667)):
  btop=h-(58 if se else 84)-54-(10 if se else 16)
  # a: ganzes Zimmer, eine Stelle, ein Lot bis zum Preisfeld
  P=356 if se else 540; W=P*4/3; B=46 if se else 52
  sx=w/2; sy=P*.75
  veil=60 if se else 96
  a=f'''<div class=ph style="left:0;top:0;width:{w}px;height:{P}px;background-image:url(a_bilder/DemoProgress.jpg);background-size:{W}px {P}px;background-position:{w/2-W/2}px 0"></div>
<div class=a style="left:0;right:0;top:0;height:{veil}px;background:linear-gradient(rgba(255,255,255,.72),rgba(255,255,255,0))"></div>
<svg class=a style="left:0;top:0" width={w} height={P+2}><path d="M{sx} {sy}V{P+2}" stroke="#fff" stroke-width=6 /><path d="M{sx} {sy}V{P+2}" stroke="#111318" stroke-width=3 /><circle cx={sx} cy={sy} r=9 fill="#fff" stroke="#111318" stroke-width=4 /></svg>
<div class=pill style="left:20px;top:{28 if se else 60}px">Wohnzimmer{CH}</div>
{bar(w,P+2,B,f'<span class=n style="font-size:{18 if se else 21}px">150–300 €</span>')}
<div class="a t" style="left:20px;right:20px;top:{P+2+B+(14 if se else 26)}px;font-size:{27 if se else 32}px;line-height:{32 if se else 38}px;display:flex;align-items:center;justify-content:space-between"><span>{T.replace(' aus','<br>aus')}</span>{CH}</div>
<div class="a n" style="left:20px;top:{P+2+B+(14+64+8 if se else 26+76+12)}px"><span class=m>Am Ende bleiben</span> <span class=b>mind. 100 € von 800 €</span></div>
<div class=btn style="top:{btop}px">Als erledigt abhaken</div>'''
  frame(w,h,se,a,'a')
  # b: heute | so ein Stück, Urteil oben
  pt=146 if se else 212; ph=236 if se else 350; IW=640 if se else 860; IH=IW*.75; hw=(w-2)/2
  def half(img,l): 
    ox=hw/2-.465*IW; oy=min(0,max(ph-IH, ph*.56-.775*IH))
    return f'<div class=ph style="left:{l}px;top:{pt}px;width:{hw}px;height:{ph}px;background-image:url(a_bilder/{img}.jpg);background-size:{IW}px {IH}px;background-position:{ox}px {oy}px"></div>'
  bt=pt+ph+2;bh=40 if se else 46
  b=f'''<div class="a n b" style="left:20px;top:{24 if se else 62}px;height:44px;display:flex;align-items:center;gap:8px">Wohnzimmer{CH}</div>
<div class="a t" style="left:20px;right:20px;top:{68 if se else 112}px;font-size:{28 if se else 34}px;line-height:{33 if se else 40}px">{T.replace(' aus','<br>aus')}</div>
{half('DemoProgress',0)}{half('DemoStep3',hw+2)}
<div class=tag style="left:{12 if se else 20}px;top:{pt+12}px">Heute</div><div class=tag style="left:{hw+2+12}px;top:{pt+12}px">Beispiel</div>
{bar(w,bt,bh,'3')}
<div class="a n" style="left:20px;right:20px;top:{bt+bh+(12 if se else 26)}px;display:flex;align-items:center;justify-content:space-between"><span style="font-size:{32 if se else 42}px;line-height:{40 if se else 52}px;letter-spacing:-1px">150–300 €</span><span style="display:flex;align-items:center;gap:8px" class=b>Maße und Suche{CH}</span></div>
<div class="a n" style="left:20px;top:{bt+bh+(12+42 if se else 26+60)}px"><span class=m>Am Ende bleiben</span> <span class=b>mind. 100 € von 800 €</span></div>
<div class=btn style="top:{btop}px">Als erledigt abhaken</div>'''
  frame(w,h,se,b,'b')
