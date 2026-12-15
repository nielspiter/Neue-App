#!/usr/bin/env python3
"""Etikami (Wiederwert) – Entwürfe v2 nach koordination/DESIGN_STANDARD.md (15.12.2026).

Aufbau je Bildschirm = Sieger der Runden 1+2 (abstimmung.md): Start = Arbeitsliste (Astra 1-a),
Fotos = Fotokiste (unser E), Inserate = Prüfliste (Astra 3-a), Inserat = Prüfblatt (Astra 4-a + Börsen-Reiter),
Veröffentlichen = Übergabe (Astra 5-b, ehrlich), Profil = Verbindungen (Astra 6-a).
Drei Grundstile, alle hell (Weiß/#F6F7F9), Inter als Stellvertreter für SF Pro, ein Pillen-Hauptknopf.
Erzeugt html/<stil>-<bildschirm>.html; Bilder mit render_v2.py.
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "html")

STYLES = {
    # A: Blattgrün, weiße Karten auf kühlem Grau, Markenzeichen Stufenleiste (Fotos · Text · Preis · online)
    "a": dict(name="Stufen", accent="#1A7F37", tint="#E8F3EB", accent_text="#1A7F37", bg="#F6F7F9", surface="#FFFFFF",
              cards=True, button="accent", hero="card", mark="steps"),
    # B: Orchidee, reines Weiß, Haarlinien statt Karten, große leichte Preiszahlen
    "b": dict(name="Haarlinie", accent="#B5179E", tint="#F8E6F4", accent_text="#A3168F", bg="#FFFFFF", surface="#FFFFFF",
              cards=False, button="accent", hero="tint", mark="ring"),
    # C: Blattgrün als Tönungsfläche oben (wie Cal AI), schwarzer Hauptknopf, Grün nur für „bereit/online“
    "c": dict(name="Tönung", accent="#1A7F37", tint="#E8F3EB", accent_text="#1A7F37", bg="#FFFFFF", surface="#F6F7F9",
              cards=True, button="black", hero="tint", mark="dots"),
}

WARN = "#B4530A"
INK = "#111318"
GREY = "#6B7280"
LINE = "#ECEDF0"

ITEMS = [
    dict(t="Kinderfahrrad 16 Zoll", p=60, st=[1, 1, 1, 0], note="PLZ fehlt", m="2 Börsen", warn=True),
    dict(t="Lego Feuerwehr", p=25, st=[1, 1, 0, 0], note="Versand fehlt", m="2 Börsen", warn=True),
    dict(t="Winterjacke Gr. 40", p=18, st=[1, 1, 1, 1], note="bereit", m="1 Börse", warn=False),
]


def logo(s, size=26):
    return f'''<svg width="{size}" height="{size}" viewBox="0 0 1024 1024"><rect width="1024" height="1024" rx="230" fill="{s['accent']}"/>
<g transform="rotate(-10 512 512)"><path fill="#fff" fill-rule="evenodd" d="M365 246H827Q851 246 851 270V344Q851 368 827 368H520V451H761Q785 451 785 475V549Q785 573 761 573H520V656H827Q851 656 851 680V754Q851 778 827 778H365Q341 778 324 761L151 588Q134 571 134 547V477Q134 453 151 436L324 263Q341 246 365 246ZM380 512A66 66 0 1 0 248 512A66 66 0 1 0 380 512Z"/></g></svg>'''


def css(s):
    btn_bg = s["accent"] if s["button"] == "accent" else INK
    card = (f"background:{s['surface']};border-radius:20px;box-shadow:0 4px 16px rgba(0,0,0,.05);"
            if s["cards"] else f"background:transparent;border-top:1px solid {LINE};border-radius:0;")
    return f"""
*{{box-sizing:border-box;margin:0;padding:0}}
body{{width:390px;height:844px;overflow:hidden;background:{s['bg']};color:{INK};
 font-family:-apple-system,'SF Pro Text',Inter,system-ui,sans-serif;font-size:16px;line-height:1.35;-webkit-font-smoothing:antialiased}}
.status{{height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 24px;font-weight:600;font-size:15px}}
.wrap{{padding:0 20px}}
.top{{display:flex;justify-content:space-between;align-items:center;height:44px}}
.brand{{display:flex;align-items:center;gap:8px;font-weight:700;font-size:20px;letter-spacing:-.3px}}
.link{{color:{s['accent_text']};font-weight:600;font-size:15px}}
h1{{font-size:28px;font-weight:700;letter-spacing:-.5px;line-height:1.15}}
h2{{font-size:20px;font-weight:650;letter-spacing:-.3px}}
.sub{{color:{GREY};font-size:15px}}
.num{{font-family:'SF Pro Rounded',Inter,system-ui;font-weight:300;letter-spacing:-1px;font-variant-numeric:tabular-nums}}
.card{{{card}padding:16px}}
.gap{{height:12px}} .gap2{{height:20px}} .gap3{{height:28px}}
.pill{{display:flex;justify-content:center;align-items:center;height:54px;border-radius:27px;background:{btn_bg};color:#fff;font-weight:600;font-size:17px}}
.pill.small{{display:inline-flex;height:40px;padding:0 18px;border-radius:20px;font-size:15px}}
.ghost{{display:flex;justify-content:center;align-items:center;height:50px;color:{s['accent_text']};font-weight:600;font-size:16px}}
.row{{display:flex;justify-content:space-between;align-items:center;padding:13px 0;border-bottom:1px solid {LINE}}}
.row:last-child{{border-bottom:none}}
.warn{{color:{WARN}}} .ok{{color:{s['accent_text']}}}
.tint{{background:{s['tint']};border-radius:20px;padding:18px}}
.chip{{display:inline-flex;align-items:center;height:28px;padding:0 12px;border-radius:14px;background:{s['tint']};color:{s['accent_text']};font-weight:600;font-size:13px}}
.tabbar{{position:absolute;left:0;right:0;bottom:0;height:84px;background:rgba(255,255,255,.96);border-top:1px solid {LINE};display:flex;justify-content:space-around;padding-top:10px;font-size:11px;color:{GREY}}}
.tab{{display:flex;flex-direction:column;align-items:center;gap:4px}} .tab.on{{color:{s['accent_text']};font-weight:600}}
.tab i{{display:block;width:24px;height:24px;border-radius:7px;border:2px solid currentColor}}
.bar{{display:flex;gap:4px}} .bar span{{flex:1;height:4px;border-radius:2px;background:{LINE}}} .bar span.f{{background:{s['accent']}}}
.dots{{display:flex;gap:5px}} .dots span{{width:7px;height:7px;border-radius:4px;background:{LINE}}} .dots span.f{{background:{s['accent']}}}
.photo{{background:linear-gradient(135deg,#E5E7EB,#D9DCE1);border-radius:14px}}
.check{{width:24px;height:24px;border-radius:12px;border:1.5px solid #C9CCD3;display:flex;align-items:center;justify-content:center;color:#fff;font-size:14px;font-weight:700}}
.check.on{{background:{s['accent']};border-color:{s['accent']}}}
.field{{height:48px;border-radius:14px;background:{'#fff' if s['bg']!='#FFFFFF' else '#F6F7F9'};border:1px solid {LINE};display:flex;align-items:center;padding:0 14px;color:#9CA3AF}}
.seg{{display:flex;background:#EEF0F3;border-radius:12px;padding:3px}} .seg div{{flex:1;text-align:center;padding:8px 0;font-size:14px;font-weight:600;color:{GREY};border-radius:10px}}
.seg div.on{{background:#fff;color:{INK};box-shadow:0 1px 4px rgba(0,0,0,.08)}}
.step{{width:28px;height:28px;border-radius:14px;display:flex;align-items:center;justify-content:center;font-weight:700;font-size:14px}}
.note{{font-size:13px;color:{GREY}}}
"""


def progress(s, st):
    if s["mark"] == "steps":
        return '<div class="bar" style="width:120px">' + "".join(f'<span class="{"f" if x else ""}"></span>' for x in st) + "</div>"
    if s["mark"] == "dots":
        return '<div class="dots">' + "".join(f'<span class="{"f" if x else ""}"></span>' for x in st) + "</div>"
    # ring: kleiner Fortschrittsring
    n = sum(st)
    c = 2 * 3.1416 * 9
    return (f'<svg width="24" height="24" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9" fill="none" stroke="{LINE}" stroke-width="3"/>'
            f'<circle cx="12" cy="12" r="9" fill="none" stroke="{s["accent"]}" stroke-width="3" stroke-linecap="round" '
            f'stroke-dasharray="{c*n/4:.1f} {c:.1f}" transform="rotate(-90 12 12)"/></svg>')


def tabbar(s, on):
    ic = ['<path d="M4 8h16M4 12h16M4 16h16" />', '<rect x="5" y="4" width="14" height="16" rx="3"/><path d="M9 9h6M9 13h6"/>',
          '<circle cx="12" cy="9" r="3.5"/><path d="M5 19c1.5-3 4-4.5 7-4.5s5.5 1.5 7 4.5"/>']
    tabs = [("Stapel", 0), ("Inserate", 1), ("Profil", 2)]
    return '<div class="tabbar">' + "".join(
        f'<div class="tab {"on" if i == on else ""}"><svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round">{ic[i]}</svg>{n}</div>' for n, i in tabs) + "</div>"


def page(s, body):
    return f"""<!doctype html><html lang="de"><head><meta charset="utf-8"><title>Etikami Entwurf</title>
<style>{css(s)}</style></head><body style="position:relative">
<div class="status"><span>9:41</span><span>●●● ▮</span></div>{body}</body></html>"""


def start(s):
    hero_open = '<div class="card">' if s["hero"] == "card" else '<div class="tint">'
    rows = ""
    for it in ITEMS:
        rows += f"""<div class="row"><div><div style="font-weight:600">{it['t']}</div>
<div style="font-size:14px;margin-top:3px"><span class="{'warn' if it['warn'] else 'ok'}">{it['note']}</span><span class="sub"> · {it['m']}</span></div></div>
<div style="display:flex;flex-direction:column;align-items:flex-end;gap:6px"><span class="num" style="font-size:20px;font-weight:400">{it['p']} €</span>{progress(s, it['st'])}</div></div>"""
    list_open = '<div class="card" style="padding:4px 16px">' if s["cards"] else '<div>'
    return page(s, f"""<div class="wrap">
<div class="top"><div class="brand">{logo(s)}Etikami</div><span class="link">Profil</span></div>
<div class="gap"></div>
{hero_open}<div class="sub" style="font-size:14px">Stapel Flur · als Nächstes</div>
<div style="font-size:24px;font-weight:700;letter-spacing:-.4px;margin-top:4px">2 Angaben fehlen</div>
<div style="margin-top:6px">Kinderfahrrad 16 Zoll: Kleinanzeigen braucht die PLZ.</div>
<div style="margin-top:14px"><span class="pill small">PLZ ergänzen</span></div></div>
<div class="gap"></div>
<div class="pill">Teil fotografieren</div>
<div class="gap2"></div>
<div style="display:flex;justify-content:space-between;align-items:baseline"><h2>3 Teile im Stapel</h2><span class="link">5 Inserate</span></div>
<div class="note" style="margin:2px 0 6px">Beträge sind Preisvorschläge, keine Einnahmen.</div>
{list_open}{rows}</div>
<div class="gap"></div>
<div style="display:flex;justify-content:space-between" class="sub"><span>2 verkauft</span><span><span class="num" style="color:{INK};font-weight:400">83 €</span> eingenommen</span></div>
</div>{tabbar(s, 0)}""")


def fotos(s):
    markets = [("Kleinanzeigen", "Festpreis oder VB, Abholung", True), ("eBay", "Sofort-Kaufen, Versand", True),
               ("Vinted", "nur Versand", False), ("willhaben", "Abholung Wien", False)]
    rows = "".join(f"""<div class="row"><div style="display:flex;gap:12px;align-items:center"><div class="check {'on' if on else ''}">{'✓' if on else ''}</div>
<div><div style="font-weight:600">{n}</div><div class="note">{d}</div></div></div></div>""" for n, d, on in markets)
    list_open = '<div class="card" style="padding:2px 16px">' if s["cards"] else '<div>'
    return page(s, f"""<div class="wrap">
<div class="top"><span class="link">Abbrechen</span><span class="sub">Teil 1 von 2</span></div>
<h1>Kinderfahrrad 16 Zoll</h1>
<div class="gap"></div>
<div style="display:grid;grid-template-columns:2fr 1fr 1fr;grid-template-rows:84px 84px;gap:8px">
<div class="photo" style="grid-row:span 2"></div><div class="photo"></div><div class="photo"></div><div class="photo"></div>
<div style="border-radius:14px;border:1.5px dashed #C9CCD3;display:flex;align-items:center;justify-content:center;color:{s['accent_text']};font-weight:600;font-size:14px">+ Foto</div></div>
<div class="note" style="margin-top:8px">5 von 8 Fotos · Tipp: ein Foto vom Typenschild hilft beim Preis.</div>
<div class="gap2"></div>
<h2>Auf welche Börsen?</h2><div class="gap"></div>
{list_open}{rows}</div>
<div style="position:absolute;left:20px;right:20px;bottom:30px"><div class="pill">2 Inserate erstellen</div><div class="ghost">Noch ein Teil fotografieren</div></div>
</div>""")


def inserate(s):
    groups = [("Kinderfahrrad 16 Zoll", 60, [("Kleinanzeigen", "PLZ ergänzen", True), ("eBay", "bereit", False)]),
              ("Lego Feuerwehr", 25, [("Kleinanzeigen", "bereit", False), ("eBay", "Versand ergänzen", True)]),
              ("Winterjacke Gr. 40", 18, [("Vinted", "bereit", False)])]
    g = ""
    for t, p, ms in groups:
        inner = "".join(f'<div class="row" style="padding:10px 0"><span>{m}</span><span class="{"warn" if w else "ok"}" style="font-weight:600;font-size:15px">{x}</span></div>' for m, x, w in ms)
        box = 'class="card"' if s["cards"] else 'style="border-top:1px solid #ECEDF0;padding:14px 0"'
        g += f"""<div {box}><div style="display:flex;justify-content:space-between"><b style="font-weight:650">{t}</b><span class="num" style="font-size:18px;font-weight:400">{p} €</span></div>{inner}</div><div class="gap"></div>"""
    return page(s, f"""<div class="wrap">
<div class="top"><span class="sub">Stapel Flur</span><span class="link">Suchen</span></div>
<h1>5 Inserate für 3 Teile</h1>
<div style="margin-top:6px;font-weight:600;font-size:15px"><span class="warn">2 unvollständig</span><span class="sub"> · </span><span class="ok">3 bereit</span></div>
<div class="gap"></div>
<div class="seg"><div class="on">Alle</div><div>Fehlt etwas</div><div>Bereit</div></div>
<div class="gap"></div>{g}
<div class="note">Beträge sind Preisvorschläge, keine Verkaufserlöse.</div>
<div class="gap"></div><div class="pill">3 bereite Inserate veröffentlichen</div>
</div>{tabbar(s, 1)}""")


def inserat(s):
    rows = "".join(f'<div class="row"><span class="sub">{a}</span><span style="font-weight:600;text-align:right">{b}</span></div>' for a, b in [
        ("Titel", "Kinderfahrrad 16 Zoll"), ("Kategorie", "Kinderfahrräder"), ("Zustand", "Gut"), ("Versand", "Nur Abholung")])
    list_open = '<div class="card" style="padding:2px 16px">' if s["cards"] else '<div>'
    return page(s, f"""<div class="wrap">
<div class="top"><span class="link">‹ Inserate</span><span class="link">2 Fotos</span></div>
<h1>Kinderfahrrad 16 Zoll</h1><div class="gap"></div>
<div class="seg"><div class="on">Kleinanzeigen</div><div>eBay</div></div>
<div class="gap"></div>
<div class="{'card' if s['hero']=='card' else 'tint'}" style="{'border:1px solid #F3D9C4' if s['hero']=='card' else ''}">
<div class="warn" style="font-weight:650">Eine Pflichtangabe fehlt</div>
<div style="margin:4px 0 10px">PLZ für die Abholung</div>
<div style="display:flex;gap:8px"><div class="field" style="flex:1">PLZ eingeben</div><span class="pill small" style="height:48px;border-radius:24px">Übernehmen</span></div></div>
<div class="gap2"></div>
<div class="sub" style="font-size:14px">Preisvorschlag</div>
<div style="display:flex;align-items:baseline;gap:10px"><span class="num" style="font-size:52px">60 €</span><span class="sub">VB · Spanne 45–70 €</span></div>
<div class="note" style="margin-top:2px">Gebrauchtes 16-Zoll-Rad in gutem Zustand. Marke und Alter unbekannt. <span class="link" style="font-size:13px">Ändern</span></div>
<div class="gap2"></div>
<div style="display:flex;justify-content:space-between;align-items:baseline"><h2>Angaben</h2><span class="link">Bearbeiten</span></div><div class="gap"></div>
{list_open}{rows}</div>
</div>""")


def veroeffentlichen(s):
    return page(s, f"""<div class="wrap">
<div class="top"><span class="link">‹ Inserate</span><span class="sub">2 Börsen</span></div>
<h1>Kinderfahrrad 16 Zoll</h1><div class="sub" style="margin-top:4px">Veröffentlichen · Preisvorschlag 60 €</div>
<div class="gap2"></div>
<div class="{'card' if s['cards'] else ''}" style="display:flex;gap:12px;align-items:flex-start">
<div class="step" style="background:{s['tint']};color:{s['accent_text']}">✓</div>
<div style="flex:1"><div style="display:flex;justify-content:space-between"><b style="font-weight:650">eBay</b><span class="ok" style="font-weight:600">online</span></div>
<div class="sub" style="font-size:14px">Von eBay bestätigt.</div><div class="link" style="margin-top:6px">Inserat ansehen</div></div></div>
<div class="gap"></div>
<div class="{'card' if s['cards'] else ''}" style="{'' if s['cards'] else 'border-top:1px solid #ECEDF0;padding-top:16px'}">
<div style="display:flex;gap:12px;align-items:flex-start"><div class="step" style="background:{INK};color:#fff">2</div>
<div style="flex:1"><div style="display:flex;justify-content:space-between"><b style="font-weight:650">Kleinanzeigen</b><span class="warn" style="font-weight:600;font-size:14px">noch nicht online</span></div>
<div class="sub" style="font-size:14px;margin-top:2px">Öffne Kleinanzeigen, prüfe die Angaben und schicke das Inserat dort selbst ab.</div></div></div>
<div class="gap"></div>
<div style="background:{s['bg'] if s['cards'] else '#F6F7F9'};border-radius:16px;padding:4px 14px">
<div class="row"><span>Titel und Text</span><span class="link">Kopieren</span></div>
<div class="row"><span>2 Fotos</span><span class="link">In Fotos sichern</span></div></div>
<div class="gap"></div><div class="pill">Kleinanzeigen öffnen</div>
<div class="note" style="text-align:center;margin-top:8px">Das Öffnen veröffentlicht noch nichts.</div></div>
<div class="gap2"></div>
<div style="display:flex;justify-content:space-between;align-items:center"><div><b style="font-weight:650">Schon abgeschickt?</b><div class="note">Erst bestätigen, wenn es online ist.</div></div><span class="link" style="white-space:nowrap">Als online markieren</span></div>
</div>""")


def profil(s):
    def block(title, inner):
        if s["cards"]:
            return f'<div class="sub" style="font-size:14px;margin:0 0 6px 4px">{title}</div><div class="card" style="padding:2px 16px">{inner}</div><div class="gap2"></div>'
        return f'<h2 style="font-size:17px">{title}</h2>{inner}<div class="gap2"></div>'
    ebay = f'<div class="row"><div><div style="font-weight:600">eBay</div><div class="ok" style="font-size:14px">Verbindung aktiv</div></div><span class="link">Verwalten</span></div><div class="note" style="padding:0 0 12px">Du meldest dich bei eBay an. Etikami sieht dein Passwort nie.</div>'
    hand = '<div class="row"><div><div style="font-weight:600">Kleinanzeigen, Vinted, willhaben</div><div class="note">Ohne Kontoverbindung: du schickst selbst ab.</div></div></div>'
    pref = "".join(f'<div class="row"><span>{a}</span><span class="sub">{b} ›</span></div>' for a, b in [("Land", "Deutschland"), ("Sprache", "Deutsch"), ("Versand", "je Teil fragen"), ("Abo", "Testphase, noch 5 Tage")])
    return page(s, f"""<div class="wrap">
<div class="top"><span></span><span></span></div>
<h1>Profil</h1><div class="sub" style="margin-top:4px">Börsen, Sprache und Vorgaben für neue Inserate.</div>
<div class="gap2"></div>
{block('Direkt verbunden', ebay)}{block('Übergabe an die Börse', hand)}{block('Vorgaben', pref)}
<div class="note" style="text-align:center">Fotos und Inserate bleiben auf diesem iPhone.</div>
</div>{tabbar(s, 2)}""")


SCREENS = [("1-start", start), ("2-fotos", fotos), ("3-inserate", inserate), ("4-inserat", inserat),
           ("5-veroeffentlichen", veroeffentlichen), ("6-profil", profil)]

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for key, s in STYLES.items():
        for name, fn in SCREENS:
            with open(os.path.join(OUT, f"{key}-{name}.html"), "w", encoding="utf-8") as f:
                f.write(fn(s))
    print("ok", len(STYLES) * len(SCREENS))
