import re,random
K=''':root{--ink:#17131A;--mu:#66616C;--li:#EBEAEF;--soft:#F4F3F7;--ac:#5B2350}*{box-sizing:border-box;margin:0}html,body{width:100vw;height:100vh;overflow:hidden}body{font-family:Inter;color:var(--ink);background:#fff;font-size:17px;line-height:22px;-webkit-font-smoothing:antialiased}
.st{height:59px;padding:21px 0 0 48px;font-weight:600}.p{padding:8px 20px 0}h1{font-size:34px;line-height:41px;font-weight:600;letter-spacing:-.6px}.m{color:var(--mu)}.f{font-size:13px;line-height:18px}
.main,.sec{height:54px;border-radius:27px;display:flex;align-items:center;justify-content:center;font-weight:600;gap:10px}.main{background:var(--ac);color:#fff}.sec{background:var(--soft)}
.foot{position:absolute;left:20px;right:20px}.box{border-radius:32px;background:linear-gradient(#73346A,#5B2350 40%);padding:7px;box-shadow:0 6px 14px rgba(50,15,45,.24);position:relative}
.in{border-radius:25px;background:#F9F7FA;box-shadow:inset 0 4px 10px rgba(60,20,55,.22);height:100%;position:relative}
.clasp{position:absolute;left:38%;width:24%;height:10px;bottom:-4px;border-radius:5px;background:#6a2e60}
.step{display:flex;gap:12px;align-items:flex-start;padding:7px 0}.n{width:28px;height:28px;border-radius:14px;background:var(--soft);color:var(--ac);font-weight:600;font-size:15px;display:flex;align-items:center;justify-content:center;flex:none}.step p{padding-top:3px}
.x{width:44px;height:44px;border-radius:22px;background:var(--soft);display:flex;align-items:center;justify-content:center;font-size:19px;font-weight:600;flex:none}
.r{display:flex;justify-content:space-between;align-items:center;padding:0 12px;height:46px}.bar{width:34px;height:8px;border-radius:4px;background:#E4E2E9}.hl{background:#fff;border:2px solid var(--ac);border-radius:12px;font-weight:600;color:var(--ac)}
.tab{position:absolute;left:0;right:0;bottom:0;border-top:1px solid var(--li);display:flex;background:#fff;font-size:11px;font-weight:600;color:var(--mu);padding-top:33px}.tab b{flex:1;text-align:center;font-weight:600}.tab b:first-child{color:var(--ink)}
@media(max-width:400px){.st{height:20px;padding:0;font-size:12px;text-align:center;line-height:20px}h1{font-size:30px;line-height:36px}.step{padding:4px 0}.r{height:34px!important}}
'''
def page(css,body): return f'<!doctype html><html lang=de><meta charset=utf-8><style>{css}</style><body>{body}</body></html>'
z1='''<div class=st>18:07</div><div class=p><div style="display:flex;gap:12px;align-items:flex-start"><div style="flex:1"><h1>Etikett nicht lesbar</h1></div><div class=x>✕</div></div>
<p class=m style="margin-top:4px">Diese Zeilen müssen scharf sein.</p>
<div class=box id=b style="margin-top:16px"><div class=in style="padding:10px 12px"><div class="r m f" style="height:24px"><span>Nährwerte</span><span>je 100 g</span></div>
<div class="r m"><span>Fett</span><i class=bar></i></div><div class=hl><div class=r><span>Kohlenhydrate</span><span>? g</span></div><div class=r style="font-size:15px"><span>davon mehrwertige Alkohole</span><span>? g</span></div></div><div class="r m"><span>Eiweiß</span><i class=bar></i></div></div><div class=clasp></div></div>
<div style="margin-top:22px"><div class=step><span class=n>1</span><p>Tabelle flach und ganz ins Bild.</p></div><div class=step><span class=n>2</span><p>Nah heran, bis die Zahlen scharf sind.</p></div><div class=step><span class=n>3</span><p>So drehen, dass nichts spiegelt.</p></div></div>
<div class=tall style="display:flex;gap:12px;align-items:center;margin-top:16px"><img src=a/demo-scan.jpg style="width:56px;height:56px;border-radius:12px;object-fit:cover"><p class="m f">Dein Foto. Wir raten keine Zahl, und der Versuch zählt nicht als Analyse.</p></div></div>
<div class=foot style="bottom:28px"><div class=main>Etikett neu fotografieren</div><div class=sec style="margin-top:10px">Selbst eintragen</div></div>'''
z1=z1.replace('class=tall style="display:flex;','class=tall style="')if 0 else z1
open('Ketoblick/z1.html','w').write(page(K+'@media(max-width:400px){.tall{display:none!important}.foot{bottom:14px!important}}',z1))
def chip(img,n,g,on): return f'<div style="flex:1;border-radius:16px;padding:6px;background:{"#fff" if on else "var(--soft)"};border:2px solid {"var(--ac)" if on else "transparent"}"><img src=a/{img} style="width:100%;height:var(--ph);border-radius:10px;object-fit:cover;display:block"><div class=f style="margin-top:5px;white-space:nowrap;overflow:hidden">{n}</div><b style="font-size:15px;font-weight:600">{g}</b></div>'
z2='''<div class=st>8:41</div><div class=p><h1>Heute passen 30 g rein</h1><p class=m style="margin-top:4px">Netto-Kohlenhydrate. Tippe an, was wie viel Platz braucht.</p>
<div class=box style="margin-top:16px;height:var(--bh);border-radius:44px;padding:12px"><div class=in style="border-radius:33px;overflow:hidden"><div style="position:absolute;left:3px;top:3px;bottom:3px;width:36%;border-radius:30px 12px 12px 30px;background:linear-gradient(transparent 40%,rgba(15,6,14,.78)),url(a/demo-tofu.jpg) center/cover;color:#fff;display:flex;flex-direction:column;justify-content:flex-end;padding:14px"><b style="font-size:28px;line-height:32px;font-weight:500">11 g</b><span class=f>Beispiel</span></div>
<div style="position:absolute;left:37%;right:0;top:0;bottom:0;display:flex;flex-direction:column;align-items:center;justify-content:center;color:var(--ac)"><div style="font-size:84px;line-height:82px;font-weight:300;letter-spacing:-3px">19<span style="font-size:34px;letter-spacing:0"> g</span></div><b style="font-size:22px;font-weight:600">frei</b></div></div><div class=clasp></div></div>
<div style="display:flex;gap:8px;margin-top:22px">'''+chip('demo-ei.jpg','Spiegeleier','3 g',0)+chip('demo-tofu.jpg','Halloumi-Salat','11 g',1)+chip('demo-scan.jpg','Spaghetti','46 g',0)+'''</div>
<p class="m f" style="margin-top:12px">Nur Beispiele, noch ist nichts eingetragen.</p></div>
<div class=foot style="bottom:var(--fb);display:flex;gap:10px"><div class=main style="flex:1">Essen fotografieren</div><div class=sec style="padding:0 19px">Ohne Foto</div></div><div class=tab style="height:var(--tb)"><b>Heute</b><b>Verlauf</b><b>Ich</b></div>'''
open('Ketoblick/z2.html','w').write(page(K+':root{--bh:290px;--ph:76px;--fb:97px;--tb:83px}@media(max-width:400px){:root{--bh:184px;--ph:44px;--fb:63px;--tb:49px}.tab{padding-top:30px}}',z2))
S='''@font-face{font-family:On;font-weight:400;src:url(a/Onest-Regular.ttf)}@font-face{font-family:On;font-weight:600;src:url(a/Onest-SemiBold.ttf)}@font-face{font-family:Ou;font-weight:300;src:url(a/Outfit-Light.ttf)}@font-face{font-family:Ou;font-weight:500;src:url(a/Outfit-Medium.ttf)}
:root{--ink:#142338;--mu:#55617A;--li:#DCE3EC;--ac:#2A7D11;--re:#B3261E;--ah:#C3CBD8}*{box-sizing:border-box;margin:0}html,body{width:100vw;height:100vh;overflow:hidden}body{font-family:On;color:var(--ink);background:#F8FAFD;font-size:17px;line-height:22px;-webkit-font-smoothing:antialiased}
h1{font:500 28px/34px Ou;letter-spacing:-.28px}.p{padding:66px 20px 0}.m{color:var(--mu)}.f{font-size:13px;line-height:18px}.s{font-size:15px;line-height:20px}
.main{height:56px;border-radius:28px;background:var(--ac);color:#fff;font-weight:600;display:flex;align-items:center;justify-content:center}.txt{height:44px;color:var(--ac);font-weight:600;display:flex;align-items:center;justify-content:center}
.step{display:flex;gap:14px;padding:9px 0}.n{font:300 28px/26px Ou;color:var(--ac);width:18px;flex:none}.b{font-weight:600}.foot{position:absolute;left:20px;right:20px;bottom:34px}.row{border-top:1px solid var(--li);display:flex;gap:14px;padding:13px 0;align-items:center}
.tab{position:absolute;left:0;right:0;bottom:0;height:83px;border-top:1px solid var(--li);background:#F8FAFD;display:flex;font-size:11px;color:var(--mu);font-weight:600;padding-top:34px}.tab b{flex:1;text-align:center}.tab b:first-child{color:var(--ac)}
@media(max-width:400px){.p{padding-top:28px}.foot{bottom:12px}.tab{height:58px;padding-top:32px}.step{padding:6px 0}.tall{display:none}}'''
dots=["#..##.##..###..","#....##.######.","#.#.##....####.","#.#..##.#.##..#","##.........####",".#.#.......#.#.","####.........#.","##.........#.##",".###.......#.#.","##.#.........##","..##.........#.","..###.#.#..##.#","#...#.#######.#","#.....###...#.#",".#.#.......#..."]
def code():
  s=''.join(f'<circle cx={x+.5} cy={y+.5} r=.4 />' for y,r in enumerate(dots) for x,c in enumerate(r) if c=='#')
  return f'<svg viewBox="0 0 15 15" width=92 height=92 fill=#142338>{s}<rect x=4.8 y=4.8 width=5.4 height=5.4 rx=1.2 fill=none stroke=#142338 stroke-width=.8 /><rect x=6.6 y=6.6 width=1.8 height=1.8 rx=.6 /></svg>'
def bars():
  random.seed(4);s='';
  for r in range(6):
    x=0
    while x<118:
      w=random.choice([2,2,3,4,5]);
      s+=f'<rect x={x} y={r*9} width={min(w,120-x)} height=8.2 rx=1 />';x+=w+random.choice([2,2,3,4])
  return f'<svg width=120 height=54 fill=#142338>{s}</svg>'
def fr(inner,t,l):
  c='<path d="M2 20V10a8 8 0 0 1 8-8h10" fill=none stroke=#2A7D11 stroke-width=3 stroke-linecap=round />'
  cs=''.join(f'<svg width=24 height=24 style="position:absolute;{p};transform:rotate({a}deg)">{c}</svg>' for p,a in(('left:0;top:0',0),('right:0;top:0',90),('right:0;bottom:0',180),('left:0;bottom:0',270)))
  return f'<div class=k><div style="width:148px;flex:none;display:flex;justify-content:center"><div style="position:relative;padding:14px;display:flex">{cs}{inner}</div></div><div><div class=b>{t}</div><div class="s m" style="margin-top:2px">{l}</div></div></div>'
z='''<style>.k{display:flex;gap:18px;align-items:center;height:172px;border:1px solid var(--li);border-radius:18px;background:#fff;padding:0 16px 0 14px;margin-top:12px}@media(max-width:400px){.k{height:138px;margin-top:10px}}</style><div class=p><div style="display:flex;justify-content:space-between"><h1>Kein Code im Foto</h1><b style="color:var(--ac);line-height:34px">Abbrechen</b></div><p style="margin:6px 0 16px">Dieses Feld muss ganz auf dem Bild sein.</p>'''+fr(code(),'Am Handy','Ein Bildschirmfoto der Bordkarte machen.')+fr(bars(),'Auf Papier','Glatt hinlegen, nah heran, ohne Schatten.')+'''<p class="m f tall" style="margin-top:16px">Wird nur auf diesem iPhone gelesen. Bild und Name werden nicht gespeichert.</p></div>
<div class=foot><div class=main>Anderes Foto wählen</div><div class=txt>Zurück zur Kamera</div><div class=txt>Von Hand eintragen</div></div>'''
open('Startbahn/z1.html','w').write(page(S,z))
pl='M23 12C23 11 21.8 10.3 20.3 10.3L15.2 10.3 9.3 1.5 7.2 1.5 10.1 10.3 5.3 10.3 3.2 7.7 1.5 7.7 2.7 12 1.5 16.3 3.2 16.3 5.3 13.7 10.1 13.7 7.2 22.5 9.3 22.5 15.2 13.7 20.3 13.7C21.8 13.7 23 13 23 12Z'
z='''<div class=p><h1>LH 400 ist laut Plan schon weg</h1><p class="s m" style="margin-top:2px">Umstieg Frankfurt · Fr. 1. Jan.</p>
<div style="position:relative;height:104px;margin-top:14px"><div style="position:absolute;left:0;right:0;top:50px;border-top:3px dashed var(--re);left:46px;right:46px"></div><svg viewBox="0 0 24 24" width=34 style="position:absolute;left:0;top:34px;transform:rotate(-20deg)" fill=#A9B4C6><path d="'''+pl+'''"/></svg><svg viewBox="0 0 24 24" width=34 style="position:absolute;right:0;top:34px" fill=#142338><path d="'''+pl+'''"/></svg>
<div style="position:absolute;left:0;right:0;top:8px;text-align:center;font:500 22px/28px Ou;color:var(--re)">2 h 10 min zu spät</div><div style="position:absolute;left:0;top:72px"><b class=s>10:05</b><div class="f m">Abflug LH 400</div></div><div style="position:absolute;right:0;top:72px;text-align:right"><b class=s>12:15</b><div class="f m">Ankunft geschätzt</div></div></div>
<div style="margin-top:26px"><div style="display:flex;gap:14px"><span class=n>1</span><div style="flex:1"><div class=b>Um Umbuchung bitten</div><div class="s m">Fragen Sie jetzt die Airline nach einer Umbuchung.</div><div class=main style="margin:12px 0 18px">Text kopieren</div></div></div>
<div class=row><span class=n>2</span><div style="flex:1"><div class=b>Neuen Anschluss eintragen</div><div class="s m">LH 400 bleibt als verpasst unter „Rechte“.</div></div>›</div>
<div class=row><span class=n>3</span><div style="flex:1"><div class=b>Rechte prüfen</div><div class="s m">Bei einer Buchung zählt die Ankunft am letzten Ziel, nicht die in Frankfurt.</div></div>›</div><div class=row style="justify-content:space-between"><span>Wann kamen Sie wirklich an?</span><b class=s style="color:var(--ac)">Eintragen</b></div><div class=row><div style="flex:1"><div class=b>New York JFK → Wien</div><div class="s m">Mi. 6. Jan. · 18:40 · OS 88</div></div>›</div></div>
<p class="m f" style="border-top:1px solid var(--li);padding-top:12px">Avinota weiß nicht, wie Sie gebucht haben und ob LH 400 wartet.</p></div><div class=tab><b>Flüge</b><b>Neu</b><b>Rechte</b><b>Logbuch</b><b>Ich</b></div>'''
open('Startbahn/z2.html','w').write(page(S,z))
for a in('Ketoblick','Startbahn'): open(a+'/index.html','w').write('<!doctype html><meta charset=utf-8><style>body{margin:32px;background:#E4E6EA;display:flex;flex-wrap:wrap;gap:28px;align-items:flex-start}img{border-radius:18px}</style>'+''.join(f'<a href={z}.html><img src={z}.png width=420></a><a href={z}.html><img src={z}-se.png width=375></a>' for z in('z1','z2')))
