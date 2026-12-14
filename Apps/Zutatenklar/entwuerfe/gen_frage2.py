# Entwurfs-Frage Zutatenklar, Fassung 2 (14.12.2026, Konto 2) nach koordination/SOLL.md Nachträgen 15:40, 16:30, 17:00, 17:15,
# 17:30, 17:45 und 18:15 (eigene Grundstile, Mindestabstand und Aufbau-Abstand zu Yuka, feste Bewertung, kein KI-Look).
# Fassung 1 (gen_frage.py) bleibt erhalten und austauschbar.
# python3 gen_frage2.py <ziel.json>  → Frage-Datei; zusätzlich auswahl2.html (Vorschau mit Stil-Umschalter).
import json, sys, html as H

def gf(*fams):
    return '<link href="https://fonts.googleapis.com/css2?' + "&".join("family=" + f for f in fams) + '&display=swap" rel="stylesheet">'

STILE = [
    {"name": "Zutatenverzeichnis", "marke": "empfehlung",
     "inspiration": "Das kleingedruckte Zutatenverzeichnis und die Nährwerttabelle auf der Packung selbst (schwarze Balkenlinien, schmale Großbuchstaben) und der Textmarker, mit dem man darin anstreicht.",
     "text": "Übernommen von der Packung: schwarze Balkenlinien in drei Stärken, schmale Großbuchstaben, Schwarz auf Weiß. Bewusst eigen: Textmarker-Gelb als einzige Schmuckfarbe für angestrichene Zutaten, Fußnoten-Zahlen statt Symbole, keine Karten und keine Rundungen. Im grellen Supermarktlicht am kontrastreichsten. Gegenprobe siehe bewertung.md.",
     "fonts": gf("Archivo+Narrow:wght@500;700", "Libre+Franklin:wght@400;600;800"),
     "formensprache": "0 px Ecken, Nährwerttabellen-Linien 8/3/1 px statt Karten, Textmarker-Striche, Fußnoten-Zahlen",
     "vars": {"--bg": "#FFFFFF", "--fg": "#111111", "--mute": "#5C5C5C", "--ac": "#111111", "--onac": "#FFFFFF", "--hl": "#FFE14D",
              "--paper": "#FFFFFF", "--line": "#111111", "--radius": "0px", "--ls": "solid", "--rule": "8px", "--rule2": "3px",
              "--font": "'Libre Franklin', sans-serif", "--font-head": "'Archivo Narrow', sans-serif", "--case": "uppercase", "--track": ".02em",
              "--ok": "#1D7A46", "--warn": "#C26B00", "--bad": "#D7261E", "--tilt": "0deg"}},
    {"name": "Kassenbon", "marke": "",
     "inspiration": "Der Thermo-Kassenzettel aus dem Supermarkt: Zackenrand, Punktlinien zwischen Name und Betrag, blasses Violettgrau der Thermo-Schrift.",
     "text": "Übernommen: Zeilen mit Punktlinien, Monospace, gestrichelte Trennungen, Zackenrand. Eigen: Urteile stehen wie Beträge rechtsbündig, Summenzeile „Ergebnis“, Magenta nur für „passt nicht“. Für Vielprüfer, die gern Listen lesen.",
     "fonts": gf("Martian+Mono:wght@400;700", "Spline+Sans+Mono:wght@400;600"),
     "formensprache": "Zackenrand oben/unten, Punktlinien, gestrichelte Trenner, Monospace, 0 px Ecken",
     "vars": {"--bg": "#E9E8EE", "--fg": "#2E2A4F", "--mute": "#6E6A8C", "--ac": "#2E2A4F", "--onac": "#FFFFFF", "--hl": "#F6D3E6",
              "--paper": "#FBFBF8", "--line": "#2E2A4F", "--radius": "0px", "--ls": "dashed", "--rule": "2px", "--rule2": "1px",
              "--font": "'Spline Sans Mono', monospace", "--font-head": "'Martian Mono', monospace", "--case": "uppercase", "--track": ".04em",
              "--ok": "#2F7D5B", "--warn": "#A86400", "--bad": "#D1006F", "--tilt": "0deg"}},
    {"name": "Kreidetafel", "marke": "",
     "inspiration": "Die Kreidetafel am Wochenmarkt- und Bäckerstand, auf der Zutaten und Allergene von Hand angeschrieben stehen.",
     "text": "Übernommen: dunkle Schiefertafel, Kreideweiß, handgeschriebene Überschriften, unterstrichene Wörter. Eigen: Urteile als eingekreiste Kreidewörter, Kreidegelb und Kreiderosa statt Ampel-Grün. Warm und nahbar, abends angenehm.",
     "fonts": gf("Caveat+Brush", "Mulish:wght@400;700;800"),
     "formensprache": "Schieferfläche, Kreidestriche als Unterstreichung, eingekreiste Urteile, handschriftliche Titel, 4 px Ecken",
     "vars": {"--bg": "#1E2326", "--fg": "#F1EFE6", "--mute": "#A9ADA8", "--ac": "#F2C14E", "--onac": "#1E2326", "--hl": "#5A4A1E",
              "--paper": "#262C30", "--line": "#F1EFE6", "--radius": "4px", "--ls": "solid", "--rule": "3px", "--rule2": "2px",
              "--font": "Mulish, sans-serif", "--font-head": "'Caveat Brush', cursive", "--case": "none", "--track": "0",
              "--ok": "#9FE3B0", "--warn": "#F2C14E", "--bad": "#FF8A80", "--tilt": "-1.5deg"}},
    {"name": "Prüfstempel", "marke": "",
     "inspiration": "Stempel und Siegel auf Prüfprotokollen und Zertifikaten: Stempelblau, doppelte Ränder, leicht schräg aufgedrückt.",
     "text": "Übernommen: Stempelblau, Doppelrahmen, schräge Stempel als Urteil. Eigen: Siegel-Rot nur für „passt nicht“, Protokoll-Raster statt Karten, keine religiösen Siegelformen (kein Ersatz für echte Halal-/Koscher-Siegel).",
     "fonts": gf("Bricolage+Grotesque:opsz,wght@12..96,500;12..96,800", "Instrument+Sans:wght@400;600"),
     "formensprache": "Doppelrahmen, schräge Stempel-Urteile, Protokoll-Raster mit Feldnummern, 2 px Ecken",
     "vars": {"--bg": "#F4F6FB", "--fg": "#141A3A", "--mute": "#5D6385", "--ac": "#2438C8", "--onac": "#FFFFFF", "--hl": "#DCE2FF",
              "--paper": "#FFFFFF", "--line": "#2438C8", "--radius": "2px", "--ls": "double", "--rule": "4px", "--rule2": "1px",
              "--font": "'Instrument Sans', sans-serif", "--font-head": "'Bricolage Grotesque', sans-serif", "--case": "none", "--track": "0",
              "--ok": "#16804A", "--warn": "#B36B00", "--bad": "#D2312B", "--tilt": "-6deg"}},
    {"name": "Gewürzregal", "marke": "",
     "inspiration": "Dosen und Tüten im internationalen Lebensmittelladen: Indigo, Safran und Chili, Etiketten mit Bogenkante.",
     "text": "Übernommen: kräftige Ladenfarben, Etiketten mit Bogenkante, Serifen-Titel wie auf Gewürzdosen. Eigen: dunkler Indigo-Grund, Safran nur für Knöpfe, Urteile als Dosen-Etikett. Für Menschen, die oft Importware kaufen.",
     "fonts": gf("Young+Serif", "Figtree:wght@400;600;800"),
     "formensprache": "Etiketten mit Bogenkante oben, Musterband, Serifen-Titel, 18 px Bogen",
     "vars": {"--bg": "#14213D", "--fg": "#FDF6E9", "--mute": "#B7B9CC", "--ac": "#F29F05", "--onac": "#14213D", "--hl": "#5B3A12",
              "--paper": "#1C2C50", "--line": "#F29F05", "--radius": "18px 18px 2px 2px", "--ls": "solid", "--rule": "3px", "--rule2": "1px",
              "--font": "Figtree, sans-serif", "--font-head": "'Young Serif', serif", "--case": "none", "--track": "0",
              "--ok": "#7FD49B", "--warn": "#F29F05", "--bad": "#FF5A4E", "--tilt": "0deg"}},
]

# ---------- Bausteine (nur CSS-Variablen) ----------
def screen(body, tabbar=""):
    return ('<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.4 var(--font);box-sizing:border-box">'
            '<div style="display:flex;justify-content:space-between;padding:14px 26px 6px;font-weight:600;font-size:14px;font-family:system-ui"><span>9:41</span><span>●●● ▮</span></div>'
            + body + tabbar + "</div>")

def title(t, small=""):
    s = f'<div style="padding:4px 20px 0"><div style="font:700 34px/1 var(--font-head);text-transform:var(--case);letter-spacing:var(--track)">{t}</div>'
    if small: s += f'<div style="font-size:12px;color:var(--mute);margin-top:6px;letter-spacing:.06em;text-transform:uppercase">{small}</div>'
    return s + "</div>"

def rule(w="var(--rule)", m="10px 20px"):
    return f'<div style="margin:{m};border-top:{w} var(--ls) var(--line)"></div>'

def label(t):
    return f'<div style="padding:0 20px;font:700 12px var(--font-head);letter-spacing:.1em;text-transform:uppercase;color:var(--fg)">{t}</div>'

def verdict_word(t, c, size=13):
    return f'<span style="font:700 {size}px var(--font-head);text-transform:uppercase;letter-spacing:.06em;color:var(--{c})">{t}</span>'

def mark(t, c="hl"):
    col = "var(--hl)" if c == "hl" else f"var(--{c})"
    fg = "var(--fg)" if c == "hl" else "var(--onac)"
    return f'<span style="background:linear-gradient(transparent 12%,{col} 12%,{col} 88%,transparent 88%);color:{fg};padding:0 2px">{t}</span>'

def fn(n):
    return f'<sup style="font:800 10px var(--font);color:var(--bad)">{n}</sup>'

def line_row(left, right, sub="", c="fg"):
    s = (f'<div style="display:flex;align-items:baseline;gap:8px;padding:9px 20px;border-bottom:1px var(--ls) var(--line)">'
         f'<div style="flex:1;min-width:0"><div style="font-weight:600">{left}</div>' + (f'<div style="font-size:12px;color:var(--mute)">{sub}</div>' if sub else "") + "</div>"
         f'{verdict_word(right, c, 12)}</div>')
    return s

def button(t, ghost=False, m="10px 20px"):
    st = "background:transparent;color:var(--fg);border:2px solid var(--fg)" if ghost else "background:var(--ac);color:var(--onac);border:2px solid var(--ac)"
    return f'<div style="{st};border-radius:var(--radius);padding:14px;margin:{m};text-align:center;font:700 15px var(--font-head);text-transform:var(--case);letter-spacing:.04em">{t}</div>'

# Eigene Symbole (einfache Linien-Zeichnungen im App-Stil, keine Emoji, keine Symbol-Kästen)
def sym(kind, size=22):
    p = {"lupe": '<circle cx="10" cy="10" r="6"/><path d="M14.5 14.5 20 20"/>',
         "etikett": '<path d="M3 5h14l4 7-4 7H3z"/><path d="M7 9h7M7 12h9M7 15h5"/>',
         "liste": '<path d="M4 6h16M4 10h16M4 14h10M4 18h7"/>',
         "profil": '<path d="M5 20c1-4 4-6 7-6s6 2 7 6"/><circle cx="12" cy="8" r="4"/>',
         "buch": '<path d="M4 4h7v16H4zM13 4h7v16h-7z"/>',
         "brief": '<path d="M3 6h18v12H3z"/><path d="m3 6 9 7 9-7"/>'}[kind]
    return f'<svg width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round">{p}</svg>'

def tabs(active, lead=False):
    if lead:
        names = [("Verlauf", "liste"), ("Suche", "lupe"), ("Scannen", "etikett"), ("Profil", "profil")]
        items = "".join(f'<div style="flex:1;text-align:center;font:11px system-ui;color:{"#2E9E5B" if n == active else "#888"}">{sym(k)}<div>{n}</div></div>' for n, k in names)
        return f'<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#fff;border-top:1px solid #ddd;display:flex;padding-top:10px">{items}</div>'
    names = [("Prüfen", "lupe"), ("Verlauf", "liste"), (None, None), ("Lexikon", "buch"), ("Profil", "profil")]
    items = []
    for n, k in names:
        if n is None:
            items.append('<div style="flex:1;display:flex;justify-content:center"><div style="width:62px;height:50px;margin-top:-4px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;align-items:center;justify-content:center">' + sym("etikett", 26) + "</div></div>")
            continue
        on = n == active
        items.append(f'<div style="flex:1;text-align:center;font:{700 if on else 500} 10px var(--font);color:{"var(--fg)" if on else "var(--mute)"};text-transform:uppercase;letter-spacing:.05em">'
                     f'<div style="{"border-top:3px solid var(--fg);padding-top:4px;margin:0 14px" if on else "padding-top:7px"}">{sym(k, 20)}</div>{n}</div>')
    return '<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:var(--rule2) var(--ls) var(--line);display:flex;padding-top:8px">' + "".join(items) + "</div>"

def stamp(t, c="bad", size=26):
    return (f'<div style="display:inline-block;transform:rotate(var(--tilt));border:3px var(--ls) var(--{c});color:var(--{c});padding:4px 12px;'
            f'font:800 {size}px/1.1 var(--font-head);text-transform:uppercase;letter-spacing:.04em;border-radius:var(--radius)">{t}</div>')

YUKA_NOTE = "Nachzeichnung zum Vergleich nach Hilfeseiten, App-Store-Beschreibung und Testberichten; wird nie gebaut."

B = []
def screen_set(titel, varianten, abstand):
    assert len(varianten) == 5 and sum(v["marke"] == "marktfuehrer" for v in varianten) == 1 and sum(v["marke"] == "empfehlung" for v in varianten) == 1
    B.append({"titel": titel, "varianten": varianten, "abstand": abstand})

def V(key, name, text, html, marke=""):
    return {"key": key, "name": name, "text": text, "html": html, "marke": marke}

# Yuka-Nachzeichnung in neutralen, festen Farben (unabhängig vom Grundstil)
def yuka(body, active):
    return ('<div style="width:390px;height:844px;position:relative;overflow:hidden;background:#fff;color:#222;font:15px/1.4 system-ui">'
            '<div style="display:flex;justify-content:space-between;padding:14px 26px 6px;font-weight:600;font-size:14px"><span>9:41</span><span>●●● ▮</span></div>'
            + body + tabs(active, lead=True) + "</div>")
def ydot(c, s=12):
    return f'<span style="display:inline-block;width:{s}px;height:{s}px;border-radius:50%;background:{c}"></span>'
YG, YO, YR = "#2E9E5B", "#F29B38", "#E5493B"

recent_rows = (line_row("Waldbeer-Fruchtgummi", "passt nicht", "heute · Gelatine, Karmin", "bad")
               + line_row("Haferkekse Zimt", "nichts Fragliches", "gestern", "ok")
               + line_row("Schoko-Riegel", "fraglich", "12.12. · Hersteller gefragt", "warn"))
ZUTATEN = ("Glukosesirup, Zucker, " + mark("Gelatine") + fn(1) + ", Säuerungsmittel Citronensäure, Fruchtsaftkonzentrate (Apfel, Holunder), "
           + mark("Farbstoff Karmin") + fn(2) + ", Überzugsmittel Carnaubawachs, " + mark("Emulgator E471") + fn(3) + ", natürliches Aroma")

# ---------- Startseite ----------
screen_set("Startseite", [
    V("start-yuka", "So macht es der Marktführer (Yuka)", "Öffnet direkt im Kamerabild mit Barcode-Rahmen; darunter die Reiterleiste. " + YUKA_NOTE, yuka(
        '<div style="position:absolute;inset:0;background:#333"></div>'
        '<div style="position:relative;color:#fff;text-align:center;padding:40px 20px 0;font:600 18px system-ui">Scanne einen Barcode</div>'
        '<div style="position:relative;margin:90px 50px 0;height:170px;border:4px solid #fff;border-radius:18px"></div>'
        '<div style="position:relative;color:#ddd;text-align:center;margin-top:18px;font-size:13px">Produkt nicht gefunden? Füge es mit drei Fotos hinzu</div>', "Scannen"), "marktfuehrer"),
    V("start-etikett", "Etikett-Rahmen", "Statt Barcode-Sucher ein großer Etikett-Rahmen „Zutaten:“, der mit einem Tipp die Kamera öffnet; darunter der Prüfstreifen (wofür geprüft wird) und zuletzt geprüfte Produkte als Textzeilen mit Urteil.", screen(
        title("Was steht drin?", "Zutatenliste fotografieren · kein Barcode nötig")
        + '<div style="margin:14px 20px 0;border:var(--rule2) var(--ls) var(--line);border-top:var(--rule) var(--ls) var(--line);border-radius:var(--radius);background:var(--paper);padding:12px 14px 16px">'
          '<div style="font:700 22px var(--font-head);text-transform:var(--case)">Zutaten:</div>'
          '<div style="margin-top:8px;height:150px;border:2px dashed var(--mute);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;gap:10px;font:700 19px var(--font)">'
          + sym("etikett", 30) + 'Hier tippen und Liste fotografieren</div>'
          '<div style="margin-top:8px;font-size:14px;color:var(--fg)">Rückseite flach halten · auch Importware · 1–4 Fotos</div></div>'
        + '<div style="margin:12px 20px 0;display:flex;gap:0;border:var(--rule2) var(--ls) var(--line);border-radius:var(--radius)">'
          '<div style="padding:8px 10px;font:700 11px var(--font-head);letter-spacing:.1em;text-transform:uppercase;background:var(--ac);color:var(--onac)">Geprüft für</div>'
          '<div style="padding:8px 10px;font-weight:700">Halal · Vegetarisch</div><div style="margin-left:auto;padding:8px 10px;font-size:14px">üblich ›</div></div>'
        + rule("var(--rule2)", "16px 20px 4px") + label("Zuletzt geprüft") + recent_rows, tabs("Prüfen")), "empfehlung"),
    V("start-frage", "Frage zuerst", "Oben eine einzige Frage in großer Schrift („Darf ich das essen?“) mit breitem Knopf; Profil als Satz darunter, Verlauf nur als Zahl.", screen(
        '<div style="padding:40px 20px 0;font:700 46px/1 var(--font-head);text-transform:var(--case)">Darf ich das essen?</div>'
        + '<div style="padding:12px 20px;font-size:17px">Du achtest auf <b style="border-bottom:3px solid var(--hl)">halal</b> und <b style="border-bottom:3px solid var(--hl)">vegetarisch</b>, übliche Auslegung.</div>'
        + button(sym("etikett", 20) + "&nbsp; Zutatenliste fotografieren", m="30px 20px 8px") + button("E-Nummer nachschlagen", ghost=True)
        + rule() + '<div style="padding:0 20px;display:flex;justify-content:space-between"><b>7 Produkte geprüft</b><span style="color:var(--mute)">1 Antwort offen ›</span></div>', tabs("Prüfen"))),
    V("start-zeitung", "Zeitungsseite", "Start wie eine Tageszeitungs-Spalte: links groß das zuletzt geprüfte Produkt mit Urteil, rechts schmal Kamera und Suche.", screen(
        title("Heute") + rule() + '<div style="display:flex;gap:14px;padding:0 20px">'
        '<div style="flex:2"><div style="font-size:12px;color:var(--mute);text-transform:uppercase;letter-spacing:.08em">Zuletzt</div><div style="font:700 24px/1.1 var(--font-head);text-transform:var(--case)">Waldbeer-Fruchtgummi</div>'
        + verdict_word("passt nicht", "bad", 18) + f'<div style="font-size:13px;margin-top:6px">{ZUTATEN}</div></div>'
        '<div style="flex:1;border-left:var(--rule2) var(--ls) var(--line);padding-left:12px"><div style="padding:16px 0;text-align:center;border-bottom:1px var(--ls) var(--line)">' + sym("etikett", 34) + '<div style="font:700 13px var(--font-head);text-transform:uppercase">Neue Liste</div></div>'
        '<div style="padding:16px 0;text-align:center">' + sym("lupe", 30) + '<div style="font:700 13px var(--font-head);text-transform:uppercase">E-Nummer</div></div></div></div>', tabs("Prüfen"))),
    V("start-sucher", "Sucher mit Prüfstreifen", "Live-Kamera füllt die obere Hälfte (nah am Marktführer), darunter Prüfstreifen und Verlauf; vertraut, aber weniger eigen.", screen(
        '<div style="margin:6px 20px;height:340px;background:#2a2a2a;border-radius:var(--radius);position:relative">'
        '<div style="position:absolute;inset:36px 26px 80px;border:3px solid var(--hl)"></div>'
        '<div style="position:absolute;left:0;right:0;bottom:16px;text-align:center;color:#fff;font:700 14px var(--font-head);text-transform:uppercase">Zutatenliste ins Feld halten</div></div>'
        + '<div style="margin:6px 20px;padding:8px 10px;border:var(--rule2) var(--ls) var(--line)"><b>Geprüft für:</b> Halal · Vegetarisch</div>' + label("Zuletzt") + recent_rows, tabs("Prüfen"))),
], {"sichtbar": {"Farbwelt": "anders", "Schrift": "anders", "Formen": "anders", "Symbole": "anders", "Startanordnung": "anders", "Wortwahl": "anders"},
    "aufbau": {"a Hauptelement": "anders (Etikett-Rahmen statt Live-Barcode-Sucher)", "b Anordnung": "anders (Titel, Rahmen, Prüfstreifen, Verlauf auf einem Bildschirm)",
               "c Diagrammart": "anders (Urteils-Wort statt Note)", "d Hauptknopf": "anders (Rahmen + Etikett-Knopf Mitte statt Vollbild-Kamera)",
               "e Gruppierung": "anders (Profil und Verlauf schon auf dem Start)", "f Aufteilung": "gleich (Prüfen bleibt eigener Reiter)"},
    "markenzeichen": ["Etikett-Rahmen „Zutaten:“ als Kamera-Knopf", "Prüfstreifen „Geprüft für: Halal · Vegetarisch“"]})

# ---------- Ergebnis ----------
fussnoten = (f'<div style="padding:2px 20px">'
             + "".join(f'<div style="display:flex;gap:10px;padding:7px 0;border-bottom:1px var(--ls) var(--line)"><b style="color:var(--{c});width:14px">{n}</b><div style="flex:1"><b>{z}</b> – {w}</div></div>'
                       for n, z, w, c in [(1, "Gelatine", "meist vom Schwein oder Rind, Herkunft nicht angegeben.", "bad"), (2, "Karmin (E120)", "aus Schildläusen, nicht vegetarisch.", "bad"), (3, "E471 (fraglich)", "kann tierisch sein; Hersteller fragen.", "warn")])
             + "</div>")
screen_set("Ergebnis", [
    V("erg-yuka", "So macht es der Marktführer (Yuka)", "Produktbild und Name, daneben Note von 0 bis 100 mit Farbpunkt, darunter „Nachteile“ und „Vorteile“ mit Nährwerten, unten Alternativen. " + YUKA_NOTE, yuka(
        '<div style="display:flex;gap:14px;padding:12px 20px"><div style="width:96px;height:96px;background:#eee;border-radius:10px"></div><div><div style="font:700 19px system-ui">Waldbeer-Fruchtgummi</div><div style="color:#888">Beispielmarke</div>'
        f'<div style="display:flex;align-items:center;gap:8px;margin-top:10px">{ydot(YR, 18)}<b style="font-size:20px">12/100</b><span style="color:#888">Schlecht</span></div></div></div>'
        '<div style="padding:8px 20px;font-weight:700">Nachteile</div>' + "".join(f'<div style="display:flex;justify-content:space-between;padding:10px 20px;border-bottom:1px solid #eee"><span>{n}</span><span>{v} {ydot(c)}</span></div>' for n, v, c in [("Zusatzstoffe", "2 riskant", YR), ("Zucker", "46 g", YR), ("Kalorien", "343 kcal", YO)])
        + '<div style="padding:8px 20px;font-weight:700">Vorteile</div>' + f'<div style="display:flex;justify-content:space-between;padding:10px 20px"><span>Fett</span><span>0,1 g {ydot(YG)}</span></div>'
        + '<div style="margin:10px 20px;padding:12px;border-radius:12px;background:#2E9E5B;color:#fff;text-align:center;font-weight:600">Bessere Alternativen</div>', "Verlauf"), "marktfuehrer"),
    V("erg-markiert", "Angestrichene Zutatenliste", "Oben das Urteil als Wort je Ernährungsweise, darunter die ganze gelesene Liste mit Textmarker angestrichen und Fußnoten 1–3, die den Grund nennen; Frage an den Hersteller statt Alternativen.", screen(
        '<div style="margin:6px 20px 0;border-top:var(--rule) var(--ls) var(--line);padding-top:8px"><div style="font-size:12px;color:var(--mute);text-transform:uppercase;letter-spacing:.08em">Waldbeer-Fruchtgummi · Beispielmarke</div>'
        '<div style="display:flex;align-items:baseline;gap:12px;margin-top:4px"><div style="font:700 40px/1 var(--font-head);text-transform:var(--case);color:var(--bad)">Passt nicht</div></div>'
        '<div style="display:flex;gap:16px;margin-top:6px;font-weight:600"><span>Halal ' + verdict_word("nein", "bad") + '</span><span>Vegetarisch ' + verdict_word("nein", "bad") + '</span></div></div>'
        + rule("var(--rule2)", "10px 20px 6px") + label("Zutaten, ganz gelesen")
        + f'<div style="padding:6px 20px 2px;font-size:15px;line-height:1.75">{ZUTATEN}.</div>' + rule("1px", "8px 20px 0") + fussnoten
        + '<div style="padding:8px 20px;font-size:13px;color:var(--fg)">Kein religiöses Urteil. Nur ein Siegel belegt halal oder koscher.</div>'
        + '<div style="position:absolute;left:0;right:0;bottom:16px;display:flex;gap:0">' + button(sym("brief", 18) + " Hersteller fragen", ghost=True, m="0 6px 0 20px").replace("margin:", "flex:1;margin:") + button("Nächstes Produkt", m="0 20px 0 6px").replace("margin:", "flex:1;margin:") + "</div>"), "empfehlung"),
    V("erg-stempel", "Stempel auf der Liste", "Das Urteil liegt als schräger Stempel über dem Foto der Zutatenliste; Gründe darunter als nummerierte Zeilen.", screen(
        '<div style="margin:6px 20px;height:270px;background:var(--paper);border:1px var(--ls) var(--line);position:relative;padding:14px;font-size:12px;line-height:1.6;color:var(--mute)">' + ZUTATEN
        + '<div style="position:absolute;left:60px;top:90px">' + stamp("Passt nicht", "bad", 34) + "</div></div>"
        + label("Warum") + fussnoten + button("Hersteller fragen", ghost=True), tabs("Verlauf"))),
    V("erg-spalten", "Spalte je Ernährungsweise", "Je Ernährungsweise eine schmale Spalte mit Ja/Nein und den betroffenen Zutaten, wie eine Prüftabelle; gut für mehrere Profile.", screen(
        title("Fruchtgummi", "Beispielmarke · 12 Zutaten") + rule() + '<div style="display:flex;padding:0 20px">' + "".join(
            f'<div style="flex:1;{"border-left:var(--rule2) var(--ls) var(--line);padding-left:12px" if i else "padding-right:12px"}"><div style="font:700 12px var(--font-head);letter-spacing:.1em;text-transform:uppercase">{n}</div>'
            f'<div style="font:700 30px var(--font-head);text-transform:var(--case);color:var(--bad)">Nein</div><div style="font-size:13px">{z}</div></div>'
            for i, (n, z) in enumerate([("Halal", "Gelatine¹<br>E471³ (fraglich)"), ("Vegetarisch", "Gelatine¹<br>Karmin²")])) + "</div>"
        + rule("var(--rule2)") + fussnoten + button("Hersteller fragen", ghost=True), tabs("Verlauf"))),
    V("erg-band", "Urteilsband", "Ein volles Farbband oben mit dem Urteil, darunter nur die drei Gründe; sehr knapp für schnelle Blicke, ohne gelesenen Text.", screen(
        '<div style="background:var(--bad);color:#fff;padding:18px 20px"><div style="font:700 34px var(--font-head);text-transform:var(--case)">Passt nicht</div><div>Halal nein · Vegetarisch nein</div></div>'
        + title("Waldbeer-Fruchtgummi") + rule("var(--rule2)") + fussnoten + button("Nächstes Produkt"))),
], {"sichtbar": {"Farbwelt": "anders", "Schrift": "anders", "Formen": "anders", "Symbole": "anders", "Startanordnung": "anders", "Wortwahl": "anders"},
    "aufbau": {"a Hauptelement": "anders (angestrichene Zutatenliste statt Note 0–100)", "b Anordnung": "anders (Urteil, Liste, Fußnoten statt Bild, Note, Nachteile/Vorteile)",
               "c Diagrammart": "anders (Textmarker + Fußnoten statt Farbpunkt-Skala)", "d Hauptknopf": "anders (zwei Knöpfe unten: Hersteller fragen / Nächstes statt Alternativen)",
               "e Gruppierung": "anders (nach Ernährungsweise und Zutat statt Nährwert)", "f Aufteilung": "anders (kein Alternativen-Bildschirm, Lexikon über Fußnote)"},
    "markenzeichen": ["Textmarker-Anstreichung in der echten Zutatenliste", "Fußnoten 1–3 mit Grund je Zutat"]})

# ---------- Verlauf ----------
def tally(n, c):
    return f'<span style="color:var(--{c});font:700 18px var(--font-head);letter-spacing:2px">{"|" * n}</span>'
rows_all = ("".join(f'<div style="display:flex;gap:10px;padding:9px 20px;border-bottom:1px var(--ls) var(--line);align-items:baseline">'
                    f'<span style="width:44px;font-size:12px;color:var(--mute)">{d}</span><div style="flex:1"><b>{n}</b>{"<div style=\"font-size:12px;color:var(--mute)\">" + s + "</div>" if s else ""}</div>{verdict_word(w, c, 12)}</div>'
                    for d, n, s, w, c in [("heute", "Waldbeer-Fruchtgummi", "Hersteller gefragt · wartet", "passt nicht", "bad"), ("gestern", "Nuss-Müsliriegel", "nicht ganz gelesen", "unvollständig", "warn"),
                                         ("12.12.", "Haferkekse Zimt", "", "nichts Fragliches", "ok"), ("9.12.", "Rahmjoghurt Vanille", "E471", "fraglich", "warn"), ("5.12.", "Salami-Pizza", "Schwein", "passt nicht", "bad")]))
screen_set("Verlauf", [
    V("verl-yuka", "So macht es der Marktführer (Yuka)", "Liste aller gescannten Produkte mit Bild, Name, Marke und Note mit Farbpunkt; oben eine Suche. " + YUKA_NOTE, yuka(
        '<div style="padding:6px 20px;font:700 28px system-ui">Verlauf</div><div style="margin:4px 20px;padding:10px;border-radius:10px;background:#f2f2f2;color:#888">Suchen</div>' + "".join(
            f'<div style="display:flex;align-items:center;gap:12px;padding:10px 20px;border-bottom:1px solid #eee"><div style="width:46px;height:46px;background:#eee;border-radius:8px"></div><div style="flex:1"><b>{n}</b><div style="color:#888;font-size:12px">Beispielmarke</div></div>{ydot(c)}<b>{s}</b></div>'
            for n, s, c in [("Fruchtgummi", "12", YR), ("Haferkekse", "68", YG), ("Joghurt", "45", YO), ("Pizza", "20", YR), ("Gemüsebrühe", "74", YG)]), "Verlauf"), "marktfuehrer"),
    V("verl-strich", "Strichliste und Datumsspalte", "Oben eine Strichliste je Urteil (zugleich Filter), darunter eine Tabelle mit Datumsspalte, Name und Urteilswort; offene Herstellerfragen stehen als Zeile „wartet“.", screen(
        title("Verlauf", "7 geprüft · 1 Antwort offen") + rule()
        + '<div style="display:flex;padding:0 20px;gap:0">' + "".join(
            f'<div style="flex:1;{"border-left:var(--rule2) var(--ls) var(--line);padding-left:10px" if i else ""}">{tally(n, c)}<div style="font:700 11px var(--font-head);text-transform:uppercase;letter-spacing:.08em">{w}</div></div>'
            for i, (n, w, c) in enumerate([(2, "passt nicht", "bad"), (2, "fraglich", "warn"), (3, "nichts Fragliches", "ok")])) + "</div>"
        + rule("var(--rule2)", "10px 20px 0") + rows_all, tabs("Verlauf"))),
    V("verl-wartet", "Antworten zuerst mit Zählleiste", "Oben der Kasten „Warten auf Antwort“ mit Eintragen und Erinnern, darunter eine Zählleiste je Urteil (zugleich Filter) und die Tabelle mit Datumsspalte und Urteilswort.", screen(
        title("Verlauf") + '<div style="margin:12px 20px;border:var(--rule2) var(--ls) var(--line);border-top:var(--rule) var(--ls) var(--line);padding:10px 12px"><b>Warten auf Antwort · 1</b><div style="font-size:14px">Waldbeer-Fruchtgummi · seit 1 Tag</div><div style="margin-top:6px;font-weight:700"><u>Antwort eintragen</u> &nbsp;·&nbsp; <u>Erinnern</u></div></div>'
        + '<div style="display:flex;padding:0 20px">' + "".join(
            f'<div style="flex:1;{"border-left:var(--rule2) var(--ls) var(--line);padding-left:10px" if i else ""}"><div style="font:700 30px/1 var(--font-head);color:var(--{c})">{n}</div><div style="font:700 11px var(--font-head);text-transform:uppercase;letter-spacing:.08em">{w}</div></div>'
            for i, (n, w, c) in enumerate([(2, "passt nicht", "bad"), (2, "fraglich", "warn"), (3, "nichts Fragliches", "ok")])) + "</div>"
        + rule("var(--rule2)", "10px 20px 0") + rows_all, tabs("Verlauf")), "empfehlung"),
    V("verl-kalender", "Einkaufstage", "Verlauf nach Einkaufstagen gebündelt: je Tag eine Zeile mit kleinen Strichen pro Produkt; Tippen öffnet den Tag.", screen(
        title("Einkäufe") + rule() + "".join(f'<div style="display:flex;align-items:center;padding:12px 20px;border-bottom:1px var(--ls) var(--line)"><b style="width:90px">{d}</b><div style="flex:1">{"".join(tally(1, c) for c in cs)}</div><span style="color:var(--mute)">{len(cs)} ›</span></div>'
                                             for d, cs in [("Heute", ["bad", "ok"]), ("Gestern", ["warn"]), ("12.12.", ["ok", "ok", "warn"]), ("5.12.", ["bad"])]), tabs("Verlauf"))),
    V("verl-regal", "Gemerkt-Regal", "Gemerkte Produkte als Regalbrett mit Namensschildern, darunter der zeitliche Verlauf; schön zum Wiederfinden im Laden.", screen(
        title("Mein Regal") + '<div style="margin:12px 20px;border-bottom:var(--rule) var(--ls) var(--line);display:flex;gap:8px;padding-bottom:6px">' + "".join(
            f'<div style="flex:1;border:1px var(--ls) var(--line);border-bottom:4px solid var(--{c});padding:8px 6px;font-size:12px;font-weight:700;height:70px">{n}</div>' for n, c in [("Haferkekse", "ok"), ("Gemüsebrühe", "ok"), ("Schoko-Riegel", "warn")]) + "</div>"
        + label("Zuletzt") + rows_all, tabs("Verlauf"))),
], {"sichtbar": {"Farbwelt": "anders", "Schrift": "anders", "Formen": "anders", "Symbole": "anders", "Startanordnung": "anders", "Wortwahl": "anders"},
    "aufbau": {"a Hauptelement": "anders (Warte-Kasten + Tabelle mit Datumsspalte statt Liste mit Produktbild)", "b Anordnung": "anders (offene Herstellerfragen oben statt Suche)",
               "c Diagrammart": "anders (Zählleiste je Urteil statt Farbpunkt-Note)", "d Hauptknopf": "gleich (keiner, Tippen auf Zeile)",
               "e Gruppierung": "anders (offene Herstellerfragen als eigener Zustand)", "f Aufteilung": "gleich (eigener Reiter Verlauf)"},
    "markenzeichen": ["Kasten „Warten auf Antwort“ mit Erinnern", "Zählleiste je Urteil als Filter"]})

# ---------- Profil ----------
def box(on):
    return f'<span style="display:inline-flex;width:22px;height:22px;border:2px solid var(--fg);align-items:center;justify-content:center;font:800 16px var(--font);flex:none">{"×" if on else ""}</span>'
diets = [("Halal", "Schwein, Alkohol, Herkunft tierischer Stoffe", True), ("Koscher", "nur unpassende Zutaten; Siegel nötig", False), ("Vegetarisch", "kein Fleisch, Fisch, Gelatine", True), ("Vegan", "nichts vom Tier", False)]
screen_set("Profil", [
    V("prof-yuka", "So macht es der Marktführer (Yuka)", "Konto-Seite mit Anmeldung, Premium-Werbung oben und persönlichen Warnungen (nur Premium). " + YUKA_NOTE, yuka(
        '<div style="padding:6px 20px;font:700 28px system-ui">Profil</div><div style="margin:6px 20px;padding:14px;border-radius:12px;background:#f2f2f2"><b>Anmelden</b><div style="color:#888;font-size:13px">E-Mail · Passwort</div></div>'
        '<div style="margin:8px 20px;border-radius:12px;background:#2E9E5B;color:#fff;padding:16px"><b>Premium</b><div style="font-size:13px">Suche, Offline-Modus, persönliche Warnungen</div></div>'
        '<div style="padding:8px 20px;font-weight:700">Persönliche Warnungen</div>' + "".join(f'<div style="display:flex;justify-content:space-between;padding:10px 20px;border-bottom:1px solid #eee"><span>{n}</span><span style="color:#aaa">Premium</span></div>' for n in ["Palmöl", "Gluten", "Laktose"]), "Profil"), "marktfuehrer"),
    V("prof-formular", "Prüfauftrag als Formular", "Kein Konto: ein kurzes Formular „Ich prüfe für“ mit Ankreuzfeldern und Erklärung, Strenge als Zweiwahl, Zeile „Sprache“ und ein ehrlicher Satz, was auf dem iPhone bleibt.", screen(
        title("Prüfauftrag", "gilt für jedes Foto") + rule() + label("Ich prüfe für")
        + "".join(f'<div style="display:flex;gap:12px;padding:9px 20px;border-bottom:1px var(--ls) var(--line)">{box(on)}<div><b>{n}</b><div style="font-size:12px;color:var(--mute)">{s}</div></div></div>' for n, s, on in diets)
        + rule("var(--rule2)", "12px 20px 6px") + label("Strenge")
        + '<div style="display:flex;margin:6px 20px;border:2px solid var(--fg)"><div style="flex:1;text-align:center;padding:8px;background:var(--ac);color:var(--onac);font-weight:700">Üblich</div><div style="flex:1;text-align:center;padding:8px">Streng</div></div>'
        + '<div style="padding:0 20px 6px;font-size:13px">Streng: auch Zutaten mit unklarer Herkunft (z. B. E471) gelten als „passt nicht“.</div>'
        + '<div style="display:flex;justify-content:space-between;padding:12px 20px;border-bottom:1px var(--ls) var(--line)"><b>Abo</b><span style="color:var(--mute)">10 Prüfungen gratis ›</span></div>'
        + '<div style="display:flex;justify-content:space-between;padding:12px 20px;border-bottom:1px var(--ls) var(--line)"><b>Sprache</b><span style="color:var(--mute)">Wie das iPhone ›</span></div>'
        + '<div style="padding:10px 20px;font-size:12px;color:var(--mute)">Prüfauftrag und Verlauf bleiben auf diesem iPhone. Zur Auswertung geht nur das Foto.</div>', tabs("Profil")), "empfehlung"),
    V("prof-satz", "Ein Satz zum Ausfüllen", "Das ganze Profil als ein Satz mit Lücken („Ich esse halal und vegetarisch, übliche Auslegung“); jede Lücke ist antippbar.", screen(
        title("Profil") + '<div style="padding:30px 20px;font:700 30px/1.35 var(--font-head);text-transform:var(--case)">Ich esse <u style="text-decoration-color:var(--hl);text-decoration-thickness:6px">halal</u> und <u style="text-decoration-color:var(--hl);text-decoration-thickness:6px">vegetarisch</u>, <u style="text-decoration-color:var(--hl);text-decoration-thickness:6px">übliche</u> Auslegung.</div>'
        + rule() + '<div style="display:flex;justify-content:space-between;padding:12px 20px"><b>Sprache</b><span style="color:var(--mute)">Wie das iPhone ›</span></div>', tabs("Profil"))),
    V("prof-zettel", "Einkaufszettel", "Profil sieht aus wie ein Einkaufszettel mit durchgestrichenen Zutaten, die nicht in Frage kommen (Schwein, Gelatine …); sehr anschaulich.", screen(
        title("Nicht für mich") + rule() + "".join(f'<div style="padding:8px 20px;font-size:18px;border-bottom:1px var(--ls) var(--line)"><s style="text-decoration-thickness:2px">{z}</s> <span style="font-size:12px;color:var(--mute)">{w}</span></div>'
                                                  for z, w in [("Schweinefleisch", "halal"), ("Gelatine", "halal, vegetarisch"), ("Alkohol im Aroma", "halal"), ("Karmin", "vegetarisch")]) + button("Ernährungsweise ändern", ghost=True), tabs("Profil"))),
    V("prof-liste", "Kurze Einstellungsliste", "Alles auf einer kurzen Seite als Liste mit Wert rechts; Details öffnen sich erst beim Tippen.", screen(
        title("Profil") + rule() + "".join(f'<div style="display:flex;justify-content:space-between;padding:12px 20px;border-bottom:1px var(--ls) var(--line)"><b>{a}</b><span style="color:var(--mute)">{b} ›</span></div>'
                                           for a, b in [("Ich achte auf", "Halal, Vegetarisch"), ("Strenge", "Üblich"), ("Einzelne Themen", "3"), ("Sprache", "Wie das iPhone"), ("Abo", "10 Prüfungen gratis")]), tabs("Profil"))),
], {"sichtbar": {"Farbwelt": "anders", "Schrift": "anders", "Formen": "anders", "Symbole": "anders", "Startanordnung": "anders", "Wortwahl": "anders"},
    "aufbau": {"a Hauptelement": "anders (Formular Prüfauftrag statt Konto + Premium-Werbung)", "b Anordnung": "anders (Ernährungsweise zuerst, kein Konto)",
               "c Diagrammart": "gleich (keine)", "d Hauptknopf": "anders (keine Werbefläche, Ankreuzfelder)",
               "e Gruppierung": "anders (alles zum Prüfen auf einer Seite)", "f Aufteilung": "gleich (eigener Reiter Profil)"},
    "markenzeichen": ["Ankreuz-Formular „Ich prüfe für“", "Satz, was auf dem iPhone bleibt"]})

# ---------- Bewertung (Claude, Nachtrag 17:15 Gewichte A25 B20 C15 D10 E20 F10) ----------
W = {"A": .25, "B": .20, "C": .15, "D": .10, "E": .20, "F": .10}
BEW = {  # Claude-Bewertung je Variante (Marktführer wird nicht bewertet, nie gebaut)
    "start-etikett": dict(A=5, B=5, C=5, D=4, E=5, F=4), "start-frage": dict(A=4, B=5, C=4, D=3, E=4, F=5), "start-zeitung": dict(A=3, B=3, C=4, D=2, E=5, F=3), "start-sucher": dict(A=5, B=4, C=4, D=5, E=2, F=4),
    "erg-markiert": dict(A=5, B=4, C=5, D=4, E=5, F=4), "erg-stempel": dict(A=4, B=3, C=4, D=3, E=4, F=3), "erg-spalten": dict(A=4, B=4, C=5, D=3, E=4, F=3), "erg-band": dict(A=5, B=5, C=3, D=4, E=2, F=5),
    "verl-strich": dict(A=4, B=5, C=5, D=4, E=5, F=4), "verl-wartet": dict(A=4, B=4, C=5, D=4, E=4, F=5), "verl-kalender": dict(A=3, B=4, C=4, D=2, E=4, F=4), "verl-regal": dict(A=3, B=3, C=4, D=3, E=3, F=3),
    "prof-formular": dict(A=5, B=5, C=5, D=4, E=4, F=5), "prof-satz": dict(A=4, B=4, C=4, D=2, E=5, F=2), "prof-zettel": dict(A=3, B=4, C=3, D=2, E=5, F=3), "prof-liste": dict(A=4, B=4, C=4, D=5, E=2, F=5),
}
# Zweiter Bewerter: Claude-Unter-Agent ohne Vorwissen (blind, 14.12.2026), Punkte wörtlich übernommen
ZWEIT = {
    "start-etikett": dict(A=5, B=4, C=5, D=5, E=4, F=4), "start-frage": dict(A=4, B=5, C=4, D=4, E=4, F=5), "start-zeitung": dict(A=3, B=3, C=4, D=2, E=5, F=2), "start-sucher": dict(A=5, B=3, C=4, D=4, E=2, F=4),
    "erg-markiert": dict(A=5, B=4, C=5, D=4, E=5, F=4), "erg-stempel": dict(A=3, B=2, C=3, D=3, E=4, F=2), "erg-spalten": dict(A=4, B=4, C=4, D=4, E=4, F=3), "erg-band": dict(A=5, B=5, C=3, D=5, E=3, F=5),
    "verl-strich": dict(A=4, B=4, C=5, D=4, E=4, F=4), "verl-wartet": dict(A=5, B=5, C=5, D=5, E=4, F=5), "verl-kalender": dict(A=2, B=3, C=3, D=2, E=5, F=4), "verl-regal": dict(A=4, B=4, C=4, D=4, E=4, F=3),
    "prof-formular": dict(A=5, B=4, C=5, D=5, E=4, F=4), "prof-satz": dict(A=3, B=5, C=3, D=2, E=5, F=2), "prof-zettel": dict(A=3, B=2, C=4, D=2, E=5, F=4), "prof-liste": dict(A=4, B=5, C=4, D=5, E=2, F=5),
}
def summe(p):
    return round(sum(p[k] * W[k] for k in W), 2)
for b in B:
    for v in b["varianten"]:
        if v["key"] in BEW:
            c, z = BEW[v["key"]], ZWEIT[v["key"]]
            v["bewertung"] = {"claude": dict(c, summe=summe(c)), "zweitpruefer": dict(z, summe=summe(z)), "mittel": round((summe(c) + summe(z)) / 2, 2)}
    best = max((v for v in b["varianten"] if "bewertung" in v), key=lambda v: (v["bewertung"]["mittel"], v["bewertung"]["claude"]["A"]))
    assert best["marke"] == "empfehlung", (b["titel"], best["key"])

frage = {
    "id": "zutatenklar-entwuerfe", "projekt": "zutatenklar", "art": "entscheidung",
    "frage": "Zutatenklar (Fassung 2, eigenständig): Grundstil und Variante je Bildschirm. Oben den Stil wählen, alle Bildschirme färben sich um. Je Bildschirm eine Nachzeichnung, wie es Yuka macht (nur zum Vergleich).",
    "warum": "Neu nach den Vorgaben vom 14.12. (eigene Stilwelten, klarer Abstand zu Yuka, kein KI-Look). Platz 1 wird nach der Abstimmung mit Astra gebaut und gilt als vorab freigegeben; alle anderen Entwürfe bleiben austauschbar.",
    "stile": [{k: s[k] for k in ("name", "marke", "inspiration", "text", "fonts", "vars", "formensprache")} for s in STILE],
    "bildschirme": [{"titel": b["titel"], "abstand": b["abstand"], "varianten": [{k: v[k] for k in v if k != "key"} | {"bild_repo": f"Apps/Zutatenklar/entwuerfe/bilder2/{v['key']}.png", "zweig": "claude/zutatenklar-leitbild"} for v in b["varianten"]]} for b in B],
    "optionen": ["Empfehlungen übernehmen (Stil „Zutatenverzeichnis“, je Bildschirm die Empfehlung)", "Ich wähle anders (bitte im Feld „Eigene Antwort“)", "Ich schaue es mir später an"],
    "empfehlung": 0, "prio": 2, "status": "offen", "quelle": "Apps/Zutatenklar/entwuerfe/gen_frage2.py (Zweig claude/zutatenklar-leitbild)", "erstellt": "2026-12-14T15:40:00Z",
}

def page(stil_index=None, only=None):
    css = "".join(f'.s{i}{{{";".join(f"{k}:{v}" for k, v in s["vars"].items())}}}' for i, s in enumerate(STILE))
    fonts = "".join(s["fonts"] for s in STILE)
    btns = "".join(f'<label><input type="radio" name="st" value="{i}" {"checked" if s["marke"] else ""} onchange="document.getElementById(\'w\').className=\'s\'+this.value"> {H.escape(s["name"])}{" (Empfehlung)" if s["marke"] else ""}</label> ' for i, s in enumerate(STILE))
    secs = "".join(f'<h2>{b["titel"]}</h2><div class="g">' + "".join(
        f'<figure id="{v["key"]}"><div class="ph">{v["html"]}</div><figcaption><b>{"So macht es der Marktführer · " if v["marke"] == "marktfuehrer" else "Empfehlung · " if v["marke"] == "empfehlung" else ""}{H.escape(v["name"])}</b>'
        + (f' · {v["bewertung"]["mittel"]} P.' if "bewertung" in v else "") + f'<br>{H.escape(v["text"])}</figcaption></figure>'
        for v in b["varianten"]) + "</div>" for b in B)
    return (f'<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Zutatenklar Auswahl 2</title>{fonts}'
            f'<style>{css}body{{margin:0;padding:16px;font:14px system-ui;background:#ddd}}.g{{display:flex;flex-wrap:wrap;gap:18px}}figure{{margin:0;width:300px}}.ph{{width:300px;height:649px;overflow:hidden;box-shadow:0 0 0 6px #222;border-radius:30px}}.ph>div{{transform:scale(.769);transform-origin:0 0}}figcaption{{font-size:12px;margin-top:8px}}</style></head>'
            f'<body><h1>Zutatenklar: Grundstil und Varianten (Fassung 2)</h1><p>{btns}</p><div id="w" class="s0">{secs}</div></body></html>')

if __name__ == "__main__":
    out = sys.argv[1]
    json.dump(frage, open(out, "w"), ensure_ascii=False, indent=1)
    print(out, "Varianten:", sum(len(b["varianten"]) for b in B))
    open("auswahl2.html", "w").write(page())
    # Einzelseiten zum Abfotografieren: je Variante in jedem Stil
    raw = {"stile": [{"name": s["name"], "vars": s["vars"], "fonts": s["fonts"]} for s in STILE], "varianten": [{"key": v["key"], "html": v["html"]} for b in B for v in b["varianten"]]}
    json.dump(raw, open("/tmp/claude-0/s/045701115426/scratchpad/zk_raw.json", "w"), ensure_ascii=False)
