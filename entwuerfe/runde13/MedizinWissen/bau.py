from pathlib import Path
O=["Insulinresistenz der Muskulatur","Zu viel Insulin im Blut","Absoluter Insulinmangel durch Zerstörung der B-Zellen","Zu wenig Glukagon im Blut","Verminderte Zuckerneubildung in der Leber"]
Q="Welcher Mechanismus erklärt die Beschwerden am ehesten?"
F="Eine 19-jährige Frau hat Durst, muss oft Wasser lassen und hat in 3 Wochen 5 kg abgenommen. Blutzucker: 412&nbsp;mg/dl (22,9&nbsp;mmol/l)."
css='''*{box-sizing:border-box;margin:0}body{font-family:Inter;background:#F6F7F9;color:#14161B;font-size:17px;line-height:22px;letter-spacing:-.2px;height:100vh;overflow:hidden;position:relative}
.st{height:%(st)spx;padding:20px 34px 0;font-weight:600;font-size:16px}.h{display:flex;justify-content:space-between;align-items:center;padding:6px 20px}.x{width:44px;height:44px;border-radius:50%%;background:#fff;border:1px solid #E3E6EB;display:grid;place-items:center}
.n{font-weight:600;font-size:15px}.m{padding:%(pt)spx 20px 0}h1{font-size:%(h1)spx;line-height:1.18;letter-spacing:-.6px;font-weight:600}h2{font-size:22px;line-height:27px;font-weight:600;letter-spacing:-.4px}h3{font-size:20px;line-height:25px;font-weight:600;letter-spacing:-.3px}
.f{margin-top:12px;color:#14161B}.o{display:flex;gap:12px;align-items:center;min-height:%(oh)spx;padding:8px 0;border-top:1px solid #E3E6EB}.d{flex:none;width:28px;height:28px;border-radius:50%%;background:#fff;border:1px solid #E3E6EB;display:grid;place-items:center;font-size:14px;font-weight:600}
.r{color:#C5303A}.r .d{background:#C5303A;border-color:#C5303A;color:#fff}.b{position:absolute;left:0;right:0;bottom:0;background:#F6F7F9;border-top:1px solid #E3E6EB;padding:14px 20px %(pb)spx;display:flex;gap:10px}.p{flex:1;height:54px;border-radius:31px;background:#fff;border:1px solid #E3E6EB;display:flex;gap:9px;align-items:center;justify-content:center;font-weight:600}
.g{width:26px;height:13px;border-radius:2px;background:linear-gradient(90deg,#17a653 78%%,#8fdcae 78%%)}.s{color:#5C616C;font-size:15px;line-height:20px}.w{position:relative;overflow:hidden;margin:8px -20px 0;border:solid #E3E6EB;border-width:1px 0}.w img{position:absolute;filter:brightness(1.12) contrast(1.08) saturate(.6)}.k{position:absolute;border-radius:2px}'''
sv=lambda d:f'<svg width=18 height=18 viewBox="0 0 18 18" fill=none stroke=#14161B stroke-width=2 stroke-linecap=round>{d}</svg>'
foot='<div class=b><div class=p>'+sv('<path d="M2 9h14M5 13c1 2 7 2 7-1M12 5c-1-3-7-2-6 1"/>')+'Ausschließen</div><div class=p><i class=g></i>Aufdecken</div></div>'
def opt(i,extra=''):return f'<div class=o><span class=d>{"ABCDE"[i]}</span><span>{O[i]}</span></div>'
def win(W,rows):
  s=1.27*W;h=s*2048/1432;top=.604*h
  def k(x,y,w,c,hh=.031):return f'<i class=k style="left:{x*s-24}px;top:{y*h-top}px;width:{w*s}px;height:{hh*h}px;background:{c}"></i>'
  return f'<div class=w style="height:{rows*.0375*h+(6 if rows==3 else 18)}px"><img src=q/s.jpg style="width:{s}px;left:-24px;top:{-top}px">'+k(.172,.655,.44,'linear-gradient(90deg,#17a653 93%,#9be3b7 93%)')+k(.208,.692,.33,'#B9BEC6')+'</div>'
for se in(0,1):
  W=375 if se else 420
  c=css%dict(st=20 if se else 59,pt=6 if se else 14,h1=25 if se else 29,oh=46 if se else 56,pb=14 if se else 48)
  head=f'<div class=st>{"" if se else "9:41"}</div><div class=h><div class=x>{sv("<path d=\'M4 4l10 10M14 4L4 14\'/>")}</div><div class=n>1 von 5</div></div>'
  z1=f'<div class=m><h1>{Q}</h1><p class=f>{F}</p><div style="margin-top:{12 if se else 20}px">'+''.join(opt(i) for i in range(5))+'</div></div>'
  z2=f'<div class=m><h2><span class=r>Nicht ganz.</span> Noch ein Versuch.</h2><div class="o r" style="border:0;padding:12px 0 6px"><span class=d>A</span><span style="flex:1">{O[0]}<br><span style="font-size:15px;line-height:20px">Typisch für Typ 2, der meist schleichend beginnt.</span></span></div><p class=s style="margin-top:8px">Hier steht es in deinem Skript</p>{win(W,3 if se else 5)}<h3 style="margin-top:16px">{Q}</h3><div class=s style="height:44px;display:flex;align-items:center;gap:6px;color:#14161B">Fall noch einmal lesen <b>⌄</b></div>'+''.join(opt(i) for i in range(1,5))+'</div>'
  for n,b in(('z1',z1),('z2',z2)):Path(f'{n}{"-se" if se else ""}.html').write_text(f'<meta charset=utf8><style>{c}</style><body>{head}{b}{foot}')
Path('index.html').write_text('<meta charset=utf8><title>MedizinWissen</title>'+''.join(f'<img src={n}.png width=300>' for n in('z1','z1-se','z2','z2-se')))
