import os
D='/tmp/ez/entwuerfe15'
css='''@font-face{font-family:I;src:url(a/Inter-Variable.ttf);font-weight:100 900}*{box-sizing:border-box;margin:0}body{font:17px/22px I;letter-spacing:-.3px;color:var(--i);background:#fff}
section{display:none;position:relative;height:100vh;overflow:hidden}section:target{display:block}.st{height:54px;padding:18px 34px 0;font-weight:600;display:flex;justify-content:space-between}
h1{font-size:28px;line-height:34px;font-weight:600;letter-spacing:-.8px}.b{font-weight:600}.m{color:var(--m)}.s{font-size:15px;line-height:20px}
.k{height:54px;border-radius:32px;display:flex;align-items:center;justify-content:center;gap:9px;font-weight:600}.x{width:44px;height:44px;border-radius:22px;background:var(--c);display:flex;align-items:center;justify-content:center;font-weight:600}
.bar{position:absolute;bottom:0;left:0;right:0;background:#fff;padding:12px var(--p) 34px}.n{display:flex;gap:12px}.n i{font-style:normal;font-weight:600;width:24px;height:24px;border-radius:12px;background:var(--c);font-size:14px;line-height:24px;text-align:center;flex:none}.v{display:flex;flex-direction:column}
@media(max-height:700px){.st{height:22px;padding:0 8px;font-size:12px}.bar{padding-bottom:10px}}'''
st='<div class=st><span>9:41</span><span>●●●</span></div>'
def page(app,v,z1,z2,x=''): open(f'{D}/{app}/index.html','w').write(f'<!doctype html><meta charset=utf-8><style>:root{{{v}}}{css}{x}</style><section id=z1>{z1}</section><section id=z2>{z2}</section>')
cam='<svg width=22 height=20 viewBox="0 0 24 22" fill=none stroke=currentColor stroke-width=2><path d="M2 6h5l2-3h6l2 3h5v14H2z"/><circle cx=12 cy=12.500 r=4 /></svg>'
def steps(l): return '<div class=v style="gap:9px">'+''.join(f'<div class=n><i>{k+1}</i><span>{t}</span></div>' for k,t in enumerate(l))+'</div>'
em='<div class=v style="gap:10px"><div class=k style="height:64px;background:#CC2B2B;color:#fff;font-size:20px">Tierarztpraxis am Park anrufen</div><div class=k style="background:var(--c)">Notdienst in der Nähe finden</div></div>'
z1=f'''{st}<div class=ph><div class=ci></div></div><div class=x style="position:absolute;left:24px;top:var(--xt)">✕</div>
<div class=v style="padding:14px 24px;gap:14px"><div class=v style="gap:6px"><h1>Kein Tier erkannt</h1><div>Nimm ein Foto, auf dem dein Tier und die Stelle gut zu sehen sind. Dieser Versuch zählt nicht.</div></div>
{steps(['Pfote anheben, Ballen und Krallen zeigen','Helles Tageslicht, kein Blitz','In Ruhe, nie gegen Widerstand'])}
<div class=b>Geht es deinem Tier schlecht oder hat es etwas Giftiges gefressen, warte nicht auf ein besseres Foto.</div>{em}</div>
<div class=bar><div class=k style="background:#1467C8;color:#fff">Neues Foto machen</div></div>'''
z2=f'''{st}<div style="padding:8px 24px;display:flex;justify-content:space-between;align-items:center"><div class=x>✕</div><span class=b style="color:#1467C8">Angaben ändern</span></div>
<div class=v style="padding:4px 24px;gap:16px"><div style="display:flex;gap:14px;align-items:center"><div class=face></div><div><div style="font-size:20px;line-height:26px" class=b>Maiswaffeln</div><div class="s m">Hat schon davon gefressen</div><div class="s b">Nicht sicher zu sagen</div></div></div>
<div class=v style="gap:6px"><h1>Im Zweifel sofort anrufen</h1><div>Das steht nicht auf unserer Gift-Liste. Das heißt nicht, dass es ungiftig ist. Bei Medikament, Köder oder Pflanze ruf auf jeden Fall jetzt an.</div></div>{em}
<div class=v style="gap:9px"><div class=b>Sag am Telefon</div>{steps(['Was es war: Maiswaffeln','Wie viel und wann ungefähr','Wer: Bello, Hund, erwachsen, 24 kg'])}</div>
<div>Halte die Verpackung bereit. Löse kein Erbrechen aus, außer die Praxis sagt es dir.</div>
<div class=k style="color:#1467C8;height:44px">{cam} Etikett fotografieren</div></div>'''
page('Pfotencheck','--i:#10233A;--m:#56677C;--c:#F1F5F9;--p:24px',z1,z2,''':root{--h:310px;--xt:62px}@media(max-height:700px){:root{--h:104px;--xt:30px}}.ph{height:var(--h);overflow:hidden;position:relative}
.ci{position:absolute;width:560px;height:560px;left:50%;margin-left:-280px;bottom:3px;border-radius:50%;border:7px solid #8796A8;overflow:hidden}.ci:before{content:"";position:absolute;inset:-20px;background:url(a/demo-sofa.jpg) center 85%/760px;filter:blur(17px)}
.face{width:76px;height:76px;border-radius:50%;border:4px solid #E39A00;background:url(a/demo-sofa.jpg) 50% 20%/150px;flex:none}''')
z1=f'''{st}<div class=q><div class=x>✕</div></div><div class=v style="padding:6px 20px;gap:16px"><div class=v style="gap:8px"><h1 style="font-size:34px;line-height:40px">Keine Zutatenliste erkannt</h1></div>
<div style="display:flex;gap:14px;align-items:center"><div class=own></div><div style="flex:1"><div class=b>Dein Foto</div><div>Darauf ist keine Zutatenliste zu lesen.</div></div></div>
<div><div class="s m" style="margin-bottom:8px">So sieht sie aus (Beispiel)</div><div class=lab></div></div>
{steps(['Dreh die Packung um. Die Liste steht meist hinten oder an der Seite.','Die ganze Liste ins Bild, von „Zutaten“ bis zum letzten Wort.','Gerade halten, ohne Spiegelung. Gewölbte Packungen glatt ziehen.'])}</div>
<div class=bar><div class=s style="text-align:center;margin-bottom:10px">Dieses Foto zählt nicht als Prüfung.</div><div class=k style="background:#F2610D;height:56px">{cam} Neu fotografieren</div></div>'''
z2=f'''{st}<div class=v style="padding:8px 20px;gap:14px"><h1 style="font-size:34px;line-height:42px">Lexikon</h1><div style="background:var(--c);border-radius:23px;height:46px;line-height:46px;padding:0 16px">⌕&nbsp; Baobabpulver</div>
<div style="display:flex;gap:20px;color:var(--m)"><span>Alle</span><span class=b style="color:var(--i);border-bottom:2.5px solid">Für mich</span><span>E-Nummern</span><span>Zutaten</span></div>
<div style="margin:6px 0 0 -20px"><div class=mk>Baobabpulver</div><br><div class=mk style="margin-top:4px;padding-left:12px"><span style="background:#fff;border-radius:9px;padding:2px 9px">nicht im Lexikon</span></div></div>
<div class=b style="font-size:20px;line-height:26px">Das heißt nicht, dass es unbedenklich ist.</div>
{steps(['Prüfe die Schreibweise oder such nach der E-Nummer.','Fotografiere die Zutatenliste. Was nicht im Lexikon steht, schätzt die KI ein. Es gilt dann als fraglich.','Für jede fragliche Zutat gibt es eine fertige Frage an den Hersteller.'])}
<div class=k style="background:#F2610D;height:56px;margin-top:4px">{cam} Zutatenliste fotografieren</div>
<div class="s m">Stand 2026-12, 221 Einträge. Namen und Nummern nach der EU-Zusatzstoffliste.</div></div><div class="bar tab"><span>Start</span><span>Verlauf</span><b style="color:var(--i)">Lexikon</b><span>Profil</span></div>'''
page('Zutatenklar','--i:#111318;--m:#5B6472;--c:#F3F4F7;--p:20px',z1,z2,'''.q{padding:4px 20px}.own{width:72px;height:72px;border-radius:12px;border:1px solid #E9EBEF;background:url(a/pack-muesli.png) center/cover}.lab{height:201px;border-radius:20px;background:url(a/etikett-de.jpg) 50% 12%/cover}
.mk{display:inline-block;background:#FFD05A;padding:3px 14px 3px 20px;font-size:38px;line-height:46px;font-weight:600;letter-spacing:-1.4px;clip-path:polygon(0 0,100% 2%,calc(100% - 7px) 100%,0 98%)}.tab{display:flex;justify-content:space-around;font-size:12px;color:var(--m);border-top:1px solid #E9EBEF}
@media(max-height:700px){.lab{height:84px}.mk{font-size:32px;line-height:38px}}''')
