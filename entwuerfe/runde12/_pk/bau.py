import os
Z='/tmp/ez/entwuerfe12/'
def ic(p,s=20,w=2):return f'<svg width={s} height={s} viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width={w} stroke-linecap=round stroke-linejoin=round style="flex:none">{p}</svg>'
X=ic('<path d="M5 5l14 14M19 5L5 19"/>');PEN=ic('<path d="M4 20l1-4L16.500 4.500a2 2 0 0 1 3 3L8 19z"/>');CH=ic('<path d="M9 5l7 7-7 7"/>',15,2.6);UP=ic('<path d="M6 18L18 6M9 6h9v9"/>',16,2.6);BACK=ic('<path d="M15 5l-7 7 7 7"/>')
TEL='<svg width=20 height=20 viewBox="0 0 24 24" fill=currentColor style="flex:none;margin-top:1px"><path d="M6.600 2.800 9.400 3.400c.6.1 1 .6 1.100 1.200l.5 3.300c.1.5-.1 1-.5 1.300L8.500 10.700a13 13 0 0 0 4.800 4.800l1.500-2c.3-.4.8-.6 1.300-.5l3.300.5c.6.1 1.100.5 1.200 1.100l.6 2.800c.2.900-.4 1.700-1.300 1.800C11 20.300 3.700 13 4.800 4.100c.1-.9.9-1.500 1.800-1.300z"/></svg>'
GEAR=ic('<circle cx=12 cy=12 r=3.200 /><path d="M12 3v2.500M12 18.500V21M3 12h2.500M18.500 12H21M5.600 5.600l1.800 1.800M16.600 16.600l1.800 1.800M18.400 5.600l-1.800 1.800M7.400 16.600l-1.800 1.800"/><circle cx=12 cy=12 r=6.500 />',22,1.8)
BASE='''html{font-synthesis:none}*{box-sizing:border-box;margin:0;padding:0}html,body{width:100vw;height:100vh;overflow:hidden}
body{font:400 17px/22px Inter,sans-serif;-webkit-font-smoothing:antialiased;color:var(--ink);background:var(--bg);letter-spacing:-.012em;display:flex;flex-direction:column}
b,h1,h2{font-weight:600}.m{color:var(--mu)}.s{font-size:15px;line-height:20px}.g{padding:0 20px}.row{display:flex;align-items:center}.gr{flex:1}.big{font-family:"Inter Display",Inter;font-weight:300}
.btn{height:56px;border-radius:28px;display:flex;align-items:center;justify-content:center;font-weight:600}.lnk{height:44px;display:flex;align-items:center;justify-content:center;gap:5px;font-weight:600;font-size:15px}
.st{height:54px;flex:none;position:relative;font-weight:600}.se .st{height:20px;font-size:12px;line-height:20px;text-align:center}.st span{position:absolute;left:44px;top:19px}.se .st span{position:static}.st svg{position:absolute;right:30px;top:23px}.home{height:34px;flex:none;position:relative}.home:after{content:"";position:absolute;bottom:8px;left:50%;width:140px;height:5px;margin-left:-70px;border-radius:3px;background:var(--ink)}.se .home{height:0;overflow:hidden}
.rb{width:44px;height:44px;border-radius:22px;display:flex;align-items:center;justify-content:center;flex:none}'''
BAT='<svg width=66 height=14 viewBox="0 0 66 14" fill="var(--ink)"><rect y=8 width=3 height=5 rx=1 /><rect x=5 y=5.500 width=3 height=7.500 rx=1 /><rect x=10 y=3 width=3 height=10 rx=1 /><rect x=15 width=3 height=13 rx=1 /><path d="M31 13l-2.400-2.700a3.600 3.600 0 0 1 4.800 0zM26.400 7.900l1.300 1.400a5 5 0 0 1 6.600 0l1.300-1.400a7 7 0 0 0-9.200 0zM23.800 5l1.400 1.500a8.800 8.800 0 0 1 11.600 0L38.200 5a10.800 10.800 0 0 0-14.400 0z"/><rect x=42.500 y=.5 width=20 height=12 rx=3.500 fill=none stroke="var(--ink)" opacity=.4 /><rect x=44 y=2 width=17 height=9 rx=2 /></svg>'
def seite(app,name,css,body,se,uhr='9:41'):
    st=f'<div class=st><span>{uhr}</span>{"" if se else BAT}</div>'
    n=name+('-se' if se else '')
    open(f'{Z}_pk/{app}-{n}.html','w').write(f'<!doctype html><html lang=de><meta charset=utf-8><style>{BASE}{css}</style><body class="{"se" if se else "xl"}">{st}{body}<div class=home></div></body></html>')

# ---------- TensiNote
P=''':root{--ink:#111827;--mu:#5B6472;--bg:#F6F7F9;--act:#4A2FD0;--ov:#C2255C;--zone:#DCE5F0;--goal:#7E8898;--dusk:#7489A8;--line:#E3E6EB}
.tab{height:58px;flex:none;border-top:1px solid var(--line);background:#fff;display:flex;font-size:12px;line-height:14px;color:var(--mu)}.tab div{flex:1;display:flex;flex-direction:column;align-items:center;gap:5px;padding-top:9px}.tab .on{color:var(--ink);font-weight:600}.home{background:var(--hb,transparent)}
.rb{background:#fff}.pri{background:var(--act);color:#fff}.sec{background:#fff}
.n{width:22px;font-size:20px;font-weight:600;flex:none}.step{display:flex;gap:12px;align-items:baseline;padding:11px 0;border-top:1px solid var(--line)}.step:first-child{border-top:0}'''
TAB='<div class=tab><div class=on><svg width=22 height=22><rect x=8.500 y=1 width=5 height=20 rx=2.500 fill="currentColor"/></svg>Heute</div><div><svg width=22 height=22 fill=currentColor><rect y=5 width=4 height=14 rx=2 /><rect x=6 y=1 width=4 height=14 rx=2 /><rect x=12 y=4 width=4 height=14 rx=2 /><rect x=18 y=7 width=4 height=14 rx=2 /></svg>Verlauf</div><div><svg width=22 height=22 fill=none stroke=currentColor stroke-width=2><rect x=2 y=1 width=18 height=20 rx=4 /><path d="M8 7v9M14 10v6"/></svg>Bericht</div></div>'
def puls1(se):
    w=335 if se else 380
    x1=w-7
    zeit=f'''<svg width={w} height=50 style="display:block;margin-top:{4 if se else 10}px"><rect y=6 width={w} height=14 rx=7 fill="#DCE1E9"/><rect y=6 width=26 height=14 rx=7 fill="#C2255C"/><rect x={w-14} y=1 width=14 height=24 rx=7 fill="#111827"/>
    <text y=44 font-size=15 font-family=Inter fill="#111827"><tspan font-weight=600>9:40</tspan> gemessen</text><text x={w} y=44 font-size=15 text-anchor=end font-family=Inter fill="#111827"><tspan font-weight=600>ab etwa 10:10</tspan></text></svg>'''
    css=P+':root{--hb:#fff}.not{background:var(--ink);color:#fff;border-radius:20px;padding:14px 16px;display:flex;gap:10px}.se .not{padding:10px 14px;font-size:16px;line-height:20px;border-radius:18px}.se .step{padding:7px 0;font-size:16px;line-height:20px}h1{font-size:28px;line-height:34px;letter-spacing:-.03em}.se h1{font-size:22px;line-height:26px}'
    zahl=f'<div class=row style="align-items:baseline;gap:12px;margin-top:{0 if se else 8}px"><span class=big style="font-size:{46 if se else 82}px;line-height:{48 if se else 84}px;color:var(--ov);letter-spacing:-.045em">184/100</span>'+('<span class="m s">mmHg, Puls 88<br>heute 9:40</span>' if not se else '<span class="m s" style="align-self:center;line-height:18px">mmHg, Puls 88<br>heute 9:40</span>')+'</div>'
    kopf='' if se else f'<div class="row g" style="height:56px;flex:none"><h1 class=gr style="font-size:32px">Heute</h1><div class=rb>{GEAR}</div></div>'
    body=f'''{kopf}<div class="g gr" style="display:flex;flex-direction:column;min-height:0;padding-top:{6 if se else 10}px">
    <div class=row><h1 class=gr>Sehr hoher Wert</h1>{f'<div class=rb style="margin:-4px 0">{GEAR}</div>' if se else ''}</div>{zahl}
    <div class=not style="margin-top:{6 if se else 14}px">{TEL}<div><b>Sofort Notruf 112 bei Atemnot, starker Brustenge, Verwirrtheit, Lähmung, Seh- oder Sprechstörung.</b><div class=s style="margin-top:{3 if se else 6}px;{'font-size:14px;line-height:18px' if se else ''}">Notruf Deutschland: 112. Im Ausland: örtlicher Notruf.</div></div></div>
    <div style="margin-top:{9 if se else 16}px;{'font-size:16px;line-height:20px' if se else ''}"><b>In der Schwangerschaft gleich ärztliche&nbsp;Hilfe&nbsp;holen.</b></div>
    <div style="margin-top:{4 if se else 10}px"><div class=step><span class=n>1</span><span>Bleiben Sie ruhig sitzen.</span></div>
    <div class=step style="display:block"><div style="display:flex;gap:12px;align-items:baseline"><span class=n>2</span><span>{'Nach etwa 30 Minuten noch einmal messen.' if se else 'Messen Sie nach etwa 30&nbsp;Minuten noch&nbsp;einmal.'}</span></div>{zeit}</div>
    <div class=step><span class=n>3</span><span>Nicht besser? Rufen Sie Ihre&nbsp;Arztpraxis&nbsp;an.</span></div></div></div>
    <div class=g style="flex:none;padding-top:6px"><div class="btn sec"{' style="height:50px"' if se else ''}>{'Wert eintragen'}</div><div class=lnk style="font-size:{15 if se else 17}px;height:{44 if se else 48}px">Gelesen, Hinweis schließen</div></div>{TAB}'''
    seite('Pulsbuch','z1',css,body,se)
def puls2(se):
    W=335 if se else 380; h=84 if se else 106; d=20 if se else 26; m=W/2
    def stufe(name,a,b,y):
        z=(62 if se else 76)
        return f'''<defs><linearGradient id="v{a}" x1=0 y1=0 x2=0 y2=1><stop stop-color="#DCE5F0"/><stop offset=1 stop-color="#DCE5F0" stop-opacity=0 /></linearGradient></defs>
        <path d="M0 {y}H{m}V{y+z}H0z" fill="url(#v{a})"/><path d="M0 {y}H{m}V{y+d}H{W}" fill=none stroke="#111827" stroke-width=2 stroke-linejoin=round />
        <text x=12 y={y+(42 if se else 50)} font-size={34 if se else 44} font-weight=300 font-family="Inter Display" letter-spacing=-1.200 fill="#111827">{a}</text><text x={m+12} y={y+d+(42 if se else 50)} font-size={34 if se else 44} font-weight=300 font-family="Inter Display" letter-spacing=-1.200 fill="#111827">{b}</text>
        <text x={m-10} y={y+(42 if se else 50)} text-anchor=end font-size=15 font-family=Inter fill="#5B6472">{name}</text>'''
    H=2*h+(28 if se else 44)
    bild=f'<svg width={W} height={H} style="display:block"><text y=14 x=0 font-size={15 if se else 17} font-weight=600 font-family=Inter fill="#111827">Ihr Ziel, Praxis</text><text y=14 x={m+12} font-size={15 if se else 17} font-weight=600 font-family=Inter fill="#111827">Zu Hause erhöht ab</text>{stufe("Oben",140,135,28)}{stufe("Unten",90,85,28+h+(0 if se else 8))}</svg>'
    css=P+'h1{font-size:28px;line-height:34px;letter-spacing:-.025em}.se h1{font-size:23px;line-height:28px}.se .step{padding:7px 0;font-size:16px;line-height:20px}.seg i{flex:1;height:5px;border-radius:3px;background:var(--ink)}'
    body=f'''<div class="row g" style="height:{50 if se else 56}px;gap:14px;flex:none"><div class=rb>{BACK}</div><div class="row gr seg" style="gap:5px"><i></i><i></i><i></i></div></div>
    <div class="g gr" style="padding-top:{2 if se else 12}px;min-height:0"><h1>140/90 ist meist für die Praxis gedacht</h1>
    <div style="margin-top:{4 if se else 10}px;{'font-size:16px;line-height:20px' if se else ''}">Zu Hause gilt ein Mittel schon ab 135/85 als erhöht.</div>
    <div style="margin-top:{12 if se else 26}px">{bild}</div>
    <div style="margin-top:{0 if se else 14}px"><div class=step><span class=n>1</span><span>TensiNote speichert 140/90 unverändert.</span></div><div class=step><span class=n>2</span><span>{'Verglichen wird damit nicht, nur mit Zielen bis 145/85.' if se else 'Verglichen wird damit nicht. Das geht nur mit Zielen bis höchstens 145/85.'}</span></div><div class=step><span class=n>3</span><span><b>Fragen Sie in Ihrer Arztpraxis nach dem Ziel für zu Hause.</b>{'' if se else ''}</span></div></div></div>
    <div class=g style="flex:none;padding:6px 20px {4 if se else 0}px"><div class="btn pri" style="{'height:52px' if se else ''}">Ohne Vergleich weiter</div><div class=lnk style="font-size:17px;height:{44 if se else 50}px">Anderes Ziel wählen</div></div>'''
    seite('Pulsbuch','z2',css,body,se)

# ---------- Valtago
K=''':root{--ink:#111317;--mu:#5F6673;--bg:#fff;--soft:#F5F6F9;--line:#E9EAEE;--ac:#4F5BFF}.rb{background:var(--soft)}.pri{background:var(--ink);color:#fff}.pill{height:44px;border-radius:22px;background:var(--soft);display:inline-flex;align-items:center;gap:5px;padding:0 18px;font-weight:600;font-size:15px}
.n{width:26px;font-size:22px;line-height:26px;font-weight:300;color:var(--mu);flex:none}.hl{height:1px;background:var(--line)}h1{font-family:"Inter Display",Inter;font-size:30px;line-height:36px;letter-spacing:-.02em}.se h1{font-size:25px;line-height:30px}'''
def kw1(se):
    cw=138 if se else 194
    karte=f'<img src="sample-1.jpg" style="width:{cw}px;height:{round(cw*1.397)}px;border-radius:{cw*.045}px;display:block;box-shadow:0 {cw*.05}px {cw*.16}px rgba(17,19,40,.2)">'
    feld=f'''<div style="display:flex;align-items:flex-end;gap:12px;margin-top:{6 if se else 10}px"><div class="big" style="font-size:{54 if se else 76}px;line-height:{58 if se else 80}px;letter-spacing:-.04em;flex:1;border-bottom:2px solid var(--ink);display:flex;align-items:center"><span style="color:#9AA1AF">–</span><span style="margin-left:18px">€</span><span class=m style="margin-left:auto">{PEN}</span></div></div>'''
    s=f'''<div style="display:flex;gap:4px"><span class=n>1</span><div class=gr><div><b>Sieh nach, was andere bezahlt haben</b></div><div class=pill style="margin-top:{7 if se else 9}px">Verkaufte Karten ansehen {UP}</div></div></div>
    <div class=hl style="margin:{10 if se else 16}px 0"></div>
    <div style="display:flex;gap:4px"><span class=n>2</span><div class=gr><div><b>Trag deinen Preis je Karte ein</b></div>{feld}</div></div>'''
    if se:
        kopf=f'<div class="row g" style="height:50px;flex:none"><div class=rb>{X}</div><div class=gr></div><div class=rb>{PEN}</div></div><div class="g row" style="gap:16px;margin-top:4px">{karte}<div><b style="font-size:20px;line-height:26px">Milo Tarven</b><div class="m s">Liga 96/97, 45</div><div class=s style="margin-top:12px"><b>Zustand: sehr gut</b></div><div class="m s">Vom Foto geschätzt {CH}</div></div></div>'
    else:
        kopf=f'<div class="g" style="position:relative;height:{round(cw*1.397)+8}px;flex:none"><div class=rb style="position:absolute;left:20px;top:2px">{X}</div><div class=rb style="position:absolute;right:20px;top:2px">{PEN}</div><div style="position:absolute;left:50%;margin-left:-{cw/2}px;top:6px">{karte}</div></div>'
    name='' if se else '<div style="margin-top:20px"><b style="font-size:20px">Milo Tarven</b> <span class="m s">Liga 96/97, 45</span></div>'
    zust='' if se else f'<div class=hl style="margin:20px 0 10px"></div><div class=row><div class=gr><b>Zustand: sehr gut</b><div class="m s row">Vom Foto geschätzt&nbsp;{CH}</div></div><div class=pill>Ändern</div></div>'
    body=f'''{kopf}<div class="g gr" style="min-height:0">{name}<h1 style="margin-top:{14 if se else 8}px">Preis unbekannt</h1><div class="m s" style="margin:{3 if se else 5}px 0 {12 if se else 20}px">Für diese Karte gibt es keine freie Preis-Datenbank.</div>{s}{zust}</div>
    <div class=g style="flex:none;padding-bottom:{10 if se else 4}px"><div class="btn pri">In die Sammlung</div><div class="m s" style="text-align:center;margin-top:7px">Geht auch ohne Preis.</div></div>'''
    seite('Kartenwert','z1',K+'.row>svg,.s svg{vertical-align:-2px}',body,se)
def kw2(se):
    W=335 if se else 380; h=92 if se else 134
    # unterer Rand von sample-7: Nummer bei x .74-.915, y .90-.945
    sc=W*(1.75)/945; iw=945*sc; ih=1320*sc
    nx,ny=.832*iw,.922*ih
    ox=W-iw+ (0); oy=h/2-ny+ (6 if se else 8); oy=max(oy,h-ih)
    rx,ry=nx+ox,ny+oy
    bild=f'''<div style="position:relative;width:{W}px;height:{h}px;border-radius:20px;overflow:hidden;background:url(sample-7.jpg) {ox}px {oy}px/{iw}px {ih}px"><div style="position:absolute;left:{rx-72}px;top:{ry-24}px;width:144px;height:48px;border-radius:12px;border:3px solid var(--ac);box-shadow:0 0 0 2px #fff"></div></div>'''
    z=lambda n,v,l=False:f'<div class=row style="min-height:{44 if se else 50}px;{"" if l else "border-bottom:1px solid var(--line)"}"><span class=m style="width:118px">{n}</span><span class=gr style="font-weight:500">{v}</span></div>'
    body=f'''<div class="row g" style="height:{52 if se else 60}px;flex:none"><div class=rb>{X}</div><b class=gr style="text-align:center;margin-right:44px">Marktpreis nachsehen</b></div>
    <div class="g gr" style="min-height:0;padding-top:{2 if se else 10}px"><h1>Stimmt die Nummer?</h1><div style="margin-top:{4 if se else 8}px;{'font-size:16px;line-height:21px' if se else ''}">Zu diesen Angaben gibt es keinen eindeutigen Preis. Vergleiche die Nummer unten auf deiner Karte.</div>
    <div style="margin-top:{10 if se else 20}px">{bild}</div><div class="m" style="font-size:13px;line-height:18px;margin-top:6px">Beispiel mit erfundener Karte</div>
    <div style="margin-top:{8 if se else 20}px"><div class="m s">Nummer wie gedruckt</div><div class="big row" style="font-size:{40 if se else 56}px;line-height:{46 if se else 66}px;letter-spacing:-.03em;border-bottom:2px solid var(--ink)">114/108<span class=m style="margin-left:auto">{PEN}</span></div></div>
    {z('Name','Lepus Magus')}{z('Spiel','Pokémon')}{z('Ausgabe','Deutsch, ohne Glanz' if se else 'Deutsche Karte, ohne Glanz')}
    {'' if se else '<div class="m s" style="margin-top:12px">Gibt es mehrere Ausgaben, zeigen wir lieber keinen Preis als einen falschen.</div>'}</div>
    <div class=g style="flex:none"><div class="btn pri">Nochmal nachsehen</div><div class=lnk style="height:{46 if se else 50}px">Verkaufte Karten ansehen {UP}</div></div>'''
    seite('Kartenwert','z2',K,body,se)
for se in(0,1):puls1(se);puls2(se);kw1(se);kw2(se)
for a,n1,n2 in(('Pulsbuch','Sehr hoher Wert','Ziel aus der Praxis'),('Kartenwert','Preis unbekannt','Kein eindeutiger Preis')):
    open(f'{Z}{a}/index.html','w').write(f'<!doctype html><html lang=de><meta charset=utf-8><title>{a}</title><style>body{{font:17px Inter,system-ui;background:#eceef2;margin:32px}}div{{display:flex;gap:28px;align-items:flex-start;flex-wrap:wrap}}img{{border-radius:28px;box-shadow:0 6px 24px #0002}}</style>'+''.join(f'<h2>{n}</h2><div><img src="{z}.png" width=420><img src="{z}-se.png" width=375></div>' for z,n in(('z1',n1),('z2',n2)))+'</html>')
