#!/usr/bin/env python3
"""Erzeugt index.html (Kilovia v2, 7 Bildschirme, 3 umschaltbare Grundstile). Aufruf: python3 bauen.py && node render.js"""
from pathlib import Path

CSS = r"""
/* ===== Grundstile: alle Werte als Variablen, umschaltbar über body[data-stil] ===== */
:root, body[data-stil="kobalt"]{
  --bg:#FFFFFF; --surf:#F6F7F9; --surfline:transparent; --line:#ECEDF0; --shadow:none;
  --fg:#0E1116; --mute:#6B7280; --faint:#A3A9B3;
  --ac:#1F4FD8; --tint:#EAF0FD; --ac2:#8FA7EC;
  --frist:#FFC72C; --fristtint:#FFF6DA; --fristink:#5E4500;
  --btn:#0E1116; --onbtn:#FFFFFF; --link:#1F4FD8;
  --plus:#0E1116; --onplus:#FFFFFF; --navact:#0E1116;
  --r:20px; --rs:14px; --numw:400; --numls:-.035em; --titlew:600;
  --chain:#1F4FD8; --chainw:1.5px; --chainstyle:solid; --knot:#1F4FD8;
  --pv:#D3D7DE; --digit:#F6F7F9; --digitline:transparent; --digitlast:#1F4FD8;
  --start:#0E1116; --onstart:#FFFFFF; --odo:#F1F2F5; --odolast:#EAF0FD; --odolastink:#1F4FD8;
}
body[data-stil="mittelstreifen"]{
  --bg:#F6F7F9; --surf:#FFFFFF; --surfline:transparent; --line:#ECEDF0; --shadow:0 4px 16px rgba(17,24,39,.05);
  --fg:#0B0C0F; --mute:#6B7280; --faint:#A0A6B0;
  --ac:#1F4FD8; --tint:#EAF0FD; --ac2:#8FA7EC;
  --frist:#FFC72C; --fristtint:#FFF3CC; --fristink:#5E4500;
  --btn:#1F4FD8; --onbtn:#FFFFFF; --link:#1F4FD8;
  --plus:#1F4FD8; --onplus:#FFFFFF; --navact:#1F4FD8;
  --r:24px; --rs:16px; --numw:500; --numls:-.045em; --titlew:700;
  --chain:#1F4FD8; --chainw:2px; --chainstyle:dashed; --knot:#1F4FD8;
  --pv:#CDD1D8; --digit:#FFFFFF; --digitline:transparent; --digitlast:#1F4FD8;
  --start:#1F4FD8; --onstart:#FFFFFF; --odo:#E9EBEF; --odolast:#1F4FD8; --odolastink:#FFFFFF;
}
body[data-stil="kappe"]{
  --bg:#FFFFFF; --surf:#FFFFFF; --surfline:#E6E8EC; --line:#ECEDF0; --shadow:none;
  --fg:#111318; --mute:#6B7280; --faint:#A3A9B3;
  --ac:#1F4FD8; --tint:#EEF2FD; --ac2:#8FA7EC;
  --frist:#FFC72C; --fristtint:#FFF6DA; --fristink:#5E4500;
  --btn:#FFC72C; --onbtn:#111318; --link:#111318;
  --plus:#FFC72C; --onplus:#111318; --navact:#111318;
  --r:16px; --rs:12px; --numw:200; --numls:-.03em; --titlew:600;
  --chain:#111318; --chainw:1px; --chainstyle:solid; --knot:#111318;
  --pv:#D3D7DE; --digit:#FFFFFF; --digitline:#DADDE3; --digitlast:#111318;
  --start:#FFC72C; --onstart:#111318; --odo:#F4F5F7; --odolast:#FFC72C; --odolastink:#111318;
}

*{box-sizing:border-box;margin:0;padding:0}
body{background:#E7E9ED;font-family:-apple-system,"SF Pro Text","SF Pro",Inter,system-ui,sans-serif;color:#0E1116;-webkit-font-smoothing:antialiased}
.seite{padding:28px 24px 48px}
.kopf h1{font-size:26px;font-weight:600;letter-spacing:-.02em}
.kopf p{color:#5B6270;font-size:14px;margin-top:6px;max-width:920px;line-height:1.45}
.umschalter{display:flex;gap:8px;margin:18px 0 8px;flex-wrap:wrap}
.umschalter button{font:500 14px Inter,system-ui,sans-serif;border:1px solid #D9DCE2;background:#fff;border-radius:999px;padding:9px 16px;cursor:pointer;color:#0E1116}
.umschalter button.an{background:#0E1116;color:#fff;border-color:#0E1116}
.stilinfo{font-size:13px;color:#5B6270;max-width:920px;line-height:1.5;margin-bottom:22px}
.reihe{display:flex;gap:28px;overflow-x:auto;padding-bottom:16px}
figure{flex:none}
figcaption{font-size:13px;color:#5B6270;margin-top:10px;width:390px}
figcaption b{color:#0E1116;font-weight:600}

.phone{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);
  font-family:-apple-system,"SF Pro Text","SF Pro",Inter,system-ui,sans-serif;font-size:16px;line-height:1.35;
  font-feature-settings:"tnum" 1,"cv11" 1,"ss01" 0}
.sb{display:flex;justify-content:space-between;align-items:center;height:50px;padding:16px 30px 0 36px;font-weight:600;font-size:16px}
.sb i{display:inline-flex;gap:6px;align-items:center;font-style:normal}
.in{padding:4px 24px 0}
.titel{font-size:34px;font-weight:var(--titlew);letter-spacing:-.03em;line-height:1.08}
.mute{color:var(--mute)} .k{font-size:14px} .kk{font-size:13px}
.z{display:flex;align-items:center;justify-content:space-between;gap:12px}
.num{font-family:"SF Pro Display","Inter Display",Inter,-apple-system,sans-serif;font-weight:var(--numw);letter-spacing:var(--numls);line-height:1}
.km{font-size:14px;color:var(--mute);font-weight:400;letter-spacing:0;margin-left:3px}
.fl{width:8px;height:8px;border-radius:50%;background:var(--frist);display:inline-block;flex:none}
.zd{width:7px;height:7px;border-radius:50%;background:var(--ac);display:inline-block;flex:none}
.za{width:7px;height:7px;border-radius:50%;box-shadow:inset 0 0 0 1.6px var(--ac);display:inline-block;flex:none}
.zp{width:7px;height:7px;border-radius:50%;box-shadow:inset 0 0 0 1.6px var(--faint);display:inline-block;flex:none}
.zw{display:inline-flex;align-items:center;gap:6px}
.surf{background:var(--surf);border-radius:var(--r);border:1px solid var(--surfline);box-shadow:var(--shadow)}
.pille{display:flex;align-items:center;justify-content:center;gap:8px;height:56px;border-radius:999px;background:var(--btn);color:var(--onbtn);font-weight:600;font-size:17px;letter-spacing:-.01em}
.tlink{color:var(--link);font-weight:600;font-size:16px}
.rows .r{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:15px 0;border-bottom:1px solid var(--line)}
.rows .r:last-child{border-bottom:0}
.surf.rows{padding:0 18px}
.lbl{font-size:13px;color:var(--mute);font-weight:500;margin:26px 2px 6px}
svg.ic{width:22px;height:22px;fill:none;stroke:currentColor;stroke-width:1.6;stroke-linecap:round;stroke-linejoin:round;flex:none}
.rund{width:34px;height:34px;border-radius:50%;background:var(--surf);border:1px solid var(--surfline);display:flex;align-items:center;justify-content:center}
body[data-stil="kobalt"] .rund{background:#F1F2F5}

/* schwebende Menüleiste */
.nav{position:absolute;left:16px;bottom:30px;width:282px;height:62px;border-radius:31px;background:rgba(255,255,255,.96);
  box-shadow:0 8px 28px rgba(17,24,39,.10),0 0 0 1px rgba(17,24,39,.05);display:flex;justify-content:space-around;align-items:center;padding:0 6px}
.nav div{display:flex;flex-direction:column;align-items:center;gap:2px;font-size:10.5px;font-weight:500;color:var(--faint);width:62px;position:relative}
.nav div.an{color:var(--navact)}
.nav .b{position:absolute;top:-2px;left:37px;width:8px;height:8px;border-radius:50%;background:var(--frist);box-shadow:0 0 0 2px #fff}
.plus{position:absolute;right:16px;bottom:30px;width:62px;height:62px;border-radius:50%;background:var(--plus);color:var(--onplus);display:flex;align-items:center;justify-content:center;box-shadow:0 8px 24px rgba(17,24,39,.16)}

/* Tacho-Ziffern */
.digits{display:flex;gap:6px;align-items:flex-end}
.digits span{width:46px;height:62px;border-radius:12px;background:var(--digit);border:1px solid var(--digitline);display:flex;align-items:center;justify-content:center;
  font-family:"SF Pro Display","Inter Display",Inter,sans-serif;font-size:36px;font-weight:var(--numw);letter-spacing:-.02em}
body[data-stil="mittelstreifen"] .digits span{box-shadow:0 2px 8px rgba(17,24,39,.05)}
.digits span.l{color:var(--digitlast)}
body[data-stil="kappe"] .digits span.l{background:var(--frist);border-color:var(--frist)}
.digits .ku{font-size:15px;color:var(--mute);margin-left:4px;padding-bottom:6px;width:auto;height:auto;background:none;border:0;box-shadow:none!important}

/* Tachokette */
.kette{margin-top:14px}
.g{display:grid;grid-template-columns:58px 24px 1fr;min-height:70px}
.g .st{font-size:13px;color:var(--mute);padding-top:3px}
.g .ax{position:relative}
.g .ax:before{content:"";position:absolute;left:11px;top:0;bottom:0;border-left:var(--chainw) var(--chainstyle) var(--chain)}
.g:first-child .ax:before{top:8px}
.g .ax i{position:absolute;left:6px;top:4px;width:12px;height:12px;border-radius:50%;background:var(--bg);box-shadow:inset 0 0 0 2px var(--knot)}
body[data-stil="kappe"] .g .ax i{width:10px;height:14px;left:7px;border-radius:4px 4px 1px 1px;box-shadow:inset 0 0 0 1.4px #111318}
.g .ax i.o{background:var(--frist);box-shadow:none}
body[data-stil="kappe"] .g .ax i.o{box-shadow:inset 0 -6px 0 #111318}
.g.lu .ax:before{border-left:2px dashed var(--frist)}
.g .f{padding:0 0 14px 6px}
.g .t{font-weight:600;font-size:16px}
.g .s{font-size:13px;color:var(--mute);margin-top:2px;display:flex;gap:8px;align-items:center}
.lu .box{background:var(--fristtint);border-radius:var(--rs);padding:10px 14px;margin-bottom:14px}

/* Segment */
.seg{display:flex;gap:4px}
.seg span{flex:1;text-align:center;height:36px;line-height:36px;border-radius:999px;font-size:15px;font-weight:500;color:var(--mute)}
.seg span.an{background:var(--fg);color:#fff}
body[data-stil="kappe"] .seg span.an{background:#F1F2F4;color:#111318}

/* Schalter iOS */
.sw{width:51px;height:31px;border-radius:16px;background:var(--ac);position:relative;flex:none}
.sw:after{content:"";position:absolute;right:2px;top:2px;width:27px;height:27px;border-radius:50%;background:#fff;box-shadow:0 2px 4px rgba(0,0,0,.15)}
body[data-stil="kappe"] .sw{background:#111318}
.kennz{display:inline-flex;align-items:stretch;border:1.5px solid var(--fg);border-radius:7px;height:32px;overflow:hidden;font-weight:600;font-size:16px;letter-spacing:.05em;background:#fff}
.kennz b{background:var(--ac);color:#fff;font-size:9px;width:16px;display:flex;align-items:flex-end;justify-content:center;padding-bottom:3px;font-weight:600;letter-spacing:0}
.kennz span{padding:0 10px;display:flex;align-items:center}

/* Tacho-Rollen (mechanisches Zählwerk) */
.odo{display:inline-flex;gap:4px;padding:6px;border-radius:18px;background:var(--odo);border:1px solid var(--surfline);align-items:center}
.odo .d{width:44px;height:60px;border-radius:11px;background:#fff;position:relative;overflow:hidden;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:5px;
  box-shadow:inset 0 1px 2px rgba(17,24,39,.06),0 1px 0 rgba(255,255,255,.8)}
.odo .d i,.odo .d b{font-style:normal;font-family:"Inter Display",Inter,sans-serif;font-size:34px;line-height:1;font-weight:var(--numw);letter-spacing:-.02em;font-feature-settings:"tnum" 1,"ss01" 1}
.odo .d i{color:var(--faint);opacity:.55}
.odo .d.l i{color:var(--odolastink);opacity:.35}
.odo .d:after{content:"";position:absolute;inset:0;background:linear-gradient(rgba(255,255,255,.7) 0%,rgba(255,255,255,0) 26%,rgba(255,255,255,0) 74%,rgba(255,255,255,.7) 100%)}
.odo .d.l{background:var(--odolast)} .odo .d.l b{color:var(--odolastink)} .odo .d.l:after{background:none}
.odo .u{font-size:15px;color:var(--mute);padding:0 8px 0 6px}
.num{font-feature-settings:"tnum" 1,"ss01" 1}
/* Glas-Menüleiste */
.nav{background:linear-gradient(180deg,rgba(255,255,255,.88),rgba(246,247,250,.82))!important;backdrop-filter:blur(24px) saturate(180%);
  box-shadow:0 10px 30px rgba(17,24,39,.12),0 0 0 .5px rgba(17,24,39,.10),inset 0 1px 0 rgba(255,255,255,.95)!important}
.nav div.an:before{content:"";position:absolute;inset:-7px -2px;border-radius:22px;background:rgba(17,24,39,.06)}
.plus{box-shadow:0 10px 26px color-mix(in srgb,var(--plus) 35%,transparent),inset 0 1px 0 rgba(255,255,255,.25)!important}
/* Zweck-Symbol vorne */
.zs{width:38px;height:38px;border-radius:50%;display:flex;align-items:center;justify-content:center;flex:none;background:var(--tint);color:var(--ac);position:relative}
.zs.p{background:#F1F2F5;color:var(--mute)}
.zs .fd{position:absolute;right:-1px;top:-1px;width:11px;height:11px;border-radius:50%;background:var(--frist);box-shadow:0 0 0 2px var(--bg)}
.zs svg{width:19px;height:19px}
/* Wahl-Segment */
.wahl{display:flex;background:#F1F2F5;border-radius:999px;padding:4px;gap:4px}
.wahl span{flex:1;height:44px;border-radius:999px;display:flex;align-items:center;justify-content:center;gap:6px;font-weight:600;font-size:15px;color:var(--mute)}
.wahl span.an{background:#fff;color:var(--ac);box-shadow:0 1px 4px rgba(17,24,39,.10)}
.pille2{display:flex;align-items:center;justify-content:center;height:50px;border-radius:999px;background:#F1F2F5;color:var(--fg);font-weight:600;font-size:16px}
.mini{display:inline-flex;align-items:center;height:30px;padding:0 12px;border-radius:999px;background:#fff;font-size:14px;font-weight:600;color:var(--fg);box-shadow:0 0 0 1px var(--line)}
"""

SB = '''<div class="sb"><span>9:41</span><i><svg width="18" height="11" viewBox="0 0 18 11"><rect x="0" y="7" width="3" height="4" rx="1" fill="currentColor"/><rect x="5" y="5" width="3" height="6" rx="1" fill="currentColor"/><rect x="10" y="2.5" width="3" height="8.5" rx="1" fill="currentColor"/><rect x="15" y="0" width="3" height="11" rx="1" fill="currentColor"/></svg><svg width="26" height="12" viewBox="0 0 26 12"><rect x=".5" y=".5" width="22" height="11" rx="3.5" fill="none" stroke="currentColor" opacity=".4"/><rect x="2" y="2" width="16" height="8" rx="2" fill="currentColor"/><rect x="24" y="4" width="1.6" height="4" rx=".8" fill="currentColor" opacity=".4"/></svg></i></div>'''

IC = {
 'eingang': '<svg class="ic" viewBox="0 0 24 24"><path d="M3 6.5c3-1 6-.6 8.2 1.2L10 20c-2-1.3-4.5-1.7-7-1.3z"/><path d="M21 6.5c-3-1-6-.6-8.2 1.2L14 20c2-1.3 4.5-1.7 7-1.3z"/></svg>',
 'fahrten': '<svg class="ic" viewBox="0 0 24 24" style="stroke-width:1.8"><path d="M9 3.5 5 20.5M15 3.5l4 17"/><path d="M12 5v2.5M12 11v2.5M12 17v2.5" style="stroke-width:2.2"/></svg>',
 'bericht': '<svg class="ic" viewBox="0 0 24 24"><path d="M6 3h8l4 4v14H6z"/><path d="M14 3v4h4M9 12h6M9 16h6"/></svg>',
 'mehr': '<svg class="ic" viewBox="0 0 24 24"><circle cx="5" cy="12" r="1.2"/><circle cx="12" cy="12" r="1.2"/><circle cx="19" cy="12" r="1.2"/></svg>',
}
X = '<span class="rund"><svg class="ic" viewBox="0 0 24 24" style="width:15px;height:15px;stroke-width:2"><path d="M6 6l12 12M18 6 6 18"/></svg></span>'
CHEV = '<svg class="ic" viewBox="0 0 24 24" style="width:18px;height:18px;color:var(--faint)"><path d="M9 6l6 6-6 6"/></svg>'
CHECK = '<svg class="ic" viewBox="0 0 24 24" style="width:18px;height:18px;color:var(--ac);stroke-width:2.2"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>'
LOCK = '<svg class="ic" viewBox="0 0 24 24" style="width:16px;height:16px;stroke-width:1.8"><rect x="5" y="11" width="14" height="9" rx="2.5"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>'


def nav(aktiv):
    items = [('eingang', 'Eingang'), ('fahrten', 'Fahrten'), ('bericht', 'Bericht'), ('mehr', 'Mehr')]
    h = '<nav class="nav">'
    for key, txt in items:
        badge = '<span class="b"></span>' if key == 'eingang' else ''
        h += f'<div class="{"an" if key == aktiv else ""}">{IC[key]}{txt}{badge}</div>'
    h += '</nav><div class="plus"><svg class="ic" viewBox="0 0 24 24" style="stroke-width:2;width:24px;height:24px"><path d="M12 5v14M5 12h14"/></svg></div>'
    return h


def odo(zahl, unit=True):
    h = '<div class="odo">'
    for i, c in enumerate(zahl):
        d = int(c)
        last = i == len(zahl) - 1
        h += f'<span class="d{" l" if last else ""}"><b>{d}</b></span>'
    if unit:
        h += '<span class="u">km</span>'
    return h + '</div>'


ZS = {
 'd': '<svg class="ic" viewBox="0 0 24 24"><rect x="3.5" y="7.5" width="17" height="12" rx="3"/><path d="M9 7.5V6a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v1.5M3.5 12.5h17"/></svg>',
 'a': '<svg class="ic" viewBox="0 0 24 24"><path d="M4 11.5 12 5l8 6.5V19a1 1 0 0 1-1 1h-4.5v-5h-5v5H5a1 1 0 0 1-1-1z"/></svg>',
 'p': '<svg class="ic" viewBox="0 0 24 24"><path d="M5 6h2l1.6 9.2a1.5 1.5 0 0 0 1.5 1.3h6.6a1.5 1.5 0 0 0 1.5-1.2L19.5 9H8"/><circle cx="10" cy="20" r="1"/><circle cx="17" cy="20" r="1"/></svg>',
}


def zeile(art, frist, ziel, wann, km):
    fd = '<span class="fd"></span>' if frist else ''
    cls = 'zs p' if art == 'p' else 'zs'
    return f'<div class="r" style="justify-content:flex-start;gap:14px"><span class="{cls}">{ZS[art]}{fd}</span><div style="flex:1;min-width:0"><div style="font-weight:600">{ziel}</div><div class="kk mute" style="margin-top:2px">{wann}</div></div><div><span class="num" style="font-size:24px">{km}</span><span class="km">km</span></div></div>'


def ring(anteil, mitte, unter, farbe='var(--frist)', groesse=96):
    r = 40
    u = 2 * 3.14159 * r
    return f'''<svg viewBox="0 0 100 100" width="{groesse}" height="{groesse}" style="flex:none"><circle cx="50" cy="50" r="{r}" fill="none" stroke="var(--line)" stroke-width="8"/>
<circle cx="50" cy="50" r="{r}" fill="none" stroke="{farbe}" stroke-width="8" stroke-linecap="round" stroke-dasharray="{u*anteil:.1f} {u:.1f}" transform="rotate(-90 50 50)"/>
<text x="50" y="52" text-anchor="middle" font-family="Inter Display,Inter,sans-serif" font-size="30" font-weight="400" fill="var(--fg)">{mitte}</text>
<text x="50" y="68" text-anchor="middle" font-family="Inter,sans-serif" font-size="11" fill="var(--mute)">{unter}</text></svg>'''


S = {}

S[1] = ('Eingang', 'Fristen-Tafel (Platz 1 C2): Frist groß in Worten mit Frist-Ring, offene Fahrten, ein Hauptknopf', f'''
{SB}
<div class="in">
  <div class="kk mute" style="margin-top:6px">Sonntag, 14. Dezember</div>
  <div class="titel" style="margin-top:2px">Eingang</div>
  <div class="z" style="margin-top:30px;align-items:center">
    <div><div class="k mute">Nächste Frist</div><div class="num" style="font-size:46px;margin-top:6px">bis morgen</div><div class="k mute" style="margin-top:10px">4 Fahrten offen · 166 km</div></div>
    {ring(6/7, '1', 'Tag übrig')}
  </div>
  <div class="rows" style="margin-top:26px;border-top:1px solid var(--line)">
    {zeile('a', True, 'Zuhause Gauting', 'Mo 8.12. · Arbeitsweg?', '14')}
    {zeile('d', False, 'Brandl Metallbau', 'Mi 10.12. · dienstlich?', '81')}
    {zeile('p', False, 'Baumarkt Manching', 'Mi 10.12. · privat?', '9')}
    {zeile('d', False, 'Messe Augsburg', 'Fr 12.12. · dienstlich?', '62')}
  </div>
  <div class="pille" style="margin-top:18px">Fahrten prüfen</div>
</div>
{nav('eingang')}''')

S[2] = ('Einordnen', 'Vorschlag mit Begründung (Platz 1 C5): Route, Vorschlag mit Grund, fehlende Angabe, Wahl', f'''
{SB}
<div class="in">
  <div class="z" style="margin-top:4px">{X}<span class="k mute">Fahrt 4 von 4</span></div>
  <div class="z" style="margin-top:26px;align-items:flex-start">
    <div style="display:grid;grid-template-columns:18px 1fr;column-gap:12px;white-space:nowrap">
      <span style="width:12px;height:12px;border-radius:50%;box-shadow:inset 0 0 0 2px var(--ac);margin-top:5px"></span><div><div style="font-weight:600;font-size:18px">Gauting</div><div class="kk mute">Fr 12.12. · 07:42</div></div>
      <span style="border-left:2px dotted var(--ac2);margin:4px 0 4px 5px;height:22px"></span><span></span>
      <span style="width:12px;height:12px;border-radius:50%;background:var(--ac);margin-top:5px"></span><div><div style="font-weight:600;font-size:18px">Messe Augsburg</div><div class="kk mute">08:31</div></div>
    </div>
    <div style="text-align:right"><span class="num" style="font-size:44px">62</span><span class="km">km</span><div class="kk zw" style="color:var(--fristink);margin-top:8px;justify-content:flex-end"><span class="fl"></span>noch 5 Tage</div></div>
  </div>
  <div class="surf" style="margin-top:26px;padding:18px 20px 16px">
    <div class="kk mute">Vorschlag</div>
    <div style="font-size:28px;font-weight:600;color:var(--ac);letter-spacing:-.02em;margin-top:2px">Dienstlich</div>
    <div class="zw k" style="margin-top:8px"><svg class="ic" viewBox="0 0 24 24" style="width:17px;height:17px;color:var(--mute)"><rect x="4" y="5" width="16" height="15" rx="3"/><path d="M8 3v4M16 3v4M4 10h16"/></svg>Termin „Messe Augsburg“ im Kalender</div>
    <div style="height:1px;background:var(--line);margin:16px 0 12px"></div>
    <div class="z k"><span class="mute">Zweck</span><span class="zw">Kundengespräche {CHECK}</span></div>
    <div class="z k" style="margin-top:12px"><span class="zw" style="color:var(--fristink)"><span class="fl"></span>Partner fehlt</span><span class="mini">Fa. Kessler einsetzen</span></div>
  </div>
</div>
<div style="position:absolute;left:24px;right:24px;bottom:34px">
  <div class="wahl"><span class="an">Dienstlich</span><span>Privat</span><span>Arbeitsweg</span></div>
  <div class="pille" style="margin-top:12px">Übernehmen</div>
</div>''')

S[3] = ('Plus', 'Drei Wege (Platz 1 C2): Tacho-Zählwerk, großer Startknopf, nachtragen, Stand erfassen', f'''
{SB}
<div class="in">
  <div class="z" style="margin-top:6px"><div class="titel">Neu</div>{X}</div>
  <div class="k mute" style="margin-top:24px">Buchstand · VW Passat</div>
  <div style="margin-top:10px">{odo('48215')}</div>
  <div style="display:flex;flex-direction:column;align-items:center;margin-top:40px">
    <div style="width:150px;height:150px;border-radius:50%;background:var(--start);color:var(--onstart);display:flex;flex-direction:column;align-items:center;justify-content:center;gap:8px;box-shadow:0 0 0 12px color-mix(in srgb,var(--start) 9%,transparent),0 14px 30px color-mix(in srgb,var(--start) 30%,transparent)">
      <svg viewBox="0 0 24 24" width="26" height="26"><path d="M8 5.5v13l10.5-6.5z" fill="currentColor"/></svg>
      <span style="font-weight:600;font-size:17px">Fahrt starten</span>
    </div>
    <div class="k mute" style="margin-top:24px">Uhr und Tacho laufen ab jetzt mit</div>
  </div>
  <div class="rows" style="margin-top:28px;border-top:1px solid var(--line)">
    <div class="r"><div><div style="font-weight:600">Fahrt nachtragen</div><div class="kk mute" style="margin-top:3px">Zuletzt: Brandl · Messe Augsburg · Büro</div></div>{CHEV}</div>
    <div class="r"><div><div style="font-weight:600">Kilometerstand erfassen</div><div class="kk zw" style="margin-top:3px;color:var(--fristink)"><span class="fl"></span>fällig bis 31.12.</div></div>{CHEV}</div>
  </div>
</div>''')


def glied(stand, t, km, s, extra='', offen=False):
    zw = '<span class="fl"></span>' if offen else '<span class="zd"></span>'
    return f'<div class="g"><div class="st">{stand}</div><div class="ax"><i></i></div><div class="f"><div class="z"><span class="t">{t}</span><span><span class="num" style="font-size:20px">{km}</span><span class="km">km</span></span></div><div class="s"><span class="zw">{zw}{s}</span></div>{extra}</div></div>'


S[4] = ('Fahrten', 'Tachokette (Platz 1 Astra Aa): jede Fahrt ein Glied, Lücke sichtbar', f'''
{SB}
<div class="in">
  <div class="z" style="margin-top:6px"><div class="titel">Fahrten</div><span class="k zw" style="font-weight:600">M-WB 2741 <svg class="ic" viewBox="0 0 24 24" style="width:14px;height:14px;stroke-width:2"><path d="M6 9l6 6 6-6"/></svg></span></div>
  <div class="z" style="margin-top:18px;align-items:flex-end"><span style="font-size:20px;font-weight:600;letter-spacing:-.01em">Dezember</span><span><span class="num" style="font-size:28px">869</span><span class="km">km</span></span></div>
  <div class="z kk" style="margin-top:6px"><span class="zw" style="color:var(--fristink)"><span class="fl"></span>1 Lücke · 4 offen</span><span class="zw mute">{LOCK}Protokoll unverändert</span></div>
  <div class="kette" style="margin-top:20px">
    {glied('47.943', 'Büro → Gauting', '14', 'Mo 8.12. · offen', offen=True)}
    {glied('47.957', 'Gauting → Freising', '55', 'Di 9.12. · dienstlich', '<div class="kk" style="color:var(--ac);margin-top:3px">Korrigiert am 12.12. – Zweck ergänzt</div>')}
    <div class="g lu"><div class="st" style="color:var(--fristink)">48.012</div><div class="ax"><i class="o"></i></div><div class="f"><div class="box"><div class="z"><span style="font-weight:600">51 km fehlen</span><span class="mini" style="height:26px;font-size:13px">Prüfen</span></div><div class="kk" style="color:var(--fristink);margin-top:2px">bis Tacho 48.063 nichts erfasst</div></div></div></div>
    {glied('48.063', 'Gauting → Ingolstadt', '81', 'Mi 10.12. · offen', offen=True)}
    {glied('48.144', 'Ingolstadt → Manching', '9', 'Mi 10.12. · offen', offen=True)}
    {glied('48.153', 'Gauting → Augsburg', '62', 'Fr 12.12. · offen', offen=True)}
    <div class="g" style="min-height:24px"><div class="st" style="color:var(--fg);font-weight:600">48.215</div><div class="ax" style="height:16px"><i style="background:var(--knot)"></i></div><div class="f kk mute" style="padding-top:2px">heute</div></div>
  </div>
</div>
{nav('fahrten')}''')


def donut(teile, groesse=176):
    import math
    r, cx = 70, 90
    ges = sum(v for v, _ in teile)
    h = f'<svg viewBox="0 0 180 180" width="{groesse}" height="{groesse}">'
    a = 0.0
    for v, farbe in teile:
        span = 360 * v / ges
        a0, a1 = a + 6, a + span - 6
        if a1 <= a0:
            a1 = a0 + 0.5
        p = lambda w: (cx + r * math.sin(math.radians(w)), cx - r * math.cos(math.radians(w)))
        x0, y0 = p(a0); x1, y1 = p(a1)
        large = 1 if a1 - a0 > 180 else 0
        h += f'<path d="M{x0:.2f} {y0:.2f} A{r} {r} 0 {large} 1 {x1:.2f} {y1:.2f}" fill="none" stroke="{farbe}" stroke-width="14" stroke-linecap="round"/>'
        a += span
    h += '<text x="90" y="92" text-anchor="middle" font-family="Inter Display,Inter,sans-serif" font-size="44" font-weight="400" letter-spacing="-1.5" fill="var(--fg)">703</text><text x="90" y="114" text-anchor="middle" font-family="Inter,sans-serif" font-size="13" fill="var(--mute)">km eingeordnet</text></svg>'
    return h


S[5] = ('Bericht', 'Monatsbogen (Platz 1 C2, mit Pflichtkorrekturen): Ring, Aufteilung, offener Rest', f'''
{SB}
<div class="in">
  <div class="z" style="margin-top:6px"><div class="titel">Bericht</div><span class="mini">Jahr 2026</span></div>
  <div class="seg" style="margin-top:18px"><span>Sep</span><span>Okt</span><span>Nov</span><span class="an">Dez</span></div>
  <div style="display:flex;justify-content:center;margin-top:20px">{donut([(572,'var(--ac)'),(70,'var(--ac2)'),(61,'var(--pv)')])}</div>
  <div style="display:flex;justify-content:space-between;margin-top:14px">
    <div><div><span class="num" style="font-size:24px">572</span><span class="km">km</span></div><div class="kk mute zw" style="margin-top:4px"><span class="zd"></span>dienstlich 81 %</div></div>
    <div><div><span class="num" style="font-size:24px">70</span><span class="km">km</span></div><div class="kk mute zw" style="margin-top:4px"><span class="zd" style="background:var(--ac2)"></span>Arbeitsweg</div></div>
    <div><div><span class="num" style="font-size:24px">61</span><span class="km">km</span></div><div class="kk mute zw" style="margin-top:4px"><span class="zd" style="background:var(--pv)"></span>privat</div></div>
  </div>
  <div class="rows" style="margin-top:20px;border-top:1px solid var(--line)">
    <div class="r" style="padding:13px 0"><span class="zw" style="gap:10px"><span class="fl"></span>4 Fahrten noch offen</span><span class="mini">Einordnen</span></div>
    <div class="r" style="padding:13px 0"><span class="zw" style="gap:10px">{LOCK}Protokoll unverändert</span><span class="kk mute">214 Einträge</span></div>
  </div>
  <div style="display:flex;gap:10px;margin-top:12px"><div class="pille" style="flex:1.4;height:52px">PDF-Vorschau</div><div class="pille2" style="flex:1;height:52px">CSV</div></div>
</div>
{nav('bericht')}''')

S[6] = ('Mehr', 'Betriebsblatt mit Fahrzeugtafel (Platz 1 Astra Ab + C2): Regeln, Sicherung', f'''
{SB}
<div class="in">
  <div class="titel" style="margin-top:6px">Mehr</div>
  <div class="surf" style="margin-top:20px;padding:18px 20px">
    <div class="z"><div><div style="font-weight:600;font-size:17px">VW Passat Variant</div><div class="kk mute" style="margin-top:2px">Dienstwagen seit 1.1.2026</div></div><span class="mini">Wechseln</span></div>
    <div class="z" style="margin-top:18px;align-items:flex-end"><span class="kennz"><b>D</b><span>M·WB 2741</span></span><span><span class="num" style="font-size:30px">48.215</span><span class="km">km</span></span></div>
  </div>
  <div class="lbl">So ordnet Kilovia vor</div>
  <div class="rows">
    <div class="r"><div><div>Arbeitszeit ist dienstlich</div><div class="kk mute" style="margin-top:2px">Mo–Fr, 7–18 Uhr</div></div><span class="sw"></span></div>
    <div class="r"><div><div>Kundenorte erkennen</div><div class="kk mute" style="margin-top:2px">5 gespeicherte Orte</div></div><span class="sw"></span></div>
    <div class="r"><div><div>An offene Fahrten erinnern</div><div class="kk mute" style="margin-top:2px">nach 5 Tagen</div></div><span class="sw"></span></div>
  </div>
  <div class="lbl">Sicherung</div>
  <div class="rows">
    <div class="r"><div><div class="zw" style="gap:8px"><span class="fl"></span>Noch keine Sicherung</div><div class="kk mute" style="margin-top:2px;padding-left:16px">Fahrten liegen nur auf diesem iPhone</div></div><span class="mini">Sichern</span></div>
  </div>
</div>
{nav('mehr')}''')

PLATE = '''<div style="display:flex;justify-content:center;margin-top:28px"><div style="display:flex;height:74px;border-radius:12px;border:2px solid var(--fg);overflow:hidden;background:#fff;box-shadow:0 10px 30px rgba(17,24,39,.08)">
  <div style="width:30px;background:#1F4FD8;color:#fff;display:flex;flex-direction:column;align-items:center;justify-content:flex-end;padding-bottom:9px;gap:6px"><svg width="16" height="16" viewBox="0 0 16 16">''' + ''.join(f'<circle cx="{8+6*__import__("math").cos(k*0.5236):.2f}" cy="{8+6*__import__("math").sin(k*0.5236):.2f}" r=".9" fill="#FFC72C"/>' for k in range(12)) + '''</svg><span style="font-size:13px;font-weight:600">D</span></div>
  <div style="padding:0 20px;display:flex;align-items:center;gap:10px;white-space:nowrap;font-size:36px;font-weight:600;letter-spacing:.04em;font-family:Inter,sans-serif">M<span style="display:flex;flex-direction:column;gap:5px;margin:0 2px"><i style="width:12px;height:12px;border-radius:50%;border:1.5px solid #C9CDD5;display:block"></i><i style="width:12px;height:12px;border-radius:50%;border:1.5px solid #C9CDD5;display:block"></i></span>WB 2741<span style="width:2px;height:36px;background:var(--ac);margin-left:-4px"></span></div>
</div></div>'''

S[7] = ('Ersteinrichtung', 'Erster Eintrag (Platz 1 Astra Aa): Kennzeichen als Schild, Tachostand als Zählwerk', f'''
{SB}
<div class="in">
  <div class="z" style="margin-top:4px"><span style="display:flex;gap:6px;width:80px"><i style="flex:1;height:4px;border-radius:2px;background:var(--fg)"></i><i style="flex:1;height:4px;border-radius:2px;background:var(--line)"></i></span><span class="k zw" style="font-weight:500">Deutsch <svg class="ic" viewBox="0 0 24 24" style="width:14px;height:14px;stroke-width:2"><path d="M6 9l6 6 6-6"/></svg></span></div>
  <div class="titel" style="margin-top:34px;font-size:32px">Dein erstes Fahrzeug</div>
  <div class="mute" style="margin-top:8px;line-height:1.45">Kennzeichen und Tachostand – damit beginnt dein Fahrtenbuch.</div>
  {PLATE}
  <div class="lbl" style="margin-top:40px;text-align:center">Tachostand heute</div>
  <div style="display:flex;justify-content:center;margin-top:4px">{odo('48215')}</div>
  <div class="kk mute" style="text-align:center;margin-top:10px">ganze Kilometer, wie auf dem Tacho</div>
</div>
<div style="position:absolute;left:24px;right:24px;bottom:34px">
  <div class="kk mute" style="text-align:center;margin-bottom:14px;line-height:1.45">Kein Konto nötig. Alles bleibt auf diesem iPhone.</div>
  <div class="pille">Weiter</div>
</div>''')


INFO = {
 'kobalt': '<b>Kobalt leicht</b> (Empfehlung): Weiß, hellgraue Flächen ohne Rahmen, schwarzer Hauptknopf, Kobalt #1F4FD8 nur für die Kette, „dienstlich“ und Werte, Gelb #FFC72C nur für Frist/offen. Eine Hauptfarbe: Schwarz (Knöpfe, Plus, Start). Markenzeichen: Tachokette als feine Kobaltlinie · Frist groß in Worten („bis morgen“) · Tacho-Zählwerk mit Kobalt-Endrolle.',
 'mittelstreifen': '<b>Mittelstreifen</b>: kühles Hellgrau mit weißen, leicht schwebenden Karten (Radius 24), Hauptfarbe Kobalt für alle Knöpfe, Plus und Start, Zahlen kräftiger (500). Markenzeichen: gestrichelter Kobalt-Mittelstreifen als Kette · Kobalt-Endrolle im Zählwerk.',
 'kappe': '<b>Gelbe Kappe</b>: Weiß mit feinen Linien (Radius 16), Hauptfarbe Gelb #FFC72C wie das App-Symbol (Knöpfe, Plus, Start), sehr dünne Zahlen (200), Kobalt nur für „dienstlich“. Markenzeichen: Leitpfosten-Kappen statt Punkten in der Kette (gelbe Kappe = offen) · gelbe Endziffer im Tacho.',
}


def main():
    figs = ''
    for n in range(1, 8):
        titel, cap, html = S[n]
        figs += f'<figure><section class="phone" id="s{n}">{html}</section><figcaption><b>{n} {titel}</b> – {cap}</figcaption></figure>\n'
    import json
    page = f'''<!doctype html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Kilovia v2 – leichte Grundstile</title>
<style>{CSS}</style></head>
<body data-stil="kobalt"><div class="seite">
<div class="kopf"><h1>Kilovia – leichtes Aussehen (Entwurf v2)</h1>
<p>Sieben Bildschirme nach dem Design-Standard des Inhabers (14.12.2026). Abläufe und Aufbau sind die Platz-1-Varianten aus <code>../abstimmung.md</code>; neu ist nur das Aussehen. Grundstil oben umschaltbar. Erzeugt mit <code>bauen.py</code>, Bilder mit <code>render.js</code>.</p></div>
<div class="umschalter" id="umschalter"><button data-s="kobalt" class="an">Kobalt leicht (Empfehlung)</button><button data-s="mittelstreifen">Mittelstreifen</button><button data-s="kappe">Gelbe Kappe</button></div>
<div class="stilinfo" id="stilinfo"></div>
<div class="reihe">
{figs}</div></div>
<script>
var INFO={json.dumps(INFO, ensure_ascii=False)};
function setze(s){{document.body.dataset.stil=s;document.querySelectorAll('#umschalter button').forEach(function(b){{b.classList.toggle('an',b.dataset.s===s)}});document.getElementById('stilinfo').innerHTML=INFO[s];}}
document.getElementById('umschalter').addEventListener('click',function(e){{if(e.target.dataset.s)setze(e.target.dataset.s)}});
setze(new URLSearchParams(location.search).get('stil')||'kobalt');
</script></body></html>'''
    Path(__file__).with_name('index.html').write_text(page, encoding='utf-8')


if __name__ == '__main__':
    main()
