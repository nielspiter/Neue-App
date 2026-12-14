#!/usr/bin/env python3
"""Entwürfe v3 nach koordination/DESIGN_STANDARD.md (23:25): 3 Claude-Grundstile × 6 Bildschirme (Platz-1-Aufbau aus
der Astra-Einigung, entwuerfe/abstimmung.md). Erzeugt html/<stil>-<bildschirm>.html und ruft render.js → png/.
Aufruf: python3 gen.py  (danach python3 pruefung.py für die automatische Prüfung §4)."""
import json, os, subprocess, base64

H = os.path.dirname(os.path.abspath(__file__))
FOTO = os.path.normpath(f"{H}/../../Resources/DemoPhotos")

STILE = {
    "galerie": dict(name="Galerie", akzent="#111114", toenung="#F1F1F3", grund="#F6F7F9", karte="#FFFFFF",
                    schrift="Inter", zahl="Inter", zahl_gewicht=300,
                    fonts="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap",
                    idee="Auktionskatalog in Schwarz-Weiß: das Foto des Stücks ist die einzige Farbe, alles andere tritt zurück.",
                    marken="Losnummer je Stück wie im Auktionskatalog · Objekte auf Studio-Grau · Wert-Lineal mit Standpreis-Strich"),
    "kobalt": dict(name="Kobalt", akzent="#2547F4", toenung="#ECF0FE", grund="#FFFFFF", karte="#F6F7F9",
                   schrift="Manrope", zahl="Manrope", zahl_gewicht=400,
                   fonts="https://fonts.googleapis.com/css2?family=Manrope:wght@300;400;500;600;700&display=swap",
                   idee="Gutachter-Werkzeug: kühles Kobaltblau wie Tinte eines Prüfstifts, hellgraue Flächen auf Weiß.",
                   marken="Sicherheits-Balken in Kobalt · Wert-Lineal in Kobalt"),
    "auktionslicht": dict(name="Auktionslicht", akzent="#E5470F", toenung="#FFF0EA", grund="#FAFAFB", karte="#FFFFFF",
                          schrift="Onest", zahl="Inter", zahl_gewicht=300,
                          fonts="https://fonts.googleapis.com/css2?family=Onest:wght@300;400;500;600;700&family=Inter:wght@300;400;600&display=swap",
                          idee="Der Moment des Zuschlags: Orange nur für das Wichtigste (Knopf, Standpreis), sonst ruhiges Weiß.",
                          marken="Orange nur für Aufnahme und Wertband · Losnummer · Studio-Grau"),
}

def foto(name, spiegeln=False):
    from PIL import Image, ImageOps
    import io
    im = Image.open(f"{FOTO}/{name}").convert("RGB"); im.thumbnail((520, 520))
    if spiegeln: im = ImageOps.mirror(im)
    b = io.BytesIO(); im.save(b, "JPEG", quality=80)
    return "data:image/jpeg;base64," + base64.b64encode(b.getvalue()).decode()

VASE, UHR, STUHL = foto("demo-vase.jpg"), foto("demo-uhr.jpg"), foto("demo-stuhl.jpg")
UHR2 = foto("demo-uhr.jpg", True)

# feine Linien-Symbole, einheitlich 1.6
ICON = {
    "kamera": '<path d="M4 8h3l2-2.5h6L17 8h3v11H4z"/><circle cx="12" cy="13" r="3.6"/>',
    "start": '<path d="M4 11l8-6 8 6v8H4z"/><path d="M10 19v-5h4v5"/>',
    "fragen": '<path d="M5 5h14v10H10l-4 4v-4H5z"/>',
    "sammlung": '<rect x="4" y="4" width="7" height="7" rx="2"/><rect x="13" y="4" width="7" height="7" rx="2"/><rect x="4" y="13" width="7" height="7" rx="2"/><rect x="13" y="13" width="7" height="7" rx="2"/>',
    "profil": '<circle cx="12" cy="9" r="3.6"/><path d="M5 20c1.2-3.6 4-5 7-5s5.8 1.4 7 5"/>',
    "etikett": '<path d="M4 12V5h7l9 9-7 7z"/><circle cx="8" cy="8.5" r="1.2"/>',
    "lupe": '<circle cx="11" cy="11" r="6"/><path d="M16 16l4 4"/>',
    "pruef": '<path d="M5 12l4 4 10-10"/>',
    "stempel": '<circle cx="12" cy="12" r="7"/><path d="M9 12h6M12 9v6"/>',
    "zustand": '<path d="M12 4l7 3v5c0 4-3 7-7 8-4-1-7-4-7-8V7z"/>',
    "pfeil": '<path d="M9 6l6 6-6 6"/>',
    "runter": '<path d="M6 9l6 6 6-6"/>',
    "plus": '<path d="M12 5v14M5 12h14"/>',
    "senden": '<path d="M5 12h13M13 6l6 6-6 6"/>',
    "blitz": '<path d="M13 3L6 13h5l-1 8 7-10h-5z"/>',
    "sprache": '<circle cx="12" cy="12" r="8"/><path d="M4 12h16M12 4c2.5 2.5 2.5 13.5 0 16M12 4c-2.5 2.5-2.5 13.5 0 16"/>',
    "wolke": '<path d="M7 18h10a4 4 0 0 0 0-8 5 5 0 0 0-9.6-1.4A4 4 0 0 0 7 18z"/>',
    "hilfe": '<circle cx="12" cy="12" r="8"/><path d="M9.8 9.6a2.3 2.3 0 1 1 3 2.2c-.6.3-.8.7-.8 1.4M12 16.2v.1"/>',
    "schloss": '<rect x="5" y="10" width="14" height="10" rx="2.5"/><path d="M8 10V7.5a4 4 0 0 1 8 0V10"/>',
    "waehrung": '<path d="M17 7a6 6 0 1 0 0 10M5 10.5h8M5 13.5h8"/>',
    "suche": '<circle cx="11" cy="11" r="6"/><path d="M16 16l3.5 3.5"/>',
    "zurueck": '<path d="M15 6l-6 6 6 6"/>',
    "teilen": '<path d="M12 4v11M8 8l4-4 4 4M5 13v6h14v-6"/>',
}

def ic(n, s=22, c="currentColor", w=1.6):
    return (f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="{w}" '
            f'stroke-linecap="round" stroke-linejoin="round">{ICON[n]}</svg>')

CSS = """
*{box-sizing:border-box}html,body{margin:0}
body{width:390px;height:844px;overflow:hidden;background:var(--grund);color:#111114;font-family:var(--schrift),system-ui,sans-serif;
 font-size:16px;line-height:1.4;-webkit-font-smoothing:antialiased;position:relative}
.sb{height:47px;display:flex;justify-content:space-between;align-items:flex-end;padding:0 30px 6px;font-weight:600;font-size:15px}
.wrap{padding:8px 20px 0}
h1{font-size:32px;font-weight:650;letter-spacing:-.025em;margin:8px 0 2px}
.sub{color:#555A63;font-size:15px}
.karte{background:var(--karte);border-radius:20px;border:1px solid #ECEDF0}
.zahl{font-family:var(--zahl);font-weight:var(--zg);letter-spacing:-.035em}
.knopf{display:flex;align-items:center;justify-content:center;gap:10px;height:56px;border-radius:999px;background:var(--akzent);color:#fff;font-weight:600;font-size:17px}
.knopf2{display:flex;align-items:center;justify-content:center;gap:8px;height:52px;border-radius:999px;border:1.5px solid #D9DCE1;color:#111114;font-weight:600;background:#fff}
.pille{display:inline-flex;align-items:center;height:34px;padding:0 14px;border-radius:999px;background:#111114;color:#fff;font-size:14px;font-weight:600;white-space:nowrap}
.pille.aus{background:transparent;border:1px solid #D9DCE1;color:#2B2F36;font-weight:500}
.klein{font-size:14px;color:#4B5058}
.zeile{display:flex;align-items:center;gap:12px}
.trenn{height:1px;background:#ECEDF0}
.foto{background-size:cover;background-position:center;border-radius:14px}
.studio{background:#ECEEF1;border-radius:18px;display:flex;align-items:center;justify-content:center;overflow:hidden}
.leiste{position:absolute;left:0;right:0;bottom:0;height:86px;background:#fff;border-top:1px solid #ECEDF0;
 display:flex;justify-content:space-around;align-items:flex-start;padding-top:9px;color:#6B7079;font-size:11.5px;font-weight:550}
.leiste div{display:flex;flex-direction:column;align-items:center;gap:3px;width:64px}
.leiste .an{color:#111114}
.leiste .kam span.k{width:34px;height:34px;border-radius:999px;border:2px solid var(--akzent);box-shadow:inset 0 0 0 3px #fff;background:var(--akzent);color:#fff;display:flex;align-items:center;justify-content:center}
.sicher{display:inline-flex;gap:3px;vertical-align:middle;margin-right:6px}.sicher i{width:14px;height:5px;border-radius:3px;background:var(--akzent)}.sicher i.l{background:#D9DCE1}
.los{display:inline-block;align-self:flex-start;font-family:var(--zahl);font-weight:600;letter-spacing:.02em;font-size:13px;color:#111114;border:1px solid #D9DCE1;border-radius:6px;padding:1px 7px}
"""

LOGO = ('<svg width="22" height="22" viewBox="190 170 660 680"><path fill="currentColor" d="M214 196H750V330H354V694H750V828H214Z"/>'
        '<path fill="currentColor" d="M354 434H538L608 518L678 434H832V590H354Z"/></svg>')

def marke():
    return f'<span class="zeile" style="gap:8px;font-weight:700;font-size:18px;letter-spacing:-.02em">{LOGO}Estimaro</span>'

def leiste(aktiv):
    t = [("start", "Start"), ("fragen", "Fragen"), ("kamera", "Foto"), ("sammlung", "Sammlung"), ("profil", "Profil")]
    h = ""
    for k, n in t:
        if k == "kamera":
            h += f'<div class="kam"><span class="k">{ic("kamera", 16, "#fff")}</span><span style="color:#111114">{n}</span></div>'
        else:
            h += f'<div class="{"an" if k == aktiv else ""}">{ic(k, 24, w=1.8 if k == aktiv else 1.6)}<span>{n}</span></div>'
    return f'<div class="leiste">{h}</div>'

SB = '<div class="sb"><span>9:41</span><span style="letter-spacing:2px">▴ ◼</span></div>'

def sicher(n):
    return '<span class="sicher">' + "".join(f'<i class="{"" if i < n else "l"}"></i>' for i in range(3)) + "</span>"

def objekt(f, h, pos="center"):
    if f == "UHRZ":
        return f'<div class="studio" style="height:{h}px"><div style="width:100%;height:100%;background:url({UHR2}) 62% 30%/300%"></div></div>'
    return f'<div class="studio" style="height:{h}px"><div style="width:100%;height:100%;background:url({f}) {pos}/cover"></div></div>'

def lineal(sid, w=350):
    x = lambda v: 10 + (w - 20) * v / 200
    ticks = "".join(f'<text x="{x(v)}" y="50" font-size="13" fill="#555A63" text-anchor="middle">{v} €</text>' for v in (0, 100, 200))
    band = f'<rect x="{x(80)}" y="18" width="{x(140) - x(80)}" height="10" rx="5" fill="var(--akzent)"/>'
    base = f'<line x1="10" y1="23" x2="{w - 10}" y2="23" stroke="#E3E5E9" stroke-width="4" stroke-linecap="round"/>'
    sx = x(60)
    mark = (f'<line x1="{sx}" y1="10" x2="{sx}" y2="36" stroke="#111114" stroke-width="2"/>'
            f'<text x="{sx}" y="2" font-size="13" fill="#111114" text-anchor="middle" font-weight="600">60 €</text>')
    return f'<svg width="{w}" height="56" viewBox="0 -12 {w} 68" style="overflow:visible">{base}{band}{ticks}{mark}</svg>'

def start(sid):
    zeilen = [("lupe", "Original oder Nachbau?", "Merkmale selbst prüfen"), ("stempel", "Marken und Stempel", "Bodenmarken nachschlagen"),
              ("etikett", "Flohmarkt-Urteil", "Lohnt sich der Standpreis?")]
    z = "".join(f'<div class="zeile" style="padding:13px 0"><span style="color:#111114">{ic(i, 22)}</span><div style="flex:1"><div style="font-weight:600">{t}</div><div class="klein">{u}</div></div><span style="color:#9A9FA8">{ic("pfeil", 18)}</span></div>{"" if k == 2 else "<div class=trenn style=margin-left:34px></div>"}'
                for k, (i, t, u) in enumerate(zeilen))
    return f"""{SB}<div class="wrap">
<div class="zeile" style="justify-content:space-between">{marke()}<span class="klein">3 gratis</span></div>
<h1 style="font-size:34px;margin-top:20px;line-height:1.1">Was hast du<br>gefunden?</h1>
<div class="knopf" style="margin-top:18px">{ic("kamera", 22, "#fff")} Stück fotografieren</div>
<div class="zeile" style="justify-content:space-between;margin:24px 0 10px"><span style="font-weight:650;font-size:17px">Zuletzt geschätzt</span><span class="klein">Alle 12</span></div>
<div class="zeile" style="gap:14px;align-items:stretch">
 <div style="width:150px">{objekt(VASE, 168)}</div>
 <div style="flex:1;display:flex;flex-direction:column;justify-content:center">
  <div class="los klein" style="color:#111114">Los 0042</div>
  <div style="font-weight:600;font-size:17px;line-height:1.25;margin-top:4px">Deckelvase, Porzellan</div>
  <div class="klein">um 1870–1900</div>
  <div class="zahl" style="font-size:30px;margin-top:8px;line-height:1">80–140 €</div>
  <div style="margin-top:6px;font-size:15px">{sicher(2)}mittel sicher</div></div></div>
<div style="margin-top:14px">{z}</div>
</div>{leiste("start")}"""

def aufnahme(sid):
    schritte = [("Vorn", True), ("Boden", False), ("Detail", False), ("Rückseite", False)]
    mini = "".join(f'<div style="flex:1;text-align:center"><div style="height:52px;border-radius:12px;{"background:url(" + VASE + ") center/cover;outline:2px solid var(--akzent);outline-offset:2px" if a else "border:1.5px dashed #C9CDD3"}"></div><div class="klein" style="margin-top:6px;{"color:#111114;font-weight:600" if a else ""}">{n}</div></div>' for n, a in schritte)
    return f"""{SB}<div class="wrap" style="padding-bottom:0">
<div class="zeile" style="justify-content:space-between"><span>{ic("zurueck", 24)}</span><span style="font-weight:600">Foto 1 von 4</span><span>{ic("blitz", 22)}</span></div>
<div style="margin-top:14px;font-size:24px;font-weight:650;letter-spacing:-.015em">Ganzes Stück von vorn</div>
<div class="sub">Gerader Blick, ruhiger Hintergrund, kein Gegenlicht.</div></div>
<div style="position:relative;margin:14px 20px 0;height:410px;border-radius:24px;overflow:hidden;background:url({VASE}) center/cover">
 <div style="position:absolute;left:50%;bottom:16px;transform:translateX(-50%);background:#fff;color:#111114;border-radius:999px;padding:8px 14px;font-size:14px;font-weight:600;white-space:nowrap">Stück ganz im Bild</div></div>
<div class="wrap" style="margin-top:14px"><div style="display:flex;gap:10px">{mini}</div>
 <div class="zeile" style="justify-content:center;margin-top:14px;gap:28px">
  <div style="width:78px;height:78px;border-radius:999px;border:4px solid #111114;display:flex;align-items:center;justify-content:center"><div style="width:62px;height:62px;border-radius:999px;background:var(--akzent)"></div></div></div>
 <div class="klein" style="text-align:center;margin-top:8px">Fotos 2–4 sind freiwillig · <b style="color:#111114">Mit 1 Foto auswerten</b></div></div>"""

def ergebnis(sid):
    abschn = "".join(f'<div class="zeile" style="justify-content:space-between;padding:14px 2px"><span style="font-weight:600">{t}</span><span style="color:#6B7079">{ic("runter", 20)}</span></div>{"" if i == 2 else "<div class=trenn></div>"}'
                     for i, t in enumerate(["Woran erkannt?", "Alter und Herkunft", "Pflege und Verkauf"]))
    return f"""{SB}<div class="wrap" style="padding-top:0">
<div class="zeile" style="justify-content:space-between;height:36px"><span>{ic("zurueck", 24)}</span><span class="los klein" style="color:#111114">Los 0042</span><span>{ic("teilen", 22)}</span></div>
<div class="zeile" style="gap:14px;margin-top:8px;align-items:flex-start">
 <div style="width:112px">{objekt(VASE, 132)}</div>
 <div style="flex:1"><div style="font-size:20px;font-weight:650;letter-spacing:-.015em;line-height:1.2">Deckelvase im Louis-seize-Stil</div>
 <div class="klein" style="margin-top:4px">Porzellan mit Goldmalerei<br>um 1870–1900</div></div></div>
<div class="zahl" style="font-size:54px;line-height:1.05;margin-top:12px">80–140 €</div>
<div style="margin-top:4px;font-size:15px;color:#2B2F36">Geschätzter Privatverkauf</div>
<div style="margin-top:2px;font-size:15px">{sicher(2)}Sicherheit mittel</div>
<div class="klein" style="margin-top:4px">Schätzung aus 1 Foto, kein Gutachten</div>
<div class="karte" style="padding:14px 14px 10px;margin-top:16px">
 <div style="font-weight:600">Standpreis 60 € – unter der Spanne</div>
 <div class="klein">Fairer Kauf, falls es kein Nachbau ist.</div>
 <div style="margin-top:12px">{lineal(sid, 320)}</div></div>
<div class="zeile" style="justify-content:space-between;padding:14px 2px;margin-top:4px"><span style="font-weight:600">Original oder Nachbau?</span><span style="color:#6B7079">{ic("pfeil", 18)}</span></div><div class="trenn"></div>
{abschn}
</div>
<div style="position:absolute;left:20px;right:20px;bottom:28px;display:flex;gap:10px;background:var(--grund)">
 <div class="knopf2" style="flex:1;height:54px">Bodenfoto</div><div class="knopf" style="flex:1.6;height:54px">In die Sammlung</div></div>"""

def sammlung(sid):
    reiter = "".join(f'<span class="pille {"" if i == 0 else "aus"}">{t}</span>' for i, t in enumerate(["Alle 12", "Porzellan 4", "Uhren 3", "Möbel 2", "Silber 3"]))
    stuecke = [(VASE, "Deckelvase", "80–140 €", "0042"), (UHR, "Taschenuhr, Silber", "120–260 €", "0041"), (STUHL, "Bugholzstuhl", "40–90 €", "0039"), ("UHRZ", "Sprungdeckeluhr", "90–180 €", "0035")]
    kach = "".join(f'<div>{objekt(f, 150)}<div class="los klein" style="margin-top:8px">Los {l}</div><div style="font-weight:600;font-size:15px">{n}</div><div class="zahl" style="font-size:19px;font-weight:450">{v}</div></div>' for f, n, v, l in stuecke)
    return f"""{SB}<div class="wrap">
<div class="zeile" style="justify-content:space-between"><h1>Sammlung</h1><span>{ic("suche", 24)}</span></div>
<div style="margin-top:6px"><div class="zahl" style="font-size:40px;line-height:1.1">1.240–2.180 €</div>
 <div class="klein">12 Stücke · Summe der Einzelschätzungen, kein Versicherungswert</div></div>
<div style="display:flex;gap:8px;margin:16px -20px 0 0;overflow:hidden;-webkit-mask-image:linear-gradient(90deg,#000 85%,transparent)">{reiter}</div>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:18px 12px;margin-top:16px">{kach}</div>
</div>{leiste("sammlung")}"""

def fragen(sid):
    zettel = [(VASE, "Deckelvase", "Ist die Goldmalerei nachträglich aufgetragen?", "Eher nicht. Der Abrieb am Fuß folgt dem Gebrauch, und die Malerei liegt unter der Glasur-Patina.", 3),
              (UHR, "Taschenuhr, Silber", "Lohnt sich eine Revision vor dem Verkauf?", "Bei einem Wert unter 200 € meist nicht. Käufer rechnen sie ohnehin ein.", 2)]
    z = "".join(f'<div class="karte" style="padding:16px;margin-top:12px"><div class="zeile"><div class="foto" style="width:40px;height:40px;border-radius:10px;background-image:url({f})"></div><div style="flex:1;font-weight:600">{n}</div><span class="klein">{k} {"Frage" if k == 1 else "Fragen"}</span></div>'
                f'<div style="margin-top:12px;font-weight:600">{q}</div><div style="margin-top:4px;color:#2B2F36;font-size:15px">{a}</div></div>' for f, n, q, a, k in zettel)
    return f"""{SB}<div class="wrap">
<h1>Fragen</h1><div class="sub">Zu jedem Stück, mit Foto und Schätzung.</div>
<div class="karte" style="padding:6px 6px 6px 16px;margin-top:16px;display:flex;align-items:center;gap:10px">
 <div class="foto" style="width:32px;height:32px;border-radius:8px;background-image:url({VASE})"></div>
 <div style="flex:1;color:#6B7079">Frage zur Deckelvase</div>
 <div style="width:42px;height:42px;border-radius:999px;background:var(--akzent);color:#fff;display:flex;align-items:center;justify-content:center">{ic("senden", 18, "#fff")}</div></div>
{z}
</div>{leiste("fragen")}"""

def profil(sid):
    zeilen = [("sprache", "Sprache", "Wie das iPhone"), ("waehrung", "Währung", "Euro"), ("wolke", "Sicherung", "iCloud · heute"),
              ("hilfe", "Hilfe und Leitfäden", ""), ("schloss", "Datenschutz", "")]
    z = "".join(f'<div class="zeile" style="padding:15px 16px"><span style="color:#2B2F36">{ic(i, 20)}</span><span style="flex:1;font-weight:500">{t}</span><span class="klein">{v}</span><span style="color:#9A9FA8">{ic("pfeil", 16)}</span></div>{"" if k == len(zeilen) - 1 else "<div class=trenn style=margin-left:48px></div>"}'
                for k, (i, t, v) in enumerate(zeilen))
    balken = "".join(f'<i style="flex:1;height:6px;border-radius:3px;background:{"var(--akzent)" if i < 2 else "#E3E5E9"}"></i>' for i in range(5))
    return f"""{SB}<div class="wrap">
<h1>Profil</h1>
<div class="karte" style="padding:16px;margin-top:14px">
 <div style="font-weight:600">Noch 3 von 5 Gratis-Einschätzungen</div>
 <div style="display:flex;gap:4px;margin-top:10px">{balken}</div>
 <div class="zeile" style="justify-content:space-between;margin-top:14px"><span class="klein">Mit Plus bis zu 10 am Tag</span><span style="font-weight:600">Plus ansehen ›</span></div></div>
<div class="karte" style="margin-top:16px;padding:2px 0">{z}</div>
<div class="klein" style="text-align:center;margin-top:18px">Estimaro 1.0 · Sammlung nur auf deinem iPhone</div>
</div>{leiste("profil")}"""

BILDSCHIRME = [("start", "Start", start), ("aufnahme", "Aufnahme", aufnahme), ("ergebnis", "Ergebnis", ergebnis),
               ("sammlung", "Sammlung", sammlung), ("fragen", "Fragen", fragen), ("profil", "Profil", profil)]

def doc(sid, body):
    s = STILE[sid]
    akzent_text = s["akzent"] if sid != "auktionslicht" else "#C2410C"  # Orange-Text auf Tönung lesbar (Kontrast)
    v = (f'--akzent:{s["akzent"]};--toenung:{s["toenung"]};--grund:{s["grund"]};--karte:{s["karte"]};--akzent-text:{akzent_text};'
         f'--schrift:"{s["schrift"]}";--zahl:"{s["zahl"]}";--zg:{s["zahl_gewicht"]}')
    return (f'<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=390">'
            f'<title>Estimaro · {s["name"]}</title><link rel="stylesheet" href="{s["fonts"]}">'
            f'<style>:root{{{v}}}{CSS}</style></head><body>{body}</body></html>')

if __name__ == "__main__":
    os.makedirs(f"{H}/html", exist_ok=True); os.makedirs(f"{H}/png", exist_ok=True)
    jobs = []
    for sid in STILE:
        for bid, _, fn in BILDSCHIRME:
            f = f"{H}/html/{sid}-{bid}.html"
            open(f, "w").write(doc(sid, fn(sid)))
            jobs.append([f, f"{H}/png/{sid}-{bid}.png"])
    json.dump({sid: {k: v for k, v in s.items() if k != "fonts"} for sid, s in STILE.items()}, open(f"{H}/stile.json", "w"), ensure_ascii=False, indent=1)
    json.dump(jobs, open(f"{H}/jobs.json", "w"))
    subprocess.run(["node", f"{H}/render.js", f"{H}/jobs.json"], check=True)
