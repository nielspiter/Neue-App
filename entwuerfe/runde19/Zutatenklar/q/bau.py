import re,pathlib
D=pathlib.Path('/tmp/ez/entwuerfe19/Zutatenklar')
sb=re.search(r'<div class=sb>(.*?</svg>)</div>',open('/tmp/ez/entwuerfe4/Zutatenklar/04-ergebnis.html').read()).group(1)
def ic(p,s=21,w=2,f='none'):return f'<svg width={s} height={s} viewBox="0 0 24 24" fill={f} stroke=currentColor stroke-width={w} stroke-linecap=round stroke-linejoin=round style="flex:none">{p}</svg>'
X=ic('<path d="M6 6l12 12M18 6L6 18"/>',20,2.2);SH=ic('<path d="M12 3v12M8 7l4-4 4 4M7 11H5v10h14V11h-2"/>');ST=ic('<path d="M12 3.500l2.600 5.400 5.900.8-4.300 4.100 1 5.900L12 16.900l-5.200 2.800 1-5.900L3.500 9.700l5.900-.8z"/>')
CA=ic('<path d="M2 7h5l2-3h6l2 3h5v13H2z"/><circle cx=12 cy=13 r=4 />',22);CH=ic('<path d="M9 5l7 7-7 7"/>',14,2.6);DN=ic('<path d="M6 9l6 6 6-6"/>',14,2.6)
WA=ic('<path d="M12 4L2.500 20h19zM12 10v4.500M12 17.300v.1"/>',20,2)
MARKS=[(219,582,366),(394,836,652),(419,887,811),(217,937,590)]
def mk(n,x0,y0,s):
  a,y,b=MARKS[n];l=(a-5-x0)*s;r=(b+6-x0)*s;t=(y-24-y0)*s;u=(y+24-y0)*s
  return f'<path d="M{l+3:.1f} {t:.1f}L{r:.1f} {t-.8:.1f}L{r-4:.1f} {u:.1f}L{l:.1f} {u+.8:.1f}Z" fill=#FFD05A /><path d="M{r-8:.1f} {t-.7:.1f}L{r:.1f} {t-.8:.1f}L{r-4:.1f} {u:.1f}L{r-12:.1f} {u:.1f}Z" fill=#FFC23A />'
def pic(x0,y0,s,w,h,ms,cls='',extra=''):
  return f'<div class="pic {cls}" style="width:{w}px;height:{h:.1f}px"><img src=q/demo-scan.jpg style="left:{-x0*s:.1f}px;top:{-y0*s:.1f}px;width:{1066*s:.1f}px"><svg width={w} height={h:.1f}>{"".join(mk(m,x0,y0,s) for m in ms)}</svg>{extra}</div>'
CSS='''*{box-sizing:border-box;margin:0;padding:0}html,body{height:100%;overflow:hidden}body{font:17px/22px "SF Pro Text",Inter,sans-serif;letter-spacing:-.011em;color:#111318;background:#fff;position:relative;-webkit-font-smoothing:antialiased}
.sb{height:54px;display:flex;justify-content:space-between;align-items:center;padding:10px 30px 0 40px;font-weight:600}.hi{position:absolute;bottom:8px;left:50%;width:136px;height:5px;margin-left:-68px;border-radius:3px;background:#111318}
.top{display:flex;gap:10px;padding:4px 20px 0}.r{width:44px;height:44px;border-radius:22px;background:#F3F4F7;display:flex;align-items:center;justify-content:center}.r:first-child{margin-right:auto}
.h{position:relative;display:inline-block;margin-top:14px;padding:3px 26px 5px 20px;font:600 38px/48px "Inter Display",Inter;letter-spacing:-.03em;white-space:nowrap}.h svg{position:absolute;inset:0;width:100%;height:100%;z-index:-1}
.sub{padding:7px 20px 0;white-space:nowrap}b{font-weight:600}
.pic{position:relative;overflow:hidden}.pic img,.pic svg{position:absolute}.pic svg{left:0;top:0;mix-blend-mode:multiply}
.nr{width:22px;height:22px;border-radius:11px;background:#111318;color:#fff;font:600 14px/22px Inter;text-align:center;flex:none}.pic .nr{position:absolute}
.row{display:flex;align-items:center;gap:10px;height:44px;margin:0 20px}.row>svg:last-child{margin-left:auto}
.al{margin:0 20px;background:#F3F4F7;border-radius:12px;padding:11px 10px;font-size:15px;line-height:20px}.al b{display:flex;gap:6px;letter-spacing:-.025em;margin-bottom:3px}.al b svg{width:18px;height:20px}
.all{margin:0 20px;display:flex;align-items:center;justify-content:space-between}
.k{position:absolute;left:20px;right:20px;bottom:34px;height:56px;border-radius:28px;background:#111318;color:#fff;font-weight:600;display:flex;align-items:center;justify-content:center}
.se .sb{height:20px;padding:0 8px;font-size:12px}.se .sb svg{height:10px}.se .hi{display:none}.se .k{bottom:10px;height:50px}.se .top{padding:2px 16px 0}.se .h{font-size:32px;line-height:38px;margin-top:6px;padding-left:16px}.se .sub{padding:4px 16px 0}.se .row,.se .al,.se .all{margin-left:16px;margin-right:16px}.se .al{padding:7px 10px}.se .al b{margin-bottom:1px}.se .pic .nr{width:20px;height:20px;line-height:20px;margin:1px 0 0 2px}.al b{text-wrap:balance}.se .row{letter-spacing:-.02em;gap:8px;font-size:16px}.se .k{left:16px;right:16px}
'''
AL=f'<div class=al><b><span>Nicht für Allergien: Lies dafür immer die Packung.</span></b><div>Kann Spuren enthalten: Milch. Spuren sind keine Zutat; ob sie dich betreffen, entscheidest du.</div></div>'
H='<div class=h><svg preserveAspectRatio=none viewBox="0 0 100 100"><path d="M0 2L100 0L97 98L0 100Z" fill=#FFD05A /><path d="M96.500 0H100L97 98H93.500Z" fill=#FFC23A /></svg>3 Zutaten fraglich</div>'
def page(se,body,f):
  D.joinpath(f).write_text(f'<!doctype html><html lang=de><meta charset=utf-8><title>Listinta Ergebnis</title><style>{CSS}</style><body class={"se" if se else "air"}><div class=sb>{sb}</div><div class=top><div class=r>{X}</div><div class=r>{CA}</div><div class=r>{SH}</div><div class=r>{ST}</div></div>{H}<div class=sub><b>Waldbeer-Fruchtgummi</b>, geprüft für Halal</div>{body}<div class=k>Hersteller fragen</div><div class=hi></div></body></html>')
AR='<div class=all style="height:%dpx"><div><b>Alle 12 Zutaten als Text</b><br><span style="font-size:15px;line-height:20px">Aroma: strittig, bei dir nicht fraglich</span></div>'+DN+'</div>'
for se in(0,1):
  w=375 if se else 420;m=16 if se else 20
  # a: ganzes Etikett, Nummern am Rand
  s=.44 if se else .558;x0=126 if se else 160;y0=556 if se else 503;h=((1012 if not se else 1010)-y0)*s
  nr=''.join(f'<div class=nr style="left:{4 if se else 6}px;top:{(y-y0)*s-11:.1f}px">{i+1}</div>' for i,(y) in enumerate((582,836,886)))
  rows=''.join(f'<div class=row><span class=nr>{i+1}</span><span><b>{a}:</b> {b}</span>{DN}</div>' for i,(a,b) in enumerate((('Gelatine','Tierart fehlt'),('Karmin','strittig, bei dir fraglich'),('Mono- und Diglyceride','Herkunft fehlt'))))
  page(se,f'<div style="height:{6 if se else 12}px"></div>'+pic(x0,y0,s,w,h,(0,1,2,3),extra=nr)+f'<div style="height:{0 if se else 4}px"></div>'+rows+f'<div style="height:{0 if se else 6}px"></div>'+AL+('' if se else AR%58),'a-se.html' if se else 'a.html')
  # b: drei Ausschnitte
  cw=w-2*m;bl=''
  for ms,y1,y2,xa,xb,t,u in(((0,),557,607,207,600,'Tierart fehlt','Meist Schwein oder Rind, seltener Fisch.'),((1,),811,861,207,690,'Strittig, bei dir fraglich','Roter Farbstoff aus Schildläusen.'),((2,3),861,963,207,852,'Herkunft fehlt','Pflanzlich oder tierisch, auch vom Schwein.')):
    sc=cw/(xb-xa)
    if se: sc=min(sc,.74)
    bl+=f'<div style="margin:0 {m}px">'+pic(xa,y1,sc,cw,(y2-y1)*sc,ms,'st')+f'<div class=why><div><b>{t}</b><br><span>{u}</span></div>{DN}</div></div>'
  st=f'<style>.st{{border-radius:12px}}.why{{display:flex;justify-content:space-between;align-items:center;height:{54 if se else 66}px;padding:0 2px {6 if se else 12}px}}.why span{{font-size:15px;line-height:20px}}.st img{{filter:brightness(1.1)}}</style>'
  page(se,st+f'<div style="height:{10 if se else 18}px"></div>'+bl+f'<div style="height:{8 if se else 12}px"></div>'+AL+('' if se else AR%58),'b-se.html' if se else 'b.html')
