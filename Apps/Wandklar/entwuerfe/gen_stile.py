#!/usr/bin/env python3
"""Wandklar – Entwurfs-Frage nach SOLL.md Nachträgen 15:40, 16:30, 17:00, 17:15, 17:30, 18:15 (14.12.2026).

Erzeugt aus einer Quelle:
  stile/frage.json   -> koordination/projektseite/fragen/wandklar-entwuerfe.json (cznay1)
  stile/auswahl.html -> Vorschau mit Stil-Umschalter (Repo-Datei für den Inhaber)
Jede Bildschirm-Variante ist statisches HTML (390x844, kein Script) und nutzt Farben, Schriften und Ecken
NUR über die CSS-Variablen der Stile; ein Stilwechsel färbt alle Bildschirme um.
Aufruf: python3 Apps/Wandklar/entwuerfe/gen_stile.py
"""
import json, pathlib, html as H

DIR = pathlib.Path(__file__).with_name("stile")
LEADER = "Mold Finder AI"

def gf(*fams):
    q = "&".join("family=" + f.replace(" ", "+") + ":wght@400;500;700;800" for f in fams)
    return f'<link rel="stylesheet" href="https://fonts.googleapis.com/css2?{q}&display=swap">'

# Foto-Platzhalter: Wand mit Fleck (nur über --wall / --mold, damit auch das "Foto" mit dem Stil bleibt)
BASEVARS = {"--wall": "#CFCBC3", "--mold": "#3B3A32"}

STILE = [
    dict(name="Kreidekreis", marke="empfehlung",
         inspiration="Handwerker und Gutachter umkreisen einen Fleck mit Markierkreide und schreiben das Datum daneben.",
         text=("Übernommen: das Markieren und Datieren, genau das tut Wandklar (Stelle merken, beobachten, vergleichen). "
               "Eigen: kühles Putzgrau statt Creme, violette Markierkreide als Akzent (Abstand zum Standardblau des Marktführers), gelbe Kreide nur für die Markierung von Stellen, "
               "eckige Flächen ohne Schatten, Haarlinien statt Karten, Datumsstempel in Schreibmaschinenschrift. "
               "Schriften Bricolage Grotesque (Titel, kräftig, leicht eigenwillig) und Atkinson Hyperlegible (für schlechte Sicht entworfen, "
               "Kriterium B). Kein Grün/Rost/Petrol, keine runden Karten."),
         form="0–2 px Ecken, 1,5 px Haarlinien, handgezogene Kreidekreise um Fotos, gedrehte Stempel, große Zahl als Kopf",
         hauptfarbe="#5B3CC4", hintergrund="#ECEEEC", schrift="Bricolage Grotesque / Atkinson Hyperlegible", mono="IBM Plex Mono",
         fonts=gf("Bricolage Grotesque", "Atkinson Hyperlegible", "IBM Plex Mono"),
         vars={"--bg": "#ECEEEC", "--fg": "#17191A", "--mute": "#454C4E", "--ac": "#5B3CC4", "--onac": "#FFFFFF", "--ac2": "#F2C230",
               "--card": "#F7F8F7", "--line": "#BFC5C4", "--radius": "2px", "--stroke": "1.5px",
               "--font": "'Atkinson Hyperlegible',sans-serif", "--font-head": "'Bricolage Grotesque',sans-serif",
               "--mono": "'IBM Plex Mono',monospace", "--ok": "#2E7D4F", "--warn": "#C25E00", "--bad": "#B3261E"}),
    dict(name="Feuchtemesser", marke="",
         inspiration="Digitales Feuchte-Messgerät vom Bau: graugrünes Flüssigkristall-Feld, Siebensegment-Ziffern, orangenes Gehäuse.",
         text=("Übernommen: die Anzeige wie ein Messgerät, große Ziffern, Knopf-Leisten. Eigen: keine Geräte-Nachbildung, nur Farb- und "
               "Zahlengefühl; Orange als einzige Signalfarbe. Schriften Tomorrow (technisch, schmal) und IBM Plex Sans."),
         form="eckige Felder mit 4 px Ecken, eingelassene Anzeigen, Segment-Ziffern, dicke Gehäusekanten",
         hauptfarbe="#FF6A1A", hintergrund="#DCE3D3", schrift="Tomorrow / IBM Plex Sans", mono="IBM Plex Mono",
         fonts=gf("Tomorrow", "IBM Plex Sans", "IBM Plex Mono"),
         vars={"--bg": "#DCE3D3", "--fg": "#17231A", "--mute": "#4E5E50", "--ac": "#FF6A1A", "--onac": "#1A0E05", "--ac2": "#17231A",
               "--card": "#C9D3BF", "--line": "#93A08C", "--radius": "4px", "--stroke": "2px",
               "--font": "'IBM Plex Sans',sans-serif", "--font-head": "'Tomorrow',sans-serif", "--mono": "'IBM Plex Mono',monospace",
               "--ok": "#2F6B3A", "--warn": "#B84A00", "--bad": "#A01F1F"}),
    dict(name="Lichtpause", marke="",
         inspiration="Alte Baupläne als Lichtpause: tiefblaues Papier, weiße Linien, Maßketten und Bemaßungspfeile.",
         text=("Übernommen: Maßketten, Raster und Beschriftung wie im Bauplan, Stellen als Bemaßung. Eigen: dunkler Grund für abends, "
               "Gelb nur für Gefahr. Schriften Archivo Narrow (Plan-Beschriftung) und Archivo."),
         form="0 px Ecken, Raster im Hintergrund, Maßpfeile, nur Linien und Konturen, keine Flächen",
         hauptfarbe="#F4F7FF", hintergrund="#14306E", schrift="Archivo Narrow / Archivo", mono="Martian Mono",
         fonts=gf("Archivo Narrow", "Archivo", "Martian Mono"),
         vars={"--bg": "#14306E", "--fg": "#F4F7FF", "--mute": "#A9B8DC", "--ac": "#F4F7FF", "--onac": "#14306E", "--ac2": "#FFD23F",
               "--card": "#1B3A80", "--line": "#5671B0", "--radius": "0px", "--stroke": "1px",
               "--font": "'Archivo',sans-serif", "--font-head": "'Archivo Narrow',sans-serif", "--mono": "'Martian Mono',monospace",
               "--ok": "#7EE2A8", "--warn": "#FFD23F", "--bad": "#FF7A6B"}),
    dict(name="Taupunkt", marke="",
         inspiration="Beschlagene Fensterscheibe am Morgen: dunkles Glas, Tropfen, kaltes Licht von draußen.",
         text=("Übernommen: Tropfen als Formsprache, Kälte der Scheibe. Eigen: Nachtansicht ohne Lila-Verlauf und ohne Glas-Effekt, "
               "Eisblau plus warmes Bernstein. Schriften Red Hat Display und Red Hat Text."),
         form="große Rundungen nur an Knöpfen (Tropfen), sonst flache Linien, Punktraster wie Tröpfchen",
         hauptfarbe="#8BE0F2", hintergrund="#0F1417", schrift="Red Hat Display / Red Hat Text", mono="Red Hat Mono",
         fonts=gf("Red Hat Display", "Red Hat Text", "Red Hat Mono"),
         vars={"--bg": "#0F1417", "--fg": "#E6EEF0", "--mute": "#8C9AA0", "--ac": "#8BE0F2", "--onac": "#06181D", "--ac2": "#FFB547",
               "--card": "#172025", "--line": "#2A363C", "--radius": "22px", "--stroke": "1px",
               "--font": "'Red Hat Text',sans-serif", "--font-head": "'Red Hat Display',sans-serif", "--mono": "'Red Hat Mono',monospace",
               "--ok": "#7FD69A", "--warn": "#FFB547", "--bad": "#FF8A7A"}),
    dict(name="Fliesenfuge", marke="",
         inspiration="Weiß gefliestes Bad: 10er-Fliesenraster, graue Fugen, eine Silikonkartusche in Himbeerrot.",
         text=("Übernommen: das Fliesenraster als Ordnung, Fugen als Linien; das Bad ist der häufigste Ort für Schimmel. "
               "Eigen: Himbeerrot als einziger Akzent, quadratische Felder. Schriften Schibsted Grotesk und Azeret Mono."),
         form="quadratisches Raster, 0 px Ecken, Fugenlinien 2 px, Felder in Fliesengröße",
         hauptfarbe="#C2185B", hintergrund="#FFFFFF", schrift="Schibsted Grotesk / Azeret Mono", mono="Azeret Mono",
         fonts=gf("Schibsted Grotesk", "Azeret Mono"),
         vars={"--bg": "#FFFFFF", "--fg": "#0E2A33", "--mute": "#5B6D73", "--ac": "#C2185B", "--onac": "#FFFFFF", "--ac2": "#0E2A33",
               "--card": "#F2F4F5", "--line": "#D3DADD", "--radius": "0px", "--stroke": "2px",
               "--font": "'Schibsted Grotesk',sans-serif", "--font-head": "'Schibsted Grotesk',sans-serif", "--mono": "'Azeret Mono',monospace",
               "--ok": "#2E7D4F", "--warn": "#B85C00", "--bad": "#B3261E"}),
]
for s in STILE:
    s["vars"].update(BASEVARS)

CSS = """<style>
.ph{width:390px;height:844px;overflow:hidden;position:relative;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font);box-sizing:border-box}
.ph *{box-sizing:border-box;margin:0;padding:0}
.sb{height:46px;padding:14px 26px 0;font:600 15px var(--font);display:flex;justify-content:space-between}
.pd{padding:0 22px}
.lab{font:600 12.5px/1.3 var(--mono);letter-spacing:.01em;color:var(--mute)}
.h1{font:800 32px/1.05 var(--font-head);letter-spacing:-.01em}
.h2{font:700 20px/1.15 var(--font-head)}
.big{font:800 86px/.86 var(--font-head);letter-spacing:-.03em}
.mu{color:var(--mute)} .ac{color:var(--ac)} .sm{font-size:13px} .mono{font-family:var(--mono)}
.hr{border-top:var(--stroke) solid var(--line)}
.btn{display:block;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:17px 18px;font:700 17px var(--font-head);text-align:center}
.btn2{display:block;border:var(--stroke) solid var(--fg);border-radius:var(--radius);padding:14px 16px;font:700 15px var(--font-head);text-align:center}
.stamp{display:inline-block;border:2px solid currentColor;padding:2px 7px;font:600 10.5px var(--mono);letter-spacing:.1em;text-transform:uppercase;border-radius:var(--radius)}
.ok{color:var(--ok)} .wa{color:var(--warn)} .ba{color:var(--bad)}
.photo{position:relative;background:radial-gradient(ellipse 28% 22% at 48% 46%,var(--mold) 0 30%,transparent 72%),radial-gradient(ellipse 14% 10% at 64% 60%,var(--mold) 0 25%,transparent 70%),radial-gradient(ellipse 9% 7% at 36% 62%,var(--mold) 0 20%,transparent 75%),linear-gradient(160deg,var(--wall),var(--wall));overflow:hidden}
.row{display:flex;gap:14px;align-items:center}
.tb{position:absolute;left:0;right:0;bottom:0;height:84px;border-top:var(--stroke) solid var(--line);background:var(--bg);display:flex;justify-content:space-around;align-items:flex-start;padding-top:12px}
.tb span{font:600 11px var(--font);color:var(--mute);text-align:center}
.tb .on{color:var(--fg);box-shadow:inset 0 -3px 0 var(--ac2)}
.ic{display:block;width:24px;height:24px;margin:0 auto 4px;border:2px solid currentColor;border-radius:6px}
</style>"""

def chalk(w=78, h=78, inset=-6):
    return (f'<svg width="{w+2*-inset}" height="{h+2*-inset}" viewBox="0 0 100 100" preserveAspectRatio="none" '
            f'style="position:absolute;left:{inset}px;top:{inset}px;overflow:visible">'
            '<path d="M50 6 C78 5 95 24 94 50 C93 77 74 95 47 94 C22 93 5 74 7 48 C9 25 27 9 55 8" '
            'fill="none" style="stroke:var(--ac2)" stroke-width="4" stroke-linecap="round" vector-effect="non-scaling-stroke"/></svg>')

def ph(body, tb=""):
    return f'<div class="ph">{CSS}<div class="sb"><span>9:41</span><span>●●● ▮</span></div>{body}{tb}</div>'

def photo(w, h, circle=True, extra=""):
    ring = ""
    if circle:  # Kreidekreis nur um die Fundstelle (Fleck-Mitte), nicht um das ganze Foto
        cw, chh = int(w * .56), int(h * .5)
        ring = f'<div style="position:absolute;left:{int(w*.2)}px;top:{int(h*.2)}px;width:{cw}px;height:{chh}px">{chalk(cw, chh, -3)}</div>'
    return (f'<div class="photo" style="width:{w}px;height:{h}px;border-radius:var(--radius);flex:none;overflow:visible">'
            f'{ring}{extra}</div>')

# ---------- Menüleisten ----------
TABS = ["Prüfen", "Verlauf", "Lüften", "Profil"]

def tb_own(active=0):
    t = [f'<span class="{"on" if i == active else ""}" style="padding:0 2px 6px"><i class="ic" style="border-radius:var(--radius);width:22px;height:22px"></i>{x}</span>' for i, x in enumerate(TABS)]
    mid = ('<span style="margin-top:-30px;background:var(--ac);color:var(--onac);width:64px;height:58px;border-radius:var(--radius);'
           'display:flex;flex-direction:column;align-items:center;justify-content:center;font:700 10.5px var(--font)">'
           '<b style="font:800 26px/1 var(--font-head)">+</b>Neue Stelle</span>')
    return '<div class="tb">' + "".join(t[:2]) + mid + "".join(t[2:]) + "</div>"

def tb_leader(active=0):
    t = "".join(f'<span class="{"on" if i == active else ""}" style="text-transform:none;letter-spacing:0;font-family:var(--font)">'
                f'<i class="ic" style="border-radius:50%"></i>{x}</span>' for i, x in enumerate(["Prüfen", "Verlauf", "Einstellungen"]))
    return f'<div class="tb">{t}</div>'

SPOTS = [("Bad", "Fensterlaibung", "so", "Bald handeln", "17 cm", "+3 cm"),
         ("Schlafzimmer", "Außenwandecke", "ob", "Beobachten", "9 cm", "gleich"),
         ("Keller", "Hinter dem Regal", "fa", "Fachleute nötig", "48 cm", "+11 cm")]
CLS = {"ob": "ok", "so": "wa", "fa": "ba"}
NUM = {"ob": 1, "so": 2, "fa": 3}

def stufe(k, h=14):
    bars = "".join(f'<i style="display:inline-block;width:7px;height:{h*(i+1)//3+3}px;margin-right:2px;vertical-align:bottom;'
                   f'{"background:currentColor" if i < NUM[k] else "border:1.5px solid currentColor"}"></i>' for i in range(3))
    return f'<span class="{CLS[k]}" style="white-space:nowrap">{bars}<b class="mono" style="font-size:11px;margin-left:4px">Stufe {NUM[k]}/3</b></span>'

# ---------- Bildschirme ----------
def start_vars():
    v1 = ph('<div class="pd" style="padding-top:14px"><div class="h2" style="text-align:center">Prüfen</div>'
            '<p style="text-align:center;margin:150px 20px 34px;font-size:19px">Mach ein Foto der verdächtigen Stelle oder wähle eines aus deinen Fotos.</p>'
            '<div class="btn" style="border-radius:16px;margin-bottom:12px">Foto aufnehmen</div>'
            '<div class="btn" style="border-radius:16px;margin-bottom:16px">Aus Fotos wählen</div>'
            '<p class="mu sm" style="text-align:center">Aus Zwischenablage einfügen</p></div>', tb_leader(0))
    rows = "".join(
        f'<div class="row" style="padding:14px 0;border-bottom:var(--stroke) solid var(--line)">{photo(64, 64)}'
        f'<div style="flex:1;margin-left:6px"><div style="font:700 17px var(--font-head)">{r}</div><div class="mu sm">{s}</div>'
        f'<div style="margin-top:6px;display:flex;gap:8px;align-items:flex-end;flex-wrap:wrap"><span class="{CLS[k]}"><span class="stamp">{st}</span></span>{stufe(k)}</div></div>'
        f'<div style="text-align:right"><div class="mono" style="font-size:15px;font-weight:600">{cm}</div><div class="mu sm mono">{d}</div></div></div>'
        for r, s, k, st, cm, d in SPOTS)
    ticks = "".join(f'<i style="flex:1;height:{26 if i == 0 else 12}px;margin-right:3px;background:{"var(--ac)" if i in (0, 6, 9) else "var(--line)"}"></i>' for i in range(14))
    v2 = ph('<div class="pd" style="padding-top:6px"><div class="lab">Wohnung · 3 Stellen · 14. Dez.</div>'
            '<div class="row" style="align-items:flex-end;margin:10px 0 4px"><div class="big ac">1</div>'
            '<div class="h1" style="padding-bottom:4px">Stelle<br>wächst.</div></div>'
            '<p class="sm" style="margin-bottom:10px">Bad, Fensterlaibung: heute Kontrollfoto machen.</p>'
            '<div class="btn" style="margin-bottom:14px;padding:13px">Kontrollfoto Bad jetzt</div>'
            f'<div class="hr"></div>{rows}'
            '<div class="lab" style="margin:14px 0 6px">Kontrollfotos · nächste 14 Tage</div>'
            f'<div style="display:flex;align-items:flex-end">{ticks}</div>'
            '<div class="row mono sm mu" style="justify-content:space-between;margin-top:4px"><span>heute</span><span>20.</span><span>23.</span><span>27.</span></div>'
            '<p class="sm" style="margin-top:14px"><u>Foto aus der Mediathek prüfen</u></p></div>', tb_own(0))
    rooms = [("Bad", 0, 0, 150, 150, 1, "so"), ("Küche", 156, 0, 190, 110, 0, ""), ("Schlafzimmer", 0, 156, 200, 170, 1, "ob"),
             ("Flur", 206, 116, 140, 90, 0, ""), ("Wohnzimmer", 206, 212, 140, 200, 0, ""), ("Keller", 0, 332, 200, 80, 1, "fa")]
    plan = "".join(f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;border:var(--stroke) solid var(--fg);padding:6px">'
                   f'<span class="lab" style="color:var(--fg)">{n}</span>'
                   + (f'<i class="{CLS[k]}" style="position:absolute;right:12px;bottom:12px;width:18px;height:18px;border-radius:50%;background:currentColor;box-shadow:0 0 0 5px var(--ac2)"></i>' if d else "")
                   + "</div>" for n, x, y, w, h, d, k in rooms)
    v3 = ph('<div class="pd"><div class="lab">Grundriss</div><div class="h1" style="margin:6px 0 14px">Wo ist es feucht?</div>'
            f'<div style="position:relative;height:420px">{plan}</div>'
            '<div class="btn" style="margin-top:14px">Raum antippen und fotografieren</div></div>', tb_own(0))
    chips = "".join(f'<div class="btn2" style="margin-bottom:8px;text-align:left">{x}</div>' for x in ["Bad oder Dusche", "Schlafzimmer", "Küche", "Keller", "Anderer Raum"])
    v4 = ph('<div class="pd"><div class="lab" style="margin-top:20px">Neue Stelle</div><div class="h1" style="font-size:40px;margin:8px 0 22px">Wo ist<br>der Fleck?</div>'
            f'{chips}<p class="mu sm" style="margin-top:14px">Danach Kamera. Der Raum hilft bei der Einschätzung (z. B. Bad = oft Feuchte vom Duschen).</p></div>', tb_own(0))
    log = "".join(f'<div class="row mono sm" style="padding:9px 0;border-bottom:1px dashed var(--line)"><span class="mu" style="width:62px">{t}</span><span>{x}</span></div>'
                  for t, x in [("08:10", "Bad gelüftet, 10 Min."), ("07:55", "Fenster Schlafzimmer beschlagen"), ("13.12.", "Keller: Foto, +11 cm"), ("12.12.", "Bad: Foto, +3 cm"), ("10.12.", "Schlafzimmer: Foto, gleich")])
    v5 = ph('<div class="pd"><div class="lab">Tagebuch der Wohnung</div><div class="h1" style="margin:6px 0 4px">Heute</div>'
            '<p class="sm" style="margin-bottom:12px">Nächster Schritt: Bad fotografieren, mittags lüften.</p>'
            f'{log}<div class="btn" style="margin-top:20px">Eintrag oder Foto</div></div>', tb_own(0))
    return [
        ("So macht es der Marktführer (Mold Finder AI)", "Ein Satz in der Mitte, zwei große runde Knöpfe, Menüleiste mit drei Symbolen. Nur zum Vergleich, wird nie gebaut.", v1, "marktfuehrer"),
        ("Wandliste mit Kreidekreis", "Große Zahl „1 Stelle wächst“ oben, darunter alle markierten Stellen mit Kreidekreis-Foto, Stempel und gemessener Größe, dann die Kontroll-Leiste der nächsten 14 Tage. Der Fotoknopf sitzt in der Menüleiste („Markieren“). Anders als der Marktführer: Startseite zeigt den Zustand der Wohnung statt einer leeren Aufforderung.", v2, "empfehlung"),
        ("Grundriss", "Die Wohnung als einfacher Grundriss, Stellen als Punkte im Raum. Sehr eigen, aber Grundriss anlegen kostet Zeit.", v3, ""),
        ("Erst der Raum", "Eine Frage zuerst: in welchem Raum? Dann Kamera. Gibt der Einschätzung Zusammenhang, ein Tipp mehr.", v4, ""),
        ("Tagebuch der Wohnung", "Zeilen wie ein Protokoll mit Uhrzeit: Fotos, Lüften, Beobachtungen. Ruhig, aber der Zustand ist schwerer zu erfassen.", v5, ""),
    ]

def ablauf_vars():
    v1 = ph('<div class="pd" style="padding-top:20px"><div class="photo" style="height:330px;border-radius:18px"></div>'
            '<div style="width:54px;height:54px;border-radius:50%;border:5px solid var(--line);border-top-color:var(--ac);margin:46px auto 18px"></div>'
            '<p class="h2" style="text-align:center">Analysiere …</p>'
            '<div style="height:8px;border-radius:4px;background:var(--line);margin:22px 30px"><div style="width:62%;height:8px;border-radius:4px;background:var(--ac)"></div></div></div>')
    steps = [("✓", "Fläche gefunden: etwa 12 × 8 cm", ""), ("✓", "Untergrund: Putz an der Fensterlaibung", ""),
             ("…", "Farbe, Rand und Muster werden verglichen", "ac"), ("□", "Zweite mögliche Erklärung prüfen", "mu"), ("□", "Was heute zu tun ist", "mu")]
    lines = "".join(f'<div class="row {c}" style="padding:9px 0;border-bottom:1px solid var(--line)"><b class="mono" style="width:20px">{a}</b><span>{t}</span></div>' for a, t, c in steps)
    v2 = ph('<div class="photo" style="height:400px;overflow:visible"><div style="position:absolute;left:110px;top:120px;width:170px;height:150px">'
            f'{chalk(170, 150, 0)}</div><span class="lab" style="position:absolute;left:22px;bottom:14px;color:var(--fg);background:var(--bg);padding:3px 6px">Bad · Fensterlaibung · 14.12. 09:41</span></div>'
            f'<div class="pd" style="padding-top:16px"><div class="lab">Prüfprotokoll</div>{lines}'
            '<p class="mu sm" style="margin-top:12px">Das Foto geht nur zur Auswertung weg und wird nicht gespeichert.</p></div>')
    ruler = "".join(f'<i style="position:absolute;left:{i*13}px;top:0;width:1px;height:{14 if i % 5 == 0 else 7}px;background:var(--fg)"></i>' for i in range(27))
    v3 = ph('<div class="pd"><div class="lab">Messen</div><div class="h1" style="margin:4px 0 12px">Leg etwas Bekanntes daneben.</div>'
            f'<div class="photo" style="height:340px;overflow:visible"><div style="position:absolute;left:20px;bottom:24px;width:340px;height:16px">{ruler}</div></div>'
            '<p class="sm" style="margin:12px 0">Eine Münze oder Karte im Bild macht die Größe genauer. Ohne geht es auch.</p>'
            '<div class="btn">Ohne Vergleich weiter</div></div>')
    v4 = ph('<div class="pd"><div class="lab">Zwei Fotos</div><div class="h1" style="margin:4px 0 14px">Nah und weit.</div>'
            '<div class="row" style="align-items:stretch"><div style="flex:1"><div class="photo" style="height:250px"></div><p class="lab" style="margin-top:6px">1 · nah ✓</p></div>'
            '<div style="flex:1;border:var(--stroke) dashed var(--line);display:flex;align-items:center;justify-content:center;height:250px"><span class="lab">2 · weit</span></div></div>'
            '<p class="sm" style="margin:16px 0">Das weite Foto zeigt Fenster und Ecke: Hilft, Kondenswasser von Schimmel zu unterscheiden.</p><div class="btn">Weites Foto aufnehmen</div></div>')
    v5 = ph('<div class="photo" style="height:300px"></div><div class="pd" style="padding-top:18px"><div class="lab ac">Wird ausgewertet · Frage dazu</div>'
            '<div class="h1" style="margin:8px 0 18px">Riecht es dort muffig?</div>'
            '<div class="row"><div class="btn" style="flex:1">Ja</div><div class="btn2" style="flex:1">Nein</div><div class="btn2" style="flex:1">Weiß nicht</div></div>'
            '<p class="mu sm" style="margin-top:16px">Frage 1 von 3. Die Antworten fließen in die Einschätzung ein.</p></div>')
    return [
        ("So macht es der Marktführer (Mold Finder AI)", "Foto oben mit runden Ecken, Drehkreis und Balken „Analysiere“. Nur zum Vergleich.", v1, "marktfuehrer"),
        ("Prüfprotokoll mit Kreidekreis", "Foto randlos, die gefundene Stelle wird mit Kreide umkreist; darunter füllt sich ein Protokoll Zeile für Zeile (was schon erkannt ist). Kein Drehkreis, keine Prozent: man sieht, was die Auswertung tut.", v2, "empfehlung"),
        ("Maßband", "Vor der Auswertung: Vergleichsgegenstand für die Größe. Genauer, aber ein Schritt mehr.", v3, ""),
        ("Nah und weit", "Zwei Fotos (nah und Umgebung). Bessere Einschätzung, ein Foto mehr.", v4, ""),
        ("Fragen während des Wartens", "Wartezeit wird für drei kurze Fragen genutzt (Geruch, Lüften, seit wann).", v5, ""),
    ]

def bg_dim():
    """Echter Start-Inhalt (Platz 1) über der Leiste, damit die Gegenprobe nur die Leiste vergleicht."""
    h = start6()
    return h.split('<span>●●● ▮</span></div>', 1)[1].rsplit('<div class="tb">', 1)[0]

def leiste_vars():
    v1 = ph(bg_dim(), tb_leader(0))
    v2 = ph(bg_dim(), tb_own(0))
    v3 = ph(bg_dim(), '<div style="position:absolute;left:16px;right:16px;bottom:26px;display:flex;gap:10px;align-items:center">'
            '<div style="flex:1;border:var(--stroke) solid var(--fg);border-radius:var(--radius);display:flex;justify-content:space-around;padding:14px 0;background:var(--bg)">'
            + "".join(f'<span class="lab" style="color:{"var(--fg)" if i == 0 else "var(--mute)"}">{x}</span>' for i, x in enumerate(TABS))
            + '</div><div class="btn" style="width:62px;padding:15px 0">+</div></div>')
    v4 = ph('<div class="pd"><div class="row" style="border:var(--stroke) solid var(--fg);margin-bottom:14px">'
            + "".join(f'<span class="lab" style="flex:1;text-align:center;padding:10px 0;{"background:var(--fg);color:var(--bg)" if i == 0 else ""}">{x}</span>' for i, x in enumerate(TABS))
            + '</div></div>' + bg_dim() + '<div class="btn" style="position:absolute;left:22px;right:22px;bottom:34px">+ Stelle markieren</div>')
    v5 = ph(bg_dim(), '<div class="tb">' + "".join(f'<span><i class="ic" style="width:34px;height:34px;{"border-color:var(--ac)" if i == 0 else ""}"></i></span>' for i in range(5)) + "</div>")
    return [
        ("So macht es der Marktführer (Mold Finder AI)", "Drei Bereiche mit runden Symbolen über dem Wort: Prüfen, Verlauf, Einstellungen.", v1, "marktfuehrer"),
        ("Wörter mit Markier-Block", "Vier Bereiche als kurze Wörter in Schreibmaschinenschrift, aktiv mit gelbem Kreidestrich; in der Mitte ein eckiger, erhöhter Block „+ Markieren“ für die Kamera. Keine Symbole, die man raten muss.", v2, "empfehlung"),
        ("Schwebende Leiste mit Plus rechts", "Eine schwebende Leiste, Plus rechts am Daumen. Modern, aber verdeckt Inhalt.", v3, ""),
        ("Reiter oben", "Bereiche als Reiter oben, Kamera-Knopf unten breit. Ungewohnt auf dem iPhone.", v4, ""),
        ("Nur Symbole", "Fünf große Symbole ohne Wörter. Ruhig, aber schwerer verständlich.", v5, ""),
    ]

def verlauf_vars():
    v1 = ph('<div class="pd"><div class="h2" style="text-align:center;margin:6px 0 16px">Verlauf</div>'
            + "".join(f'<div class="row" style="padding:12px;margin-bottom:10px;background:var(--card);border-radius:14px">{photo(56, 56, False)}'
                      f'<div style="flex:1"><b>Schimmel erkannt</b><div class="mu sm">{d}</div></div><span class="mu">›</span></div>'
                      for d in ["14. Dez. 2026, 09:41", "12. Dez. 2026, 18:02", "10. Dez. 2026, 08:15", "3. Dez. 2026, 20:30"]) + "</div>", tb_leader(1))
    def strip(sizes, k):
        mx = 50
        cells = "".join(f'<div style="flex:1"><div class="photo" style="height:52px;border-radius:var(--radius)"></div>'
                        f'<div style="height:6px;margin-top:6px;background:var(--line)"><div class="{CLS[k]}" style="height:6px;width:{int(s/mx*100)}%;background:currentColor"></div></div>'
                        f'<div class="mono" style="font-size:12px;margin-top:3px"><b>{s} cm</b><br>{d}</div></div>' for s, d in sizes)
        return f'<div style="display:flex;gap:6px">{cells}</div>'
    g = ""
    for (r, sp, k, st, cm, dd), sizes in zip(SPOTS, [[(12, "1.12."), (14, "6.12."), (14, "10.12."), (17, "14.12.")],
                                                     [(9, "28.11."), (9, "5.12."), (9, "12.12.")],
                                                     [(30, "20.11."), (37, "1.12."), (48, "13.12.")]]):
        g += (f'<div style="padding:12px 0;border-bottom:var(--stroke) solid var(--line)"><div class="row" style="justify-content:space-between;margin-bottom:8px">'
              f'<b style="font:700 16px var(--font-head)">{r} · {sp}</b><span class="{CLS[k]}"><span class="stamp">{st}</span></span></div>{strip(sizes, k)}</div>')
    v2 = ph('<div class="pd"><div class="lab">Verlauf · Balken = Größe der Stelle (voll = 50 cm)</div><div class="h1" style="margin:6px 0 8px">3 Stellen</div>'
            f'{g}<div class="row" style="margin-top:14px"><div class="btn2" style="flex:1">Früher ↔ heute</div><div class="btn2" style="flex:1">PDF für Vermieter</div></div></div>', tb_own(1))
    cal = "".join(f'<span class="mono" style="width:14.28%;text-align:center;padding:9px 0;{"color:var(--ac);font-weight:700;text-decoration:underline" if d in (1, 6, 10, 12, 13, 14) else ""}">{d}</span>' for d in range(1, 32))
    v3 = ph('<div class="pd"><div class="lab">Dezember 2026</div><div class="h1" style="margin:6px 0 12px">Kalender</div>'
            f'<div style="display:flex;flex-wrap:wrap">{cal}</div><div class="hr" style="margin:12px 0"></div><p class="sm">14.12.: Bad, 17 cm, Bald handeln</p></div>', tb_own(1))
    v4 = ph('<div class="pd"><div class="lab">Bad · Fensterlaibung</div><div class="h1" style="margin:6px 0 12px">Früher und heute</div>'
            '<div class="row"><div style="flex:1"><div class="photo" style="height:300px"></div><p class="lab" style="margin-top:6px">1.12. · 12 cm</p></div>'
            '<div style="flex:1"><div class="photo" style="height:300px;--mold:var(--fg)"></div><p class="lab" style="margin-top:6px">14.12. · 17 cm</p></div></div>'
            '<p class="h2 wa" style="margin-top:14px">+5 cm in 13 Tagen</p></div>', tb_own(1))
    trs = "".join(f'<tr style="border-bottom:1px solid var(--line)"><td style="padding:10px 0">{d}</td><td>{r}</td><td>{c}</td><td class="{CLS[k]}">{s}</td></tr>'
                  for d, r, c, k, s in [("14.12.", "Bad", "17", "so", "bald"), ("13.12.", "Keller", "48", "fa", "Fach"), ("12.12.", "Schlafz.", "9", "ob", "beob."), ("10.12.", "Bad", "14", "so", "bald"), ("1.12.", "Keller", "37", "fa", "Fach")])
    v5 = ph('<div class="pd"><div class="lab">Alle Fotos</div><div class="h1" style="margin:6px 0 12px">Tabelle</div>'
            f'<table class="mono sm" style="width:100%;border-collapse:collapse"><tr class="lab"><td>Datum</td><td>Raum</td><td>cm</td><td>Stufe</td></tr>{trs}</table></div>', tb_own(1))
    return [
        ("So macht es der Marktführer (Mold Finder AI)", "Liste aller Prüfungen als runde Karten mit Bild, „Schimmel erkannt“ und Datum.", v1, "marktfuehrer"),
        ("Wachstumsmaß je Stelle", "Nach Stellen statt nach Prüfungen geordnet; je Stelle ein Filmstreifen der Kontrollfotos und darunter ein Maßbalken in Zentimetern: man sieht sofort, ob es wächst. Vergleich und PDF als zwei gleich große Knöpfe.", v2, "empfehlung"),
        ("Kalender", "Monatsansicht mit markierten Fototagen. Übersichtlich über Zeit, aber Größe fehlt.", v3, ""),
        ("Früher und heute groß", "Nur die dringendste Stelle als großer Vorher-heute-Vergleich.", v4, ""),
        ("Tabelle", "Alle Fotos als Tabelle mit Datum, Raum, Größe, Stufe. Dicht, gut für Vermieter.", v5, ""),
    ]

def befund_vars():
    acc = "".join(f'<div class="row" style="justify-content:space-between;padding:15px 14px;margin-bottom:8px;background:var(--card);border-radius:12px"><b>{x}</b><span>⌄</span></div>'
                  for x in ["Beschreibung", "Risiken", "Ursachen", "Empfehlungen"])
    v1 = ph('<div class="pd"><div class="photo" style="height:250px;border-radius:16px"></div><div class="h1" style="margin:14px 0 2px;font-size:26px">Schimmel erkannt</div>'
            f'<p class="mu sm">14. Dez. 2026 · Sicherheit 87 %</p><div style="height:12px"></div>{acc}</div>', tb_leader(0))
    steps = "".join(f'<div class="row" style="align-items:flex-start;padding:9px 0;border-bottom:1px solid var(--line)"><b style="font:800 26px/1 var(--font-head);width:28px" class="ac">{i}</b><span>{t}</span></div>'
                    for i, t in enumerate(["Heute 3× 10 Min. stoßlüften, Heizung nicht unter 18 °C.", "Möbel 10 cm von der Außenwand abrücken.", "In 7 Tagen Kontrollfoto – Wandklar erinnert."], 1))
    v2 = ph('<div class="pd"><div class="row" style="justify-content:space-between;align-items:flex-start"><div><div class="lab">Bad · Fensterlaibung · 14.12.</div>'
            '<div class="wa" style="margin:12px 0 6px"><span class="stamp" style="font-size:17px;padding:6px 12px;border-width:3px">Bald handeln</span></div>'
            f'<div style="margin-bottom:6px">{stufe("so", 18)}</div><p class="sm">Sicherheit: <b>mittel</b> – das Foto zeigt typische Flecken, aber Kondenswasser sieht ähnlich aus.</p></div>'
            f'<div style="position:relative;margin:8px 6px 0 0">{photo(96, 96)}<p class="mono" style="font-size:10.5px;margin-top:8px;text-align:center">≈ 12 × 8 cm</p></div></div>'
            f'<div class="lab" style="margin:16px 0 2px">Heute tun</div>{steps}'
            '<div style="border:var(--stroke) dashed var(--fg);padding:10px 12px;margin:14px 0"><div class="lab">Könnte auch sein</div>'
            '<p class="sm">Wasserfleck von Kondenswasser am Fenster. Riecht es nicht muffig und lässt es sich abwischen, eher das.</p></div>'
            '<p class="mu sm">Was ich sehe · Größe · Gesundheit und Fachbetrieb ›</p>'
            '<p class="mu" style="font-size:11.5px;margin-top:8px">Einschätzung aus einem Foto, kein Gutachten. Keine Bestimmung der Schimmelart.</p></div>', tb_own(0))
    v3 = ph('<div class="photo" style="height:300px"></div><div class="pd" style="padding-top:14px"><span class="wa"><span class="stamp">Bald handeln</span></span>'
            '<div class="h1" style="margin:10px 0">Dunkle Flecken an der Laibung</div><p class="sm">Was ich sehe: punktförmige dunkle Flecken auf Putz, Rand unscharf, etwa 12 × 8 cm. '
            'Wie dringend: in den nächsten Tagen handeln. Was jetzt tun: lüften, abrücken, Kontrollfoto.</p></div>', tb_own(0))
    stairs = "".join(f'<div class="{c}" style="position:absolute;left:{i*110}px;bottom:0;width:104px;height:{60+i*50}px;border:var(--stroke) solid currentColor;{"background:currentColor" if i == 1 else ""}">'
                     f'<span class="lab" style="position:absolute;top:-18px;left:0;color:var(--fg)">{t}</span></div>'
                     for i, (c, t) in enumerate([("ok", "Beobachten"), ("wa", "Bald handeln"), ("ba", "Fachleute")]))
    v4 = ph('<div class="pd"><div class="lab">Bad · 14.12.</div><div class="h1" style="margin:6px 0 40px">Stufe 2 von 3</div>'
            f'<div style="position:relative;height:200px">{stairs}</div><p class="sm" style="margin-top:20px">Was jetzt tun: lüften, Möbel abrücken, Kontrollfoto in 7 Tagen.</p></div>', tb_own(0))
    v5 = ph('<div class="pd" style="padding-top:20px"><div class="lab">Einschätzung Nr. 14</div><p style="margin:14px 0;font-size:15px">Sehr geehrte Mieterin, sehr geehrter Mieter,<br><br>'
            'auf dem Foto vom 14.12. sind an der Fensterlaibung im Bad dunkle Flecken von etwa 12 × 8 cm zu sehen. Wir empfehlen, in den nächsten Tagen zu handeln …</p>'
            '<div class="btn2">Als Brief an Vermieter</div></div>', tb_own(0))
    return [
        ("So macht es der Marktführer (Mold Finder AI)", "Foto groß oben, Titel „Schimmel erkannt“, Prozent-Sicherheit, vier aufklappbare Karten.", v1, "marktfuehrer"),
        ("Protokollblatt: Stufe und Schritte zuerst", "Oben ein Stempel mit der Stufe und Sicherheit in Worten, das Foto klein mit Kreidekreis und Maß daneben; dann drei nummerierte Schritte für heute, eine gestrichelte „Könnte auch sein“-Box (zweite Erklärung) und die Grenzen in einem Satz. Keine Prozent, keine Aufklapp-Karten.", v2, "empfehlung"),
        ("Foto zuerst, Fließtext", "Großes Foto, dann Stempel und ein durchgehender Text. Ruhig, aber Schritte schwerer zu finden.", v3, ""),
        ("Stufen-Treppe", "Drei Stufen als Treppe, die aktuelle gefüllt. Sehr klar für die Dringlichkeit, wenig Details.", v4, ""),
        ("Als Brief", "Befund als förmlicher Brief, gleich für den Vermieter. Gut zum Weitergeben, fürs eigene Handeln zu lang.", v5, ""),
    ]

def profil_vars():
    rows1 = "".join(f'<div class="row" style="justify-content:space-between;padding:15px 0;border-bottom:1px solid var(--line)"><span>{x}</span><span class="mu">›</span></div>'
                    for x in ["Dunkle Ansicht", "App bewerten", "Datenschutz", "Nutzungsbedingungen", "Kontakt"])
    v1 = ph('<div class="pd"><div class="h2" style="text-align:center;margin:6px 0 16px">Einstellungen</div>'
            '<div style="background:var(--ac);color:var(--onac);border-radius:16px;padding:18px;margin-bottom:16px"><b>Premium holen</b><p class="sm">Unbegrenzt prüfen, PDF-Bericht, keine Werbung</p></div>'
            f'{rows1}</div>', tb_leader(2))
    facts = "".join(f'<div style="padding:10px 0;border-bottom:1px solid var(--line)"><div class="lab">{a}</div><div style="font:700 19px var(--font-head)">{b}</div></div>'
                    for a, b in [("Wohnen", "Miete"), ("Baujahr", "1968"), ("Räume", "3 + Keller"), ("Gelüftet heute", "2 von 3")])
    rows2 = "".join(f'<div class="row" style="justify-content:space-between;padding:14px 0;border-bottom:1px solid var(--line)"><span>{x}</span><span class="mu sm">{y}</span></div>'
                    for x, y in [("Sprache", "Wie das iPhone"), ("Erinnerungen", "Kontrollfotos, Lüften"), ("Abo", "Jahr, bis 3.12.2027"), ("Daten und Datenschutz", "nur auf diesem iPhone"), ("Hilfe und Grenzen", "")])
    v2 = ph('<div class="pd"><div class="lab">Profil</div><div class="h1" style="margin:6px 0 10px">Unsere Wohnung</div>'
            f'<div style="display:grid;grid-template-columns:1fr 1fr;column-gap:18px">{facts}</div><div style="height:18px"></div>{rows2}</div>', tb_own(3))
    v3 = ph('<div class="pd"><div class="lab">Profil</div><div class="h1" style="margin:6px 0 14px">Einstellungen</div>'
            + "".join(f'<div style="padding:10px 0"><div class="lab">{a}</div><div style="border-bottom:var(--stroke) solid var(--fg);padding:8px 0">{b}</div></div>'
                      for a, b in [("Wohnsituation", "Miete"), ("Baujahr", "1968"), ("Sprache", "Wie das iPhone"), ("Erinnerung Kontrollfoto", "alle 7 Tage"), ("Erinnerung Lüften", "7, 13, 21 Uhr")]) + "</div>", tb_own(3))
    v4 = ph('<div class="pd"><div class="row" style="border:var(--stroke) solid var(--fg);margin:6px 0 16px"><span class="lab" style="flex:1;text-align:center;padding:10px;background:var(--fg);color:var(--bg)">Wohnung</span>'
            '<span class="lab" style="flex:1;text-align:center;padding:10px">App</span></div>' + facts + "</div>", tb_own(3))
    v5 = ph('<div class="pd"><div class="lab">Profil</div><div class="h1" style="margin:6px 0 14px">Ich</div><div class="row" style="align-items:flex-start;gap:18px">'
            f'<div style="flex:1">{facts}</div><div style="flex:1">' + "".join(f'<p style="padding:10px 0;border-bottom:1px solid var(--line)">{x}</p>' for x in ["Sprache", "Erinnerungen", "Abo", "Daten", "Hilfe"]) + "</div></div></div>", tb_own(3))
    return [
        ("So macht es der Marktführer (Mold Finder AI)", "Einstellungen mit großem Premium-Banner oben und einer schlichten Liste.", v1, "marktfuehrer"),
        ("Wohnungs-Steckbrief", "Oben die Wohnung als Steckbrief (Wohnen, Baujahr, Räume, heute gelüftet) in zwei Spalten, darunter Zeilen mit dem aktuellen Wert rechts. Kein Werbe-Banner; Abo steht ehrlich als Zeile.", v2, "empfehlung"),
        ("Formular", "Alles als ausfüllbares Formular mit Feldnamen. Klar, aber trocken.", v3, ""),
        ("Zwei Reiter", "Reiter „Wohnung“ und „App“ trennen die Angaben.", v4, ""),
        ("Zwei Spalten", "Wohnung links, App rechts. Auf kleinen iPhones eng.", v5, ""),
    ]

def lueften_vars():
    v1 = ph('<div class="pd"><div class="h2" style="text-align:center;margin:6px 0 16px">Aktionsplan</div>'
            + "".join(f'<div class="row" style="padding:14px;margin-bottom:10px;background:var(--card);border-radius:14px"><i class="ic" style="border-radius:50%;margin:0"></i><div><b>{a}</b><div class="mu sm">{b}</div></div></div>'
                      for a, b in [("Lüften", "Mehrmals täglich lüften"), ("Feuchtigkeit", "Luftfeuchte unter 60 % halten"), ("Reinigen", "Kleine Flächen säubern"), ("Fachmann", "Bei großen Flächen")]) + "</div>", tb_leader(0))
    band = "".join(f'<div style="position:absolute;left:{(h-6)/18*100}%;top:0;bottom:0;width:{"14px" if True else "0"};background:{"var(--ac)" if done else "transparent"};border:var(--stroke) solid var(--ac)"></div>'
                   f'<span class="mono" style="position:absolute;left:{(h-6)/18*100}%;top:66px;font-size:11px">{h}:00</span>' for h, done in [(7, True), (13, True), (21, False)])
    now = '<div style="position:absolute;left:{:.1f}%;top:-8px;bottom:-8px;width:2px;background:var(--ac2)"></div>'.format((15.7-6)/18*100)
    tips = "".join(f'<div class="row" style="align-items:flex-start;padding:10px 0;border-bottom:1px solid var(--line)"><b class="mono ac" style="width:24px">{i}</b><span>{t}</span></div>'
                   for i, t in enumerate(["Fenster ganz auf, 5–10 Minuten. Kippen bringt fast nichts.", "Nach dem Duschen sofort, Tür zu.", "Möbel an Außenwänden 10 cm abrücken."], 1))
    v2 = ph('<div class="pd"><div class="lab">Lüften · heute</div><div class="row" style="align-items:flex-end;margin:8px 0 18px"><div class="big">2</div>'
            '<div class="h1" style="padding-bottom:4px">von 3<br>Mal.</div></div>'
            f'<div style="position:relative;height:60px;border-bottom:var(--stroke) solid var(--line);margin-bottom:28px">{band}{now}</div>'
            '<div class="btn" style="margin-bottom:16px">Jetzt gelüftet</div>'
            f'<div class="lab">So wirkt es</div>{tips}</div>', tb_own(2))
    v3 = ph('<div class="pd"><div class="lab">Lüften</div><div class="h1" style="margin:6px 0 14px">Heute</div>'
            + "".join(f'<div class="row" style="padding:14px 0;border-bottom:1px solid var(--line)"><b class="mono" style="width:26px">{"☑" if d else "☐"}</b><span>{t}</span></div>'
                      for t, d in [("Morgens stoßlüften", 1), ("Nach dem Duschen lüften", 1), ("Abends stoßlüften", 0), ("Schlafzimmer 18 °C halten", 0)]) + "</div>", tb_own(2))
    v4 = ph('<div class="pd"><div class="lab">Luftfeuchte vom Hygrometer</div><div class="big" style="margin:18px 0">64 %</div>'
            '<div style="height:10px;background:var(--line);position:relative"><div style="position:absolute;left:0;width:64%;height:10px;background:var(--warn)"></div>'
            '<div style="position:absolute;left:60%;top:-6px;width:2px;height:22px;background:var(--fg)"></div></div><p class="sm" style="margin-top:14px">Über 60 %: jetzt lüften. Wert vom eigenen Hygrometer eintragen.</p></div>', tb_own(2))
    days = "".join(f'<div style="flex:1;text-align:center"><div style="height:{h*28}px;background:var(--ac);margin:0 4px"></div><span class="lab">{d}</span></div>'
                   for d, h in zip(["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"], [3, 2, 3, 1, 3, 2, 2]))
    v5 = ph('<div class="pd"><div class="lab">Lüften · Woche</div><div class="h1" style="margin:6px 0 20px">16 von 21</div>'
            f'<div style="display:flex;align-items:flex-end;height:120px">{days}</div></div>', tb_own(2))
    return [
        ("Wie beim Marktführer (Mold Finder AI: Aktionsplan)", "Der Marktführer hat keinen Lüften-Bereich; am nächsten kommt sein Aktionsplan: Karten mit Symbol im Kreis und kurzem Tipp. Nur zum Vergleich.", v1, "marktfuehrer"),
        ("Lüft-Band des Tages", "Große Zahl „2 von 3 Mal“, darunter ein Tagesband von 6 bis 24 Uhr mit den drei Lüftzeiten (gefüllt = erledigt, gelber Strich = jetzt), ein breiter Knopf „Jetzt gelüftet“ und drei nummerierte Sätze, warum es wirkt.", v2, "empfehlung"),
        ("Abhakliste", "Vier Punkte zum Abhaken. Einfach, aber wie jede Aufgaben-App.", v3, ""),
        ("Hygrometer-Wert", "Eigenen Messwert eintragen, Balken mit 60-%-Grenze. Braucht ein Hygrometer.", v4, ""),
        ("Wochenbalken", "Lüften pro Tag als Säulen über die Woche.", v5, ""),
    ]


# ---------- Runde 2: zusammengeführte Varianten nach Astra Runde 1 (abstimmung.md) ----------
TREND = {"so": ("wirkt größer", "wa"), "ob": ("unverändert", "ok"), "fa": ("wirkt größer", "ba")}

def start6():
    rows = "".join(
        f'<div class="row" style="padding:13px 0;border-bottom:var(--stroke) solid var(--line)">{photo(64, 64)}'
        f'<div style="flex:1;margin-left:6px"><div style="font:700 17px var(--font-head)">{r}</div><div class="mu sm">{s}</div>'
        f'<div style="margin-top:6px;display:flex;gap:8px;align-items:flex-end;flex-wrap:wrap"><span class="{CLS[k]}"><span class="stamp">{st}</span></span>{stufe(k)}</div></div>'
        f'<div style="text-align:right;max-width:92px"><div class="{TREND[k][1]}" style="font:700 14px var(--font)">{TREND[k][0]}</div><div class="mu sm">seit {d}</div></div></div>'
        for (r, s, k, st, cm, _), d in zip(SPOTS, ["1.12.", "28.11.", "20.11."]))
    ticks = "".join(f'<i style="flex:1;height:{26 if i == 0 else 12}px;margin-right:3px;background:{"var(--ac)" if i in (0, 6, 9) else "var(--line)"}"></i>' for i in range(14))
    first = ('<div style="position:absolute;right:16px;top:56px;width:120px;border:var(--stroke) dashed var(--mute);padding:6px;background:var(--bg)">'
             '<p class="mono" style="font-size:10.5px">Erster Start: erst Raum wählen (V4), „Ohne Raum fotografieren“, „Foto auswählen“</p></div>')
    return ph('<div class="pd" style="padding-top:6px"><div class="lab">Wohnung · 3 Stellen · 14. Dez.</div>'
              '<div class="row" style="align-items:flex-end;margin:10px 0 4px"><div class="big ac">2</div>'
              '<div class="h1" style="padding-bottom:4px">Stellen<br>wirken größer.</div></div>'
              '<p style="margin-bottom:10px">Bad, Fensterlaibung: Kontrollfoto ist heute dran.</p>'
              '<div class="btn" style="margin-bottom:12px;padding:13px">Kontrollfoto Bad jetzt</div>'
              f'<div class="hr"></div>{rows}'
              '<div class="lab" style="margin:12px 0 6px">Kontrollfotos · nächste 14 Tage</div>'
              f'<div style="display:flex;align-items:flex-end">{ticks}</div>'
              '<div class="row mono sm mu" style="justify-content:space-between;margin-top:4px"><span>heute</span><span>20.</span><span>23.</span><span>27.</span></div></div>',
              tb_own(0))

def ablauf6():
    return ph('<div class="photo" style="height:330px"></div><div class="pd" style="padding-top:16px">'
              '<p style="font:700 19px var(--font-head)">Foto wird ausgewertet …</p><p class="sm" style="margin:4px 0 18px">Dauert meist unter 20 Sekunden. Inzwischen, wenn Sie mögen:</p>'
              '<div class="h1" style="font-size:28px;margin-bottom:6px">Riecht es dort muffig?</div>'
              '<p class="sm" style="margin-bottom:14px">Hilft bei der Einschätzung zusammen mit dem Foto.</p>'
              '<div class="btn2" style="margin-bottom:8px">Ja</div><div class="btn2" style="margin-bottom:8px">Nein</div><div class="btn2" style="margin-bottom:12px">Weiß nicht</div>'
              '<p class="sm"><u>Überspringen</u></p></div>')

def verlauf6():
    others = "".join(f'<div class="row" style="justify-content:space-between;padding:12px 0;border-bottom:1px solid var(--line)"><span><b>{r}</b> · {sp}</span>'
                     f'<span class="{TREND[k][1]}" style="font-weight:700">{TREND[k][0]}</span></div>' for r, sp, k, *_ in SPOTS[1:])
    return ph('<div class="pd"><div class="lab">Verlauf</div>'
              '<div class="row" style="justify-content:space-between;border:var(--stroke) solid var(--fg);padding:12px;margin:8px 0 12px"><b style="font:700 17px var(--font-head)">Bad · Fensterlaibung</b><span>▾</span></div>'
              '<div class="row" style="align-items:stretch"><div style="flex:1"><div class="photo" style="height:230px"></div><p class="sm" style="margin-top:6px"><b>1. Dezember</b></p></div>'
              '<div style="flex:1"><div class="photo" style="height:230px;--mold:var(--fg)"></div><p class="sm" style="margin-top:6px"><b>Heute</b></p></div></div>'
              '<p class="h2 wa" style="margin:12px 0 2px">Wirkt größer als vor 13 Tagen</p><p class="sm">Ohne Vergleichsgegenstand keine Zentimeter. Gleicher Abstand und gleiches Licht machen den Vergleich verlässlicher.</p>'
              f'<div class="lab" style="margin:14px 0 0">Andere Stellen</div>{others}'
              '<div class="row" style="margin-top:12px"><div class="btn2" style="flex:1">Kontrollfoto</div><div class="btn2" style="flex:1">PDF für Vermieter</div></div></div>', tb_own(1))

def befund6():
    steps = "".join(f'<div class="row" style="align-items:flex-start;padding:8px 0;border-bottom:1px solid var(--line)"><b style="font:800 24px/1 var(--font-head);width:26px" class="ac">{i}</b><span>{t}</span></div>'
                    for i, t in enumerate(["Mehrmals täglich kurz stoßlüften, die Stelle trocken halten.", "In 7 Tagen Kontrollfoto vom gleichen Platz.", "Wächst es weiter oder riecht es muffig: Fachbetrieb oder Vermieter einschalten."], 1))
    return ph('<div class="pd"><div class="lab">Bad · Fensterlaibung · 14.12.</div>'
              '<div class="row" style="justify-content:space-between;align-items:flex-start;margin-top:8px"><div style="flex:1;padding-right:12px">'
              '<p style="font:800 22px/1.15 var(--font-head)">Die dunklen Flecken könnten Schimmel sein.</p>'
              '<p style="margin-top:6px">Am Foto allein lässt sich das nicht sicher feststellen.</p></div>'
              f'<div style="position:relative;margin:6px 4px 0 0">{photo(88, 88)}</div></div>'
              f'<div class="row wa" style="margin:12px 0 4px;gap:10px"><span class="stamp" style="font-size:14px;padding:4px 10px">Bald handeln</span>{stufe("so", 18)}</div>'
              '<p class="sm">Sicherheit: <b>mittel</b> – typische Flecken, aber Kondenswasser sieht ähnlich aus.</p>'
              f'<div class="lab" style="margin:12px 0 0">Was Sie jetzt tun können</div>{steps}'
              '<div style="border:var(--stroke) dashed var(--fg);padding:9px 12px;margin:12px 0"><div class="lab" style="color:var(--fg)">Auch möglich</div>'
              '<p class="sm">Feuchtigkeitsfleck durch Kondenswasser. Fehlender Geruch schließt Schimmel nicht aus.</p></div>'
              '<p class="sm">Einschätzung aus einem Foto, kein Gutachten, keine Bestimmung der Schimmelart.</p></div>', tb_own(0))

def runde2(fn, extra, name, text):
    def g():
        vs = [(n, t, h, "" if m == "empfehlung" else m) for n, t, h, m in fn()]
        return vs + [(name, text, extra(), "empfehlung")]
    return g

def profil2():
    vs = profil_vars()
    return [(n, t, h, "empfehlung" if i == 3 else ("" if m == "empfehlung" else m)) for i, (n, t, h, m) in enumerate(vs)]

BILDSCHIRME = [
    ("Start", runde2(start_vars, start6, "Wandliste ehrlich + Raumwahl beim ersten Start (Runde 2)", "Gezeigt: wiederkehrende Nutzung. Wandliste aus V2 mit korrigierter Kopfzeile („2 Stellen wirken größer“), Trend in Worten statt Zentimeter, Knopf „Kontrollfoto Bad jetzt“; beim allerersten Start die Raumwahl aus V4 mit „Ohne Raum fotografieren“ und „Foto auswählen“. Zusammengeführt nach Astra Runde 1.")),
    ("Kernablauf (Prüfen)", runde2(ablauf_vars, ablauf6, "Foto + freiwillige Frage (Runde 2)", "Aus Astras Wahl V5: gut lesbarer Status „Foto wird ausgewertet“, eine freiwillige Frage, keine Vorauswahl, „Überspringen“; kein vorgespieltes Protokoll, keine Zentimeter.")),
    ("Menüleiste", leiste_vars),
    ("Verlauf", runde2(verlauf_vars, verlauf6, "Früher und heute + Stellenwahl (Runde 2)", "Aus Astras Wahl V4: großer Vergleich früher ↔ heute mit Stellen-Auswahl oben, Urteil in Worten („wirkt größer“) statt Zentimeter, darunter die anderen Stellen kurz.")),
    ("Befund", runde2(befund_vars, befund6, "Protokollblatt mit Hauptsatz (Runde 2)", "V2 verbessert nach beiden Prüfern: Hauptsatz „könnte Schimmel sein, am Foto nicht sicher“ ganz oben, Stempel kleiner, Stufe n/3, Schritte ohne Pauschalwerte, zweite Erklärung ohne falsches Ausschlusskriterium, Grenzen in normaler Schrift.")),
    ("Profil", profil2),
    ("Lüften", lueften_vars)]

# Bewertung Claude (App-Chat) je Variante: A..F (1–5); Gewichte nach Nachtrag 17:15: A25 B20 C15 D10 E20 F10
W = dict(A=.25, B=.20, C=.15, D=.10, E=.20, F=.10)
PUNKTE = {
    "Start": [None, (4, 4, 3, 4, 5, 4), (3, 4, 4, 2, 5, 2), (4, 5, 4, 3, 4, 4), (3, 4, 4, 2, 4, 4)],
    "Kernablauf (Prüfen)": [None, (5, 4, 5, 4, 5, 4), (3, 4, 4, 3, 4, 3), (3, 4, 4, 3, 4, 3), (3, 4, 4, 3, 4, 4)],
    "Menüleiste": [None, (5, 5, 4, 4, 4, 4), (4, 4, 4, 3, 3, 4), (3, 4, 4, 2, 3, 4), (3, 2, 3, 3, 3, 5)],
    "Verlauf": [None, (5, 4, 5, 4, 5, 4), (3, 4, 3, 3, 3, 4), (3, 5, 4, 3, 3, 5), (3, 3, 4, 3, 3, 4)],
    "Befund": [None, (5, 4, 5, 4, 5, 4), (3, 4, 4, 4, 3, 5), (4, 5, 4, 3, 4, 4), (2, 3, 4, 2, 4, 4)],
    "Profil": [None, (5, 5, 5, 4, 4, 4), (4, 4, 4, 3, 3, 4), (4, 4, 4, 3, 3, 4), (3, 3, 4, 3, 3, 2)],
    "Lüften": [None, (5, 5, 4, 4, 5, 4), (5, 5, 4, 4, 2, 5), (3, 4, 4, 3, 4, 4), (3, 4, 4, 3, 3, 4)],
}
# Abstand Platz 1 zum Marktführer: 6 sichtbare Punkte (17:15) und 6 Aufbau-Punkte a–f (17:30)
SICHTBAR = {"Farbwelt": "anders (Putzgrau + Kreide-Violett/Kreidegelb statt Weiß + Standardblau)",
            "Schrift": "anders (Bricolage Grotesque / Atkinson Hyperlegible / Plex Mono statt Systemschrift)",
            "Formen": "anders (eckig, Haarlinien, Kreidekreis, Stempel statt runder Karten)",
            "Symbole": "anders (Wörter und Stempel statt Kreis-Symbole)",
            "Startanordnung": "anders (Zustand der Wohnung mit großer Zahl statt Satz + zwei Knöpfe)",
            "Wortwahl": "anders (Markieren, Stelle, Bald handeln, Könnte auch sein statt Schimmel erkannt / Analysiere)"}
AUFBAU = {
    "Start": dict(a="anders: Stellenliste mit Zustand statt Aufforderung", b="anders: Zustand oben, Aktion in der Leiste", c="anders: Kontroll-Leiste (14 Tage)", d="anders: Kamera als Markier-Block in der Leiste statt zwei Knöpfe Mitte", e="anders: drei Stellen mit Größe auf einen Blick", f="anders: Start und Verlauf zusammengefasst"),
    "Kernablauf (Prüfen)": dict(a="anders: freiwillige Frage statt Drehkreis", b="anders: Foto randlos, Status-Satz, Frage darunter", c="anders: kein Fortschrittsbalken, Zeitangabe in Worten", d="anders: drei Antwortflächen + Überspringen", e="anders: Kontext statt Warten", f="gleich: ein Bildschirm"),
    "Menüleiste": dict(a="anders: Wörter statt Symbole", b="anders: 4 Bereiche + Mittelblock statt 3", c="gleich: kein Diagramm", d="anders: erhöhter eckiger Markier-Block", e="anders: Lüften als eigener Bereich", f="anders: Kamera immer erreichbar"),
    "Verlauf": dict(a="anders: großer Vergleich früher ↔ heute statt Prüfungsliste", b="anders: Stellenwahl oben, Vergleich, andere Stellen", c="anders: Urteil in Worten statt Liste", d="anders: Kontrollfoto + PDF unten", e="anders: nach Stellen statt nach Prüfungen", f="anders: Vergleich im Verlauf statt eigener Bildschirm"),
    "Befund": dict(a="anders: Stempel und Schritte statt Foto oben", b="anders: Stufe → Schritte → zweite Erklärung → Details", c="anders: Sicherheit in Worten, Maß statt Prozent", d="anders: keine Aufklapp-Karten", e="anders: zweite Erklärung Pflicht", f="gleich: ein Bildschirm"),
    "Profil": dict(a="anders: Reiter Wohnung/App statt Premium-Banner", b="anders: Wohnung oben, Einstellungen darunter", c="gleich: kein Diagramm", d="anders: kein Werbeknopf", e="anders: Werte rechts in den Zeilen", f="gleich: ein Bildschirm"),
    "Lüften": dict(a="anders: Tagesband statt Kartenliste", b="anders: Zahl, Band, Knopf, Gründe", c="anders: eigenes Tagesband 6–24 Uhr", d="anders: breiter Knopf „Jetzt gelüftet“", e="anders: Zählung heute", f="anders: eigener Bereich (Marktführer: im Aktionsplan)"),
}
MARKENZEICHEN = ["Kreidekreis um jedes Foto einer Stelle (zeigt: markiert und beobachtet)",
                 "Kontroll-Leiste der nächsten 14 Tage auf dem Start (wann welches Kontrollfoto fällig ist)",
                 "Trend je Stelle in Worten mit Stufen-Treppe (statt Prozent-Sicherheit)"]

PUNKTE["Start"].append((5, 4, 5, 4, 5, 4))
PUNKTE["Kernablauf (Prüfen)"][1] = (5, 4, 2, 4, 5, 3)
PUNKTE["Kernablauf (Prüfen)"].append((4, 5, 5, 4, 4, 4))
PUNKTE["Verlauf"][1] = (4, 3, 3, 4, 5, 3)
PUNKTE["Verlauf"].append((5, 4, 5, 4, 4, 4))
PUNKTE["Befund"].append((5, 4, 5, 4, 5, 4))
PUNKTE["Profil"][3] = (4, 4, 4, 4, 4, 4)
PUNKTE["Profil"][1] = (5, 4, 4, 4, 3, 3)

def summe(p):
    return round(sum(v * w for v, w in zip(p, W.values())), 2)

def build():
    DIR.mkdir(exist_ok=True)
    bild = []
    for titel, fn in BILDSCHIRME:
        vs = []
        for i, (name, text, h, marke) in enumerate(fn()):
            v = dict(name=name, text=text, html=h, marke=marke)
            p = PUNKTE[titel][i]
            if p:
                v["bewertung"] = {"claude": dict(zip("ABCDEF", p), summe=summe(p))}
            if marke == "empfehlung":
                a = AUFBAU[titel]
                v["abstand"] = dict(sichtbar=SICHTBAR, aufbau=a, aufbau_anders=sum(x.startswith("anders") for x in a.values()),
                                    sichtbar_anders=6, markenzeichen=MARKENZEICHEN if titel == "Start" else [],
                                    gegenprobe="ausstehend (Claude-Unter-Agent blind, dann Astra)")
            vs.append(v)
        bild.append(dict(titel=titel, varianten=vs))
    stile = [dict(name=s["name"], marke=s["marke"], inspiration=s["inspiration"], text=s["text"], form=s["form"],
                  vars=s["vars"], fonts=s["fonts"], hauptfarbe=s["hauptfarbe"], hintergrund=s["hintergrund"], schrift=s["schrift"]) for s in STILE]
    frage = dict(
        id="wandklar-entwuerfe", projekt="wandklar", art="entscheidung",
        frage=("Wandklar: 5 eigene Grundstile und je Bildschirm 5 Varianten (eine zeigt, wie es der Marktführer Mold Finder AI macht). "
               "Platz 1 nach fester Bewertung: Grundstil „Kreidekreis“ und je Bildschirm die markierte Empfehlung. Möchten Sie etwas anders?"),
        warum=("Neu nach Ihren Vorgaben vom 14.12. (16:30–18:15): eigene Stilwelten mit eigener Schrift und Form, klarer Abstand zum Marktführer "
               "in Aussehen und Aufbau, kein KI-Standard-Aussehen. Die bisher gebaute Startseite glich dem Marktführer (ein Satz, zwei Knöpfe) und wird ersetzt. "
               "Gebaut wird mit Platz 1; alle anderen Entwürfe bleiben erhalten."),
        stile=stile, bildschirme=bild,
        optionen=["Die Empfehlungen sind gut", "Ich wähle anders (z. B. „Grundstil: Taupunkt, Start: Grundriss“)", "Ich schaue es mir später an"],
        empfehlung=0, prio=3, status="offen", quelle="Apps/Wandklar/entwuerfe/gen_stile.py",
        repo_pfad="Apps/Wandklar/entwuerfe/stile/auswahl.html", zweig="claude/wandklar-leitbild",
        erstellt="2026-12-14T18:40:00Z")
    (DIR / "frage.json").write_text(json.dumps(frage, ensure_ascii=False, indent=1), encoding="utf-8")
    # Vorschau-Seite mit Stil-Umschalter
    fonts = "".join(s["fonts"] for s in STILE)
    btns = "".join(f'<button onclick="st({i})">{s["name"]}{" ★" if s["marke"] else ""}</button>' for i, s in enumerate(STILE))
    secs = ""
    for b in bild:
        cells = "".join(f'<figure><div class="fr">{v["html"]}</div><figcaption><b>{i+1}. {H.escape(v["name"])}</b>'
                        f'{" <em>Empfehlung</em>" if v["marke"] == "empfehlung" else ""}{" <em class=g>Marktführer</em>" if v["marke"] == "marktfuehrer" else ""}'
                        f'<br>{H.escape(v["text"])}</figcaption></figure>' for i, v in enumerate(b["varianten"]))
        secs += f'<h2>{b["titel"]}</h2><div class="strip">{cells}</div>'
    js = "const S=" + json.dumps([s["vars"] for s in STILE]) + ";function st(i){const r=document.documentElement.style;for(const[k,v]of Object.entries(S[i]))r.setProperty(k,v)}st(0)"
    page = (f'<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
            f'<title>Wandklar Entwürfe</title>{fonts}<style>body{{margin:0;padding:16px;background:#888;font:14px system-ui}}'
            'h2{margin:28px 0 10px}.strip{display:flex;gap:18px;overflow-x:auto}figure{margin:0;width:390px;flex:none}'
            'figcaption{background:#fff;padding:8px;font-size:13px}em{background:#ffd400;font-style:normal;padding:0 4px}em.g{background:#ccc}'
            'button{margin:0 6px 6px 0;padding:8px 12px}</style></head><body>'
            f'<h1>Wandklar – Grundstile und Bildschirme</h1><div>{btns}</div>{secs}<script>{js}</script></body></html>')
    (DIR / "auswahl.html").write_text(page, encoding="utf-8")
    return frage

if __name__ == "__main__":
    f = build()
    for b in f["bildschirme"]:
        print(b["titel"], [len(v["html"]) for v in b["varianten"]])
    print("Stile:", [s["name"] for s in f["stile"]], "Größe JSON:", len(json.dumps(f)))
