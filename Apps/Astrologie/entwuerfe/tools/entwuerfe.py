#!/usr/bin/env python3
"""Erzeugt die Entwürfe für Aspekta (Grundstile + je Bildschirm 5 Varianten) als HTML; Bilder macht bilder.js (Playwright).
Regeln: koordination/DESIGN_STANDARD.md (weiß/kühl, Grotesk, ein Akzent, kein KI-Look), Apps/Astrologie/SOLL.md 9–11."""
import os, math
OUT = os.path.join(os.path.dirname(__file__), "..", "html")

STILE = {
  # id: (Name, Hintergrund, Fläche, Text, grau, Linie, Akzent, Tönung, Zweitfarbe, Schrift, Radius, Idee)
  "mitternacht": ("Mitternacht", "#FFFFFF", "#F6F7F9", "#111318", "#6B7280", "#ECEDF0", "#1B2550", "#EEF0F8", "#FF7A2F", "-apple-system, 'SF Pro Text', Inter, sans-serif", 20, "Nachthimmel als feine dunkle Tinte auf Weiß, Sonne nur als oranger Punkt"),
  "sternkarte":  ("Sternkarte", "#FAFAFB", "#FFFFFF", "#0F172A", "#64748B", "#E6E8EE", "#2747D9", "#EAEFFF", "#F5B400", "Inter, -apple-system, sans-serif", 14, "Feines Koordinatennetz wie eine Sternkarte, Kobalt-Linien"),
  "daemmerung":  ("Dämmerung", "#FFFFFF", "#F7F6FA", "#16141C", "#6E6A7C", "#EEECF3", "#B23A86", "#F8EAF3", "#4C5BD4", "Manrope, -apple-system, sans-serif", 22, "Die Minuten nach Sonnenuntergang: ein warmes Magenta als einziger Akzent"),
  "mondlicht":   ("Mondlicht", "#FFFFFF", "#F4F5F7", "#0B0B0F", "#71717A", "#E5E7EB", "#0B0B0F", "#F1F2F4", "#9AA3B2", "-apple-system, 'SF Pro Display', sans-serif", 18, "Schwarz-Weiß wie Mondlicht, Silbergrau für Nebeninfos"),
  "zenit":       ("Zenit", "#F6F8FB", "#FFFFFF", "#0E1726", "#5B6B80", "#E3E8EF", "#1E88E5", "#E6F2FD", "#FFC23D", "'Plus Jakarta Sans', -apple-system, sans-serif", 24, "Klarer Mittagshimmel: Himmelblau, Gelb sparsam für die Sonne"),
}
COSTAR = ("So macht es der Marktführer (Co–Star) – nur zum Vergleich, wird nie gebaut", "#FFFFFF", "#FFFFFF", "#000000", "#000000", "#000000", "#000000", "#FFFFFF", "#000000", "'Courier New', monospace", 0, "Schwarz-Weiß, Großbuchstaben, Strichzeichnungen")

def css(s):
    n, bg, card, ink, mute, line, acc, tint, sec, font, r, _ = s
    return f"""--bg:{bg};--card:{card};--ink:{ink};--mute:{mute};--line:{line};--acc:{acc};--tint:{tint};--sec:{sec};--font:{font};--r:{r}px;"""

BASE = """<style>
*{box-sizing:border-box;margin:0;padding:0}
body{font-family:-apple-system,Inter,sans-serif;background:#E9EBEF;padding:24px;color:#111}
.board{display:flex;gap:22px;align-items:flex-start;flex-wrap:nowrap}
.cap{width:300px;font-size:12px;line-height:1.35;color:#333;margin-top:8px}
.cap b{display:block;font-size:13px;margin-bottom:2px}
.ph{width:300px;height:640px;background:var(--bg);color:var(--ink);font-family:var(--font);border-radius:34px;overflow:hidden;position:relative;box-shadow:0 2px 14px rgba(0,0,0,.12);border:1px solid #d8dbe0}
.in{padding:44px 18px 80px}
.mute{color:var(--mute)} .acc{color:var(--acc)}
.small{font-size:11px} .t{font-size:13px;line-height:1.4}
.lead{font-size:22px;line-height:1.22;font-weight:400;letter-spacing:-.2px}
.h{font-size:15px;font-weight:600}
.card{background:var(--card);border-radius:var(--r);padding:12px;border:1px solid var(--line)}
.pill{background:var(--acc);color:#fff;border-radius:999px;text-align:center;padding:10px;font-size:13px;font-weight:600}
.opill{border:1px solid var(--line);border-radius:999px;text-align:center;padding:9px;font-size:13px}
.tab{position:absolute;bottom:0;left:0;right:0;height:62px;border-top:1px solid var(--line);background:var(--bg);display:flex;justify-content:space-around;align-items:center;font-size:9px;color:var(--mute)}
.tab div{text-align:center}.tab .on{color:var(--acc);font-weight:600}
.tab .mid{width:42px;height:42px;border-radius:50%;background:var(--acc);margin-top:-8px}
.row{display:flex;gap:10px}.col{flex:1}
.dot{display:inline-block;width:7px;height:7px;border-radius:50%;background:var(--sec);margin-right:6px}
.hr{height:1px;background:var(--line);margin:12px 0}
.chip{display:inline-block;border:1px solid var(--line);border-radius:999px;padding:3px 8px;font-size:10px;margin:2px}
.up{text-transform:uppercase;letter-spacing:1px}
</style>"""

def tab(on="Heute", costar=False):
    if costar:
        return '<div class="tab up" style="font-size:8px"><div class="on">Today</div><div>Friends</div><div>You</div><div>Updates</div></div>'
    items = ["Heute", "Horoskop", "+", "Himmel", "Profil"]
    h = ""
    for i in items:
        if i == "+": h += '<div><div class="mid"></div></div>'
        else: h += f'<div class="{"on" if i==on else ""}">○<br>{i}</div>'
    return f'<div class="tab">{h}</div>'

def wheel(size=220, acc="var(--acc)", fine=True, costar=False):
    c = size/2; r1 = c-4; r2 = c-26; r3 = c-60
    sv = f'<svg width="{size}" height="{size}" viewBox="0 0 {size} {size}">'
    w = 1 if costar else .8
    for r in (r1, r2, r3):
        sv += f'<circle cx="{c}" cy="{c}" r="{r}" fill="none" stroke="{"#000" if costar else "var(--line)"}" stroke-width="{w}"/>'
    for i in range(12):
        a = math.radians(i*30)
        sv += f'<line x1="{c+r2*math.cos(a)}" y1="{c+r2*math.sin(a)}" x2="{c+r1*math.cos(a)}" y2="{c+r1*math.sin(a)}" stroke="{"#000" if costar else "var(--line)"}" stroke-width="{w}"/>'
    if fine and not costar:
        for i in range(72):
            a = math.radians(i*5); rr = r2-3
            sv += f'<line x1="{c+r2*math.cos(a)}" y1="{c+r2*math.sin(a)}" x2="{c+rr*math.cos(a)}" y2="{c+rr*math.sin(a)}" stroke="var(--mute)" stroke-width=".5"/>'
    pts = [12, 47, 95, 133, 170, 205, 250, 288, 318, 341]
    for k, p in enumerate(pts):
        a = math.radians(p); rr = r2-16
        x, y = c+rr*math.cos(a), c+rr*math.sin(a)
        col = "var(--sec)" if k == 0 else acc
        sv += f'<circle cx="{x}" cy="{y}" r="{4 if k<2 else 3}" fill="{"#000" if costar else col}"/>'
    for a1, a2, t in [(12, 133, 0), (47, 250, 1), (95, 288, 0), (170, 341, 1)]:
        p1 = math.radians(a1); p2 = math.radians(a2)
        col = "#000" if costar else (acc if t == 0 else "var(--mute)")
        sv += f'<line x1="{c+r3*math.cos(p1)}" y1="{c+r3*math.sin(p1)}" x2="{c+r3*math.cos(p2)}" y2="{c+r3*math.sin(p2)}" stroke="{col}" stroke-width=".8" {"stroke-dasharray=\'3 3\'" if t else ""}/>'
    return sv + "</svg>"

# ---------- Bildschirme ----------
SATZ = "Heute trägt dich Ruhe weiter als Tempo."
WARUM = "weil der Mond im Trigon zu deiner Venus steht"

def s1(v):
    if v == 1:
        return f'''<div class="in up" style="text-align:center"><div class="small">Friday, Dec 18</div><div style="height:40px"></div>
<div style="font-size:20px;line-height:1.3">IT'S OKAY TO STAY<br>IN TODAY.</div><div style="height:30px"></div>
<div class="row small" style="text-align:left"><div class="col"><b>DO</b><br>Silence<br>Long walks<br>Lists</div><div class="col"><b>DON'T</b><br>Explaining<br>Guilt<br>Gossip</div></div>
<div style="height:30px"></div><div class="small">YOUR DAY AT A GLANCE ›</div></div>{tab(costar=True)}'''
    if v == 2:
        return f'''<div class="in"><div class="small mute"><span class="dot"></span>Freitag, 18. Dezember · Mond in Fische</div><div style="height:14px"></div>
<div class="lead">{SATZ}</div><div class="small acc" style="margin-top:6px">{WARUM}</div><div style="height:18px"></div>
<div class="row"><div class="col"><div class="small mute">Tun</div><div class="t">+ Langsam antworten</div><div class="t">+ Etwas aufräumen</div><div class="t">+ Früh ins Bett</div></div>
<div style="width:1px;background:var(--line)"></div><div class="col"><div class="small mute">Lassen</div><div class="t">– Streit klären</div><div class="t">– Große Käufe</div><div class="t">– Zu viel planen</div></div></div>
<div style="height:16px"></div><div class="card"><div class="small mute">Dein Tagebuch · 16 Tage</div><div style="letter-spacing:3px;color:var(--acc)">● ● ○ ● ● ● ○ ● ● ● ○ ● ● ● ● ●</div><div style="height:8px"></div><div class="row"><div class="pill col">Foto vom Tag</div><div class="opill" style="width:90px">Satz</div></div></div>
<div style="height:14px"></div><div class="h">Tiefer schauen ⌄</div></div>{tab()}'''
    if v == 3:
        # Himmelsuhr: Bogen mit Mondlauf oben, Satz darunter
        return f'''<div class="in"><svg width="264" height="110"><path d="M10 100 A122 122 0 0 1 254 100" fill="none" stroke="var(--line)" stroke-width="1"/>
<path d="M10 100 A122 122 0 0 1 150 24" fill="none" stroke="var(--acc)" stroke-width="2"/><circle cx="150" cy="24" r="6" fill="var(--acc)"/><circle cx="40" cy="62" r="4" fill="var(--sec)"/>
<text x="160" y="20" font-size="10" fill="var(--mute)">Mond 21:40 · Fische</text><text x="10" y="114" font-size="9" fill="var(--mute)">Aufgang</text><text x="214" y="114" font-size="9" fill="var(--mute)">Untergang</text></svg>
<div style="height:10px"></div><div class="lead">{SATZ}</div><div class="small acc" style="margin-top:6px">{WARUM}</div><div class="hr"></div>
<div class="t"><b>Tun</b> · langsam antworten · aufräumen · früh schlafen</div><div class="t" style="margin-top:6px"><b>Lassen</b> · Streit klären · große Käufe</div>
<div style="height:14px"></div><div class="pill">Wie war dein Tag? Foto</div></div>{tab()}'''
    if v == 4:
        # Tageszeile: Transite als Zeitstrahl über den Tag
        return f'''<div class="in"><div class="small mute">Fr 18. Dez</div><div class="lead" style="margin-top:6px">{SATZ}</div><div style="height:16px"></div>
<div class="small mute">Dein Tag</div><div style="position:relative;height:70px;margin-top:6px"><div style="position:absolute;top:30px;left:0;right:0;height:1px;background:var(--line)"></div>
<div style="position:absolute;left:8%;top:22px;width:40%;height:16px;border-radius:8px;background:var(--tint);border:1px solid var(--acc)"></div><div class="small" style="position:absolute;left:9%;top:44px">Mond △ Venus</div>
<div style="position:absolute;left:55%;top:22px;width:35%;height:16px;border-radius:8px;background:var(--card);border:1px dashed var(--mute)"></div><div class="small mute" style="position:absolute;left:56%;top:4px">Mars □ Sonne</div>
<div style="position:absolute;left:62%;top:18px;width:2px;height:24px;background:var(--sec)"></div></div>
<div class="row"><div class="col card"><div class="small mute">Tun</div><div class="t">Langsam antworten</div></div><div class="col card"><div class="small mute">Lassen</div><div class="t">Streit klären</div></div></div>
<div style="height:14px"></div><div class="pill">Tagebuch: Foto vom Tag</div></div>{tab()}'''
    if v == 5:
        return f'''<div class="in"><div class="small mute">18. Dezember</div><div style="height:10px"></div><div class="card" style="padding:18px;min-height:250px;background:var(--tint);border:none">
<div class="lead" style="font-size:24px">{SATZ}</div><div class="small acc" style="margin-top:10px">{WARUM}</div><div style="height:60px"></div><div class="small mute">1 / 4 · wischen für Tun, Lassen, Mond, Tagebuch</div></div>
<div style="height:12px"></div><div class="row"><div class="opill col">Teilen</div><div class="pill col">Foto vom Tag</div></div></div>{tab()}'''

def s2(v):
    if v == 1:
        return f'''<div class="in up" style="text-align:center"><div class="small">YOU</div><div style="height:16px"></div><div style="display:flex;justify-content:center">{wheel(230, costar=True)}</div>
<div style="height:10px"></div><div class="small" style="text-align:left;line-height:1.9">☉ SUN — SAGITTARIUS<br>☽ MOON — PISCES<br>↑ RISING — LEO<br>☿ MERCURY — CAPRICORN</div></div>{tab(costar=True)}'''
    if v == 2:
        return f'''<div class="in"><div class="h">Dein Horoskop</div><div class="small mute">14. Mai 1994 · 07:20 · Wien</div><div style="display:flex;justify-content:center;margin:10px 0">{wheel(240)}</div>
<div class="t"><span class="dot"></span>Sonne <span class="mute">23° Stier · 12. Haus</span></div><div class="t" style="margin-top:4px">○ Mond <span class="mute">8° Fische · 8. Haus</span></div><div class="t" style="margin-top:4px">○ Aszendent <span class="mute">2° Zwillinge</span></div></div>{tab("Horoskop")}'''
    if v == 3:
        rows = "".join(f'<div class="row t" style="padding:7px 0;border-bottom:1px solid var(--line)"><div class="col">{a}</div><div class="mute">{b}</div><div class="acc" style="width:30px;text-align:right">{c}</div></div>' for a, b, c in [("Sonne", "23° Stier", "12"), ("Mond", "8° Fische", "8"), ("Merkur", "4° Zwillinge", "1"), ("Venus", "19° Widder", "11"), ("Mars", "27° Widder", "11"), ("Jupiter", "6° Skorpion", "5"), ("Saturn", "8° Fische", "9")])
        return f'''<div class="in"><div class="row"><div class="col"><div class="h">Dein Horoskop</div><div class="small mute">Planetenstände bei deiner Geburt</div></div>{wheel(70, fine=False)}</div><div style="height:10px"></div>{rows}<div class="small mute" style="margin-top:8px">Antippen für die Deutung</div></div>{tab("Horoskop")}'''
    if v == 4:
        tiles = "".join(f'<div class="col card" style="padding:10px"><div class="small mute">{a}</div><div style="font-size:16px;font-weight:600;margin-top:4px">{b}</div><div class="small acc">{c}</div></div>' for a, b, c in [("Sonne", "Stier", "Wesen"), ("Mond", "Fische", "Gefühl"), ("Aszendent", "Zwillinge", "Auftreten")])
        return f'''<div class="in"><div class="h">Deine drei Pfeiler</div><div style="height:8px"></div><div class="row">{tiles}</div><div style="display:flex;justify-content:center;margin:12px 0">{wheel(200)}</div><div class="small mute">Häuser: Placidus · umstellbar</div></div>{tab("Horoskop")}'''
    if v == 5:
        band = '<svg width="264" height="120"><line x1="0" y1="60" x2="264" y2="60" stroke="var(--line)"/>'
        for i in range(13):
            x = i*22
            band += f'<line x1="{x}" y1="52" x2="{x}" y2="68" stroke="var(--mute)" stroke-width=".6"/>'
        for x, y, n in [(30, 40, "☉"), (180, 80, "☽"), (62, 40, "☿"), (12, 82, "♀"), (20, 30, "♂"), (140, 88, "♃")]:
            band += f'<circle cx="{x}" cy="{y}" r="4" fill="var(--acc)"/><line x1="{x}" y1="{y}" x2="{x}" y2="60" stroke="var(--acc)" stroke-width=".6"/>'
        band += '</svg>'
        return f'''<div class="in"><div class="h">Dein Himmelsband</div><div class="small mute">Der Tierkreis als Linie, von Widder bis Fische</div><div style="height:16px"></div>{band}
<div class="small mute" style="display:flex;justify-content:space-between"><span>Widder</span><span>Krebs</span><span>Waage</span><span>Steinbock</span></div><div class="hr"></div><div class="t">Sonne 23° Stier · Mond 8° Fische · Aszendent 2° Zwillinge</div></div>{tab("Horoskop")}'''

SKYBG = "linear-gradient(#0b1226,#1d2a4a 70%,#2b2f3a)"
def s3(v):
    if v == 1:
        return f'''<div style="height:100%;background:#000;color:#fff;position:relative;font-family:'Courier New'"><div style="position:absolute;top:220px;left:60px" class="small up">· MARS</div><div style="position:absolute;top:120px;left:180px" class="small up">· VENUS</div>
<div style="position:absolute;bottom:90px;left:20px;right:20px" class="small up">Co–Star hat keine Himmels-Kamera.<br>Nachzeichnung: Sternkarten-Apps (Sky Guide) – dunkle Karte, Sternbilder</div></div>'''
    if v == 2:
        return f'''<div style="height:100%;background:{SKYBG};position:relative;color:#fff"><div style="position:absolute;top:300px;left:0;right:0;height:1px;background:rgba(255,255,255,.5)"></div><div class="small" style="position:absolute;top:286px;left:140px">S</div>
<div style="position:absolute;top:170px;left:80px;text-align:center"><div style="width:16px;height:16px;border-radius:50%;background:#fff;margin:auto"></div><div class="small">Mond</div></div>
<div style="position:absolute;top:120px;left:200px;text-align:center"><div style="width:9px;height:9px;border-radius:50%;background:#fff;margin:auto"></div><div class="small">Mars</div><div style="font-size:9px;opacity:.8">bei Geburt 27° Widder</div></div>
<div style="position:absolute;top:380px;left:120px;text-align:center;opacity:.5"><div style="width:16px;height:16px;border-radius:50%;background:var(--sec);margin:auto"></div><div class="small">Sonne · unter dem Horizont</div></div>
<div class="small" style="position:absolute;bottom:80px;left:50px;background:rgba(0,0,0,.45);padding:6px 12px;border-radius:99px">Halte das iPhone an den Himmel</div></div>'''
    if v == 3:
        return f'''<div style="height:100%;background:{SKYBG};position:relative;color:#fff"><div style="position:absolute;top:240px;left:0;right:0;height:1px;background:rgba(255,255,255,.5)"></div>
<div style="position:absolute;top:130px;left:170px;width:22px;height:22px;border-radius:50%;border:1.5px solid #fff"></div><div style="position:absolute;top:137px;left:177px;width:8px;height:8px;border-radius:50%;background:#fff"></div>
<div style="position:absolute;bottom:0;left:0;right:0;background:var(--bg);color:var(--ink);border-radius:22px 22px 0 0;padding:16px 18px 70px"><div class="h">Dein Mars steht gerade dort</div><div class="t mute" style="margin-top:4px">Er wandert durch die Fische, 3° von deinem Geburts-Mond. Heute Nacht 32° hoch im Südosten.</div><div style="height:10px"></div><div class="row"><span class="chip">Mond</span><span class="chip">Venus</span><span class="chip" style="background:var(--acc);color:#fff;border-color:var(--acc)">Mars</span><span class="chip">Jupiter</span></div></div></div>'''
    if v == 4:
        radar = '<svg width="250" height="250"><circle cx="125" cy="125" r="118" fill="none" stroke="var(--line)"/><circle cx="125" cy="125" r="70" fill="none" stroke="var(--line)"/><circle cx="125" cy="125" r="25" fill="none" stroke="var(--line)"/>'
        for x, y, n in [(170, 80, "Mars"), (90, 60, "Mond"), (60, 170, "Venus"), (190, 190, "Jupiter")]:
            radar += f'<circle cx="{x}" cy="{y}" r="5" fill="var(--acc)"/><text x="{x+8}" y="{y+4}" font-size="10" fill="var(--ink)">{n}</text>'
        radar += '<text x="120" y="14" font-size="10" fill="var(--mute)">N</text><text x="120" y="245" font-size="10" fill="var(--mute)">S</text></svg>'
        return f'''<div class="in"><div class="h">Himmel über dir</div><div class="small mute">Rand = Horizont, Mitte = direkt über dir</div><div style="display:flex;justify-content:center;margin:14px 0">{radar}</div><div class="pill">Mit Kamera ansehen</div></div>{tab("Himmel")}'''
    if v == 5:
        return f'''<div class="in"><div class="h">Wer ist heute Nacht oben?</div><div style="height:14px"></div><div style="height:120px;border-radius:var(--r);background:var(--tint);position:relative">
<div style="position:absolute;bottom:20px;left:0;right:0;height:1px;background:var(--mute)"></div><div style="position:absolute;left:20%;bottom:60px" class="small">● Mond</div><div style="position:absolute;left:60%;bottom:80px" class="small">● Mars</div><div style="position:absolute;left:80%;bottom:40px" class="small">● Jupiter</div><div class="small mute" style="position:absolute;bottom:4px;left:6px">O</div><div class="small mute" style="position:absolute;bottom:4px;right:6px">W</div></div>
<div style="height:14px"></div><div class="t">Mars · 32° hoch · Südost · bis 04:10</div><div class="t" style="margin-top:4px">Jupiter · 18° · Ost · ab 21:00</div><div style="height:14px"></div><div class="pill">Kamera an den Himmel</div></div>{tab("Himmel")}'''

def s4(v):
    if v == 1:
        return f'''<div class="in up"><div class="small">UPDATES</div><div class="hr" style="background:#000"></div><div class="small" style="line-height:1.8">MOON SQUARE YOUR SUN<br>TODAY · 3 FRIENDS ARE FEELING THIS<br>────────<br>VENUS ENTERS CAPRICORN<br>YESTERDAY</div><div style="height:16px"></div><div class="small">(Co–Star hat kein Tagebuch – Nachzeichnung der Meldungs-Liste)</div></div>{tab(costar=True)}'''
    if v == 2:
        return f'''<div class="in"><div class="h">Tagebuch</div><div class="small mute">16 Tage · 4 Wochen bis zum Bericht</div><div style="letter-spacing:4px;color:var(--acc);margin:10px 0">● ● ○ ● ● ● ○ ● ● ● ○ ● ● ● ● ●</div>
<div class="card"><div class="row"><div style="width:56px;height:56px;border-radius:12px;background:#c9d2e3"></div><div class="col"><div class="small mute">Gestern · Stimmung 4/5</div><div class="t">Spaziergang am Kanal, endlich Ruhe.</div><div class="small acc">Mond △ Venus</div></div></div></div>
<div style="height:8px"></div><div class="card"><div class="small mute">Muster (ab 14 Tagen)</div><div class="t">An Tagen mit Mond □ Sonne schriebst du 5 von 7 Mal „müde“. Zusammenhang, kein Beweis.</div></div></div>{tab("Heute")}'''
    if v == 3:
        cells = ""
        moods = [4,3,2,4,5,3,2,3,4,4,2,3,5,4,3,2,0,0,0,0,0,0,0,0,0,0,0,0]
        for m in moods:
            op = [0, .15, .3, .5, .75, 1][m]
            cells += f'<div style="width:32px;height:32px;border-radius:9px;background:{"var(--acc)" if m else "var(--card)"};opacity:{op if m else 1};border:1px solid var(--line)"></div>'
        return f'''<div class="in"><div class="h">Dezember</div><div class="small mute">Farbe = Stimmung</div><div style="display:flex;flex-wrap:wrap;gap:5px;margin:12px 0">{cells}</div><div class="card"><div class="t">Deine 3 besten Tage hatten alle den Mond im Wasserzeichen.</div><div class="small mute">3 von 3 · noch zu wenig für einen Schluss</div></div></div>{tab("Heute")}'''
    if v == 4:
        return f'''<div class="in"><div class="small mute">Dein Monat · 28 Tage</div><div class="lead" style="margin-top:6px">Kein klares Muster – und das ist auch ein Ergebnis.</div><div style="height:14px"></div>
<div class="t"><b>5 von 7</b> <span class="mute">Tage mit Mond □ Sonne: „müde“</span></div><div class="t" style="margin-top:6px"><b>2 von 9</b> <span class="mute">Tage mit Venus-Trigon: „Streit“</span></div><div class="t" style="margin-top:6px"><b>0,6</b> <span class="mute">Trefferquote insgesamt (Zufall ≈ 0,5)</span></div>
<div class="hr"></div><div class="small mute">Zusammenhang, kein Beweis. Ab 14 Tagen.</div><div style="height:12px"></div><div class="opill">Bericht teilen</div></div>{tab("Heute")}'''
    if v == 5:
        g = "".join(f'<div style="width:84px;height:84px;border-radius:10px;background:hsl({200+i*9},25%,{70-i*2}%)"></div>' for i in range(9))
        return f'''<div class="in"><div class="h">Deine Tage in Bildern</div><div style="display:flex;flex-wrap:wrap;gap:6px;margin:12px 0">{g}</div><div class="small mute">Antippen: Foto, Satz, Planeten des Tages</div></div>{tab("Heute")}'''

def s5(v):
    if v == 1:
        return f'''<div class="in up" style="text-align:center"><div style="font-size:18px;margin-top:40px">CO–STAR PLUS</div><div class="small" style="margin-top:14px">UNLOCK FRIEND REPORTS</div><div style="height:40px"></div><div style="border:1px solid #000;padding:12px" class="small">$2.99 PER FRIEND<br>OR $8.99 / MONTH</div><div style="height:20px"></div><div style="background:#000;color:#fff;padding:12px" class="small">CONTINUE</div></div>'''
    if v == 2:
        return f'''<div class="in"><div class="lead">Aspekta Plus</div><div class="t mute" style="margin-top:6px">Tagebuch-Auswertung, Muster-Berichte, alle Vergleiche.</div><div style="height:14px"></div>
<div class="card" style="border:1.5px solid var(--acc)"><div class="row"><div class="col h">Jährlich</div><div class="h">34,99 €</div></div><div class="small mute">7 Tage gratis · 2,92 € im Monat</div></div><div style="height:8px"></div>
<div class="card"><div class="row"><div class="col h">Monatlich</div><div class="h">4,99 €</div></div></div><div style="height:12px"></div><div class="small mute">Gratis bleibt: Horoskop, Tagessatz, Himmel, 2 Vergleiche, Tagebuch schreiben. Kündigen jederzeit in den Einstellungen.</div><div style="height:14px"></div><div class="pill">7 Tage gratis testen</div></div>'''
    if v == 3:
        rows = "".join(f'<div class="row t" style="padding:6px 0;border-bottom:1px solid var(--line)"><div class="col">{a}</div><div style="width:46px;text-align:center">{b}</div><div style="width:46px;text-align:center" class="acc">{c}</div></div>' for a, b, c in [("Horoskop", "✓", "✓"), ("Tagessatz + Warum", "✓", "✓"), ("Himmel per Kamera", "✓", "✓"), ("Vergleiche", "2", "alle"), ("Foto-Auswertung", "3", "✓"), ("Muster-Bericht", "–", "✓")])
        return f'''<div class="in"><div class="h">Was gratis bleibt – und was Plus dazu gibt</div><div style="height:8px"></div><div class="row small mute"><div class="col"></div><div style="width:46px;text-align:center">Gratis</div><div style="width:46px;text-align:center">Plus</div></div>{rows}<div style="height:12px"></div><div class="pill">Plus: 34,99 € / Jahr · 7 Tage gratis</div><div class="small mute" style="text-align:center;margin-top:6px">oder 4,99 € im Monat</div></div>'''
    if v == 4:
        return f'''<div class="in"><div class="lead">So läuft dein Test</div><div style="height:16px"></div>
<div style="border-left:2px solid var(--acc);padding-left:12px"><div class="h">Heute</div><div class="t mute">Alles frei: Berichte, Vergleiche, Fragen.</div><div style="height:12px"></div><div class="h">Tag 5</div><div class="t mute">Wir erinnern dich, bevor etwas kostet.</div><div style="height:12px"></div><div class="h">Tag 7</div><div class="t mute">34,99 € für ein Jahr – oder vorher kündigen.</div></div>
<div style="height:16px"></div><div class="pill">7 Tage gratis</div><div class="small mute" style="text-align:center;margin-top:6px">Monatlich 4,99 € · jederzeit kündbar</div></div>'''
    if v == 5:
        return f'''<div class="in" style="text-align:center"><div style="height:60px"></div><div class="small mute">Ein Preis, alles drin</div><div style="font-size:44px;font-weight:300;margin:6px 0">34,99 €</div><div class="t mute">pro Jahr · 7 Tage gratis</div><div style="height:30px"></div><div class="pill">Gratis testen</div><div class="small mute" style="margin-top:10px">Monatlich? 4,99 €</div></div>'''

SCREENS = {"s1": ("Heute", s1), "s2": ("Horoskop", s2), "s3": ("Himmel", s3), "s4": ("Tagebuch", s4), "s5": ("Bezahlseite", s5)}
CAP = {
 "s1": ["Nachzeichnung Co–Star: Großbuchstaben-Satz, DO/DON'T-Wörter", "Satz + Tun/Lassen-Spalten mit Warum, Tagebuch-Punktstreifen (bisheriger Bau)", "Himmelsuhr: Mondbogen des Tages oben, Satz, Tun/Lassen als Zeilen", "Tageszeile: Transite als Zeitstrahl über den Tag", "Karte zum Wischen und Teilen"],
 "s2": ["Nachzeichnung Co–Star: Strichkreis + Großbuchstaben-Liste", "Großer Messkreis mit Gradteilung + 3 Kernzeilen", "Tabelle zuerst, Kreis klein", "Drei Pfeiler (Sonne/Mond/Aszendent) + Kreis", "Himmelsband: Tierkreis als Linie statt Kreis"],
 "s3": ["Nachzeichnung (Co–Star hat keine): dunkle Sternkarte", "Kamera mit Punkten, Geburtsgrad unter dem Namen", "Kamera + Blatt „Dein Mars steht gerade dort“", "Radar ohne Kamera, Kamera als Knopf", "Horizont-Streifen + Liste mit Zeiten"],
 "s4": ["Nachzeichnung Co–Star: Meldungs-Liste (kein Tagebuch)", "Punktstreifen + letzter Eintrag + Muster-Karte", "Monats-Raster, Farbe = Stimmung", "Muster-Bericht als Satz + Zahlen „x von y“", "Foto-Raster"],
 "s5": ["Nachzeichnung Co–Star: Preis je Freund", "Zwei Tarife, Gratis-Teil klar genannt", "Tabelle Gratis/Plus", "Test-Zeitleiste Heute/Tag 5/Tag 7", "Ein Preis groß"],
}

def page(title, inner):
    return f'<!doctype html><html><head><meta charset="utf-8"><title>{title}</title>{BASE}</head><body>{inner}</body></html>'

def build(stil="mitternacht"):
    os.makedirs(OUT, exist_ok=True)
    s = STILE[stil]
    for sid, (name, fn) in SCREENS.items():
        cells = ""
        for v in range(1, 6):
            st = COSTAR if v == 1 else s
            body = fn(v)
            one = f'<div class="ph" style="{css(st)}">{body}</div>'
            open(os.path.join(OUT, f"{sid}-v{v}.html"), "w").write(page(f"{name} v{v}", one))
            cells += f'<div>{one}<div class="cap"><b>v{v}</b>{CAP[sid][v-1]}</div></div>'
        open(os.path.join(OUT, f"{sid}.html"), "w").write(page(name, f'<h2 style="margin-bottom:14px">{name} – 5 Varianten (Grundstil {s[0]})</h2><div class="board">{cells}</div>'))
    # Grundstile: Heute v2 in jedem Stil + Co–Star
    cells = f'<div><div class="ph" style="{css(COSTAR)}">{s1(1)}</div><div class="cap"><b>Co–Star</b>{COSTAR[11]} (Vergleich)</div></div>'
    for k, st in STILE.items():
        cells += f'<div><div class="ph" style="{css(st)}">{s1(2)}</div><div class="cap"><b>{st[0]}</b>Akzent {st[6]} · {st[11]}</div></div>'
    open(os.path.join(OUT, "stile.html"), "w").write(page("Grundstile", f'<h2 style="margin-bottom:14px">Grundstile (Bildschirm Heute)</h2><div class="board">{cells}</div>'))
    # Horoskop in allen Stilen (zweiter Blick)
    cells = "".join(f'<div><div class="ph" style="{css(st)}">{s2(2)}</div><div class="cap"><b>{st[0]}</b></div></div>' for st in STILE.values())
    open(os.path.join(OUT, "stile-horoskop.html"), "w").write(page("Grundstile Horoskop", f'<div class="board">{cells}</div>'))

if __name__ == "__main__":
    build()
