I=lambda d,s=22:f'<svg width={s} height={s} viewBox="0 0 24 24">{d}</svg>'
tel=I('<path d="M7 3H4.500C3.700 3 3 3.700 3 4.600 3.500 13.500 10.500 20.500 19.400 21c.9 0 1.600-.7 1.600-1.500V17l-5-2-2 2.300c-3-1.300-5.900-4.200-7.300-7.300L9 8z"/>')
warn=I('<path d="M12 3.500L2.500 20h19zM12 10v4.500M12 17.300v.1"/>',26)
cam=I('<path d="M3 8h4l2-3h6l2 3h4v12H3z"/><circle cx=12 cy=13.500 r=3.800 />')
house=I('<path d="M3 11l9-7 9 7M5.500 9.500V20h13V9.500"/>',16)
chev=I('<path d="M9 5l7 7-7 7"/>',16); down=I('<path d="M5 9l7 7 7-7"/>',14)
x=I('<path d="M5 5l14 14M19 5L5 19"/>',20)
help_='Im Zweifel sofort Hilfe holen, nicht auf Anzeichen warten.'
call='Verdacht auf Vergiftung? Hier anrufen'
def page(v,cap,mid,act,t): return f'''<!doctype html><html lang=de><meta charset=utf-8><title>{t}</title><link rel=stylesheet href=gemeinsam.css><body class={v}>
<picture><source media="(max-height:700px)" srcset=leiste-se.png><img class=bar src=leiste-air.png></picture>
<div class=ph><div class=x>{x}</div><div class=cap><div><span class=pill>Beispiel</span></div>{cap}</div></div>{mid}{act}<div class=home></div>'''
un=f'<div class=act><div class=btn>{cam}Blattunterseite fotografieren</div><div class=n>Zählt nicht als weitere Auswertung.</div><div class=ln><span>Ohne Foto sichern</span><span style="gap:6px">Pflege ansehen {down}</span></div></div>'
si=f'<div class=act><div class=btn>In meinen Garten</div><div class=ln><span>Nur ins Herbar</span><span style="gap:6px">Pflege ansehen {down}</span></div></div>'
row=f'<div class="row call">{tel}<span>{call}</span></div>'
P={
'a':page('a','<h1>Vielleicht<br>Fensterblatt</h1><div>Auch möglich: Baumfreund</div>',
 f'<div class=band><div class="row t">{warn}Wie giftig behandeln</div><p>Unbekannt für Katze in Ihrem Haushalt, auch für Hund und Kinder. {help_}</p><div class="row call"><span class=row>{tel}{call}</span></div></div>',un,'a: Vermutung groß im Foto, eine Warnung'),
'b':page('b','<div class=s style="font-size:22px;line-height:28px">Vielleicht Fensterblatt</div><div>Auch möglich: Baumfreund</div>',
 f'<div class=txt><h1>Von Katze, Hund und Kindern fernhalten</h1><p class=s style="margin-top:8px">Nicht sicher bestimmt: wie giftig behandeln.</p><p>Unbekannt für Katze in Ihrem Haushalt. {help_}</p>{row}</div>',un,'b: Schutz ist die Überschrift'),
'a-sicher':page('a','<h1>Fensterblatt</h1><div><i>Monstera deliciosa</i>, sehr wahrscheinlich</div>',
 f'<div class=cells><div><span class=row>Katze {house}</span><b>giftig</b></div><div>Hund<b>giftig</b></div><div>Kinder<b>leicht giftig</b></div></div><div class=txt><p>Saft reizt Mund und Rachen. {help_}</p>{row}</div>',si,'a, sicher bestimmt'),
'b-sicher':page('b','<div class=s style="font-size:22px;line-height:28px">Fensterblatt</div><div><i>Monstera deliciosa</i>, sehr wahrscheinlich</div>',
 f'<div class=txt><h1>Giftig für Katze und Hund</h1><p class=s style="margin-top:8px">Leicht giftig für Kinder.</p><p>Saft reizt Mund und Rachen. {help_}</p>{row}</div>',si,'b, sicher bestimmt')}
for k,h in P.items(): open(k+'.html','w').write(h)
