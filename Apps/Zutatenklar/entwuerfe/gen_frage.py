# Entwurfs-Frage nach koordination/SOLL.md Nachtrag 15:40 (cznay1): 5 Grundstile, je Bildschirm 5 Varianten.
# python3 gen_frage.py <ziel.json>  → Frage-Datei; zusätzlich auswahl.html (Vorschau mit Stil-Umschalter) in diesem Ordner.
import json, sys, html as H

STILE = [
    {"name": "Klar und kühl", "marke": "empfehlung",
     "text": "Weiß mit kräftigem Kobaltblau und gelbem Akzent: im grellen Supermarktlicht am besten lesbar, sachlich wie ein Prüfgerät, neutral für alle Ernährungsweisen ohne religiöse Farbsignale.",
     "fonts": '<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;800&display=swap" rel="stylesheet">',
     "vars": {"--bg": "#FFFFFF", "--fg": "#0B1B3F", "--mute": "#5A6782", "--ac": "#1F4FD8", "--ac2": "#FFC414", "--card": "#F1F4FB", "--line": "#DCE3F2",
              "--radius": "12px", "--font": "Inter, system-ui, sans-serif", "--font-head": "Inter, system-ui, sans-serif", "--onac": "#FFFFFF",
              "--ok": "#16804A", "--warn": "#B97800", "--bad": "#C62828"}},
    {"name": "Nacht-Etikett", "marke": "",
     "text": "Tiefes Anthrazit mit Bernstein: edel und ruhig, schont abends die Augen und lässt die drei Stufenfarben besonders klar leuchten.",
     "fonts": '<link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;600;700&display=swap" rel="stylesheet">',
     "vars": {"--bg": "#0E1116", "--fg": "#F3F4F6", "--mute": "#9AA3B2", "--ac": "#FFB020", "--ac2": "#7C9CFF", "--card": "#1A1F28", "--line": "#2A3140",
              "--radius": "14px", "--font": "'Space Grotesk', system-ui, sans-serif", "--font-head": "'Space Grotesk', system-ui, sans-serif", "--onac": "#14110A",
              "--ok": "#3DDC84", "--warn": "#FFB020", "--bad": "#FF5A5F"}},
    {"name": "Fröhlich-bunt", "marke": "",
     "text": "Magenta und Himmelblau mit runden Formen: freundlich für Familien und junge Käufer, macht das Prüfen im Laden leicht und nicht ängstlich.",
     "fonts": '<link href="https://fonts.googleapis.com/css2?family=Rubik:wght@400;600;800&display=swap" rel="stylesheet">',
     "vars": {"--bg": "#FFFFFF", "--fg": "#1D1340", "--mute": "#6B6390", "--ac": "#E4007C", "--ac2": "#00A3E0", "--card": "#F6F0FF", "--line": "#E7DDFB",
              "--radius": "22px", "--font": "Rubik, system-ui, sans-serif", "--font-head": "Rubik, system-ui, sans-serif", "--onac": "#FFFFFF",
              "--ok": "#119C5A", "--warn": "#E08A00", "--bad": "#E0263A"}},
    {"name": "Grafisch-flach", "marke": "",
     "text": "Schwarz-weiß mit Signalrot, harte Kanten und Schreibmaschinen-Schrift: wirkt wie ein amtlicher Prüfstempel, sehr direkt, gut für Vielprüfer.",
     "fonts": '<link href="https://fonts.googleapis.com/css2?family=Archivo+Black&family=IBM+Plex+Mono:wght@400;600&display=swap" rel="stylesheet">',
     "vars": {"--bg": "#FFFFFF", "--fg": "#000000", "--mute": "#444444", "--ac": "#FF3B1F", "--ac2": "#000000", "--card": "#FFFFFF", "--line": "#000000",
              "--radius": "0px", "--font": "'IBM Plex Mono', ui-monospace, monospace", "--font-head": "'Archivo Black', system-ui, sans-serif", "--onac": "#FFFFFF",
              "--ok": "#0A8F3C", "--warn": "#D98200", "--bad": "#FF3B1F"}},
    {"name": "Hell-minimal Violett", "marke": "",
     "text": "Sehr helles Grau mit Violett und feinen Linien: ruhig wie ein Labor-Befund, viel Weißraum, für Menschen, die genau nachlesen wollen.",
     "fonts": '<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;600;700&display=swap" rel="stylesheet">',
     "vars": {"--bg": "#F6F7FB", "--fg": "#1B1A2E", "--mute": "#6E6C86", "--ac": "#5B3FD6", "--ac2": "#FF7A59", "--card": "#FFFFFF", "--line": "#E4E3EE",
              "--radius": "8px", "--font": "'DM Sans', system-ui, sans-serif", "--font-head": "'DM Sans', system-ui, sans-serif", "--onac": "#FFFFFF",
              "--ok": "#1E8E5A", "--warn": "#C98200", "--bad": "#D93636"}},
]

# ---------- Bausteine (nur CSS-Variablen, inline) ----------
def screen(body, tabbar=""):
    return ('<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.4 var(--font);box-sizing:border-box">'
            '<div style="display:flex;justify-content:space-between;padding:14px 26px 6px;font-weight:600;font-size:14px"><span>9:41</span><span>▮▮▮ ◔</span></div>'
            + body + tabbar + "</div>")

def h1(t, sub=""):
    s = f'<div style="padding:6px 20px 10px"><div style="font:800 30px/1.1 var(--font-head)">{t}</div>'
    if sub: s += f'<div style="color:var(--mute);font-size:14px;margin-top:4px">{sub}</div>'
    return s + "</div>"

def card(inner, pad="14px 16px", extra=""):
    return f'<div style="background:var(--card);border:1px solid var(--line);border-radius:var(--radius);margin:8px 16px;padding:{pad};{extra}">{inner}</div>'

def dot(c, size=10):
    return f'<span style="display:inline-block;width:{size}px;height:{size}px;border-radius:50%;background:var(--{c});flex:none"></span>'

def word(t, c):
    return f'<span style="color:var(--{c});font-weight:700;font-size:13px">{t}</span>'

def row(name, sub, c, w, icon="▦"):
    return (f'<div style="display:flex;align-items:center;gap:12px;padding:10px 0;border-bottom:1px solid var(--line)">'
            f'<div style="width:42px;height:42px;border-radius:var(--radius);background:var(--line);display:flex;align-items:center;justify-content:center;flex:none">{icon}</div>'
            f'<div style="flex:1;min-width:0"><div style="font-weight:600">{name}</div><div style="color:var(--mute);font-size:12px">{sub}</div></div>{dot(c)}{word(w, c)}</div>')

def btn(t, ghost=False):
    st = "background:transparent;color:var(--ac);border:2px solid var(--ac)" if ghost else "background:var(--ac);color:var(--onac);border:2px solid var(--ac)"
    return f'<div style="{st};border-radius:var(--radius);padding:13px;margin:8px 16px;text-align:center;font-weight:700">{t}</div>'

def chip(t, on=False):
    st = "background:var(--ac);color:var(--onac)" if on else "background:var(--card);color:var(--fg);border:1px solid var(--line)"
    return f'<span style="display:inline-block;{st};border-radius:999px;padding:5px 11px;font-size:12px;font-weight:600;margin:3px 4px 0 0">{t}</span>'

def tabs(active, names=("Prüfen", "Verlauf", "Lexikon", "Profil"), center=True, icons=("⌗", "◷", "▤", "◯")):
    items = []
    for i, (n, ic) in enumerate(zip(names, icons)):
        if center and i == 2:
            items.append('<div style="flex:1;display:flex;justify-content:center"><div style="width:58px;height:58px;margin-top:-22px;border-radius:var(--radius);background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center;font-size:26px">⧉</div></div>')
        col = "var(--ac)" if n == active else "var(--mute)"
        items.append(f'<div style="flex:1;text-align:center;color:{col};font-size:11px;font-weight:{700 if n == active else 500}"><div style="font-size:20px">{ic}</div>{n}</div>')
    return '<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);border-top:1px solid var(--line);display:flex;padding-top:10px">' + "".join(items) + "</div>"

def sec(t):
    return f'<div style="padding:12px 20px 2px;color:var(--mute);font-size:12px;font-weight:700;letter-spacing:.04em">{t}</div>'

YUKA_NOTE = "Nachzeichnung zum Vergleich nach Hilfeseiten, App-Store-Beschreibung und Testberichten (Reiternamen bis zur Video-Auswertung geschätzt); wird nie gebaut."
LEAD_TABS = dict(names=("Verlauf", "Suche", "Scannen", "Profil"), center=False, icons=("☰", "⌕", "▣", "◯"))

B = []
def screen_set(titel, varianten):
    assert len(varianten) == 5 and sum(v["marke"] == "marktfuehrer" for v in varianten) == 1 and sum(v["marke"] == "empfehlung" for v in varianten) == 1
    B.append({"titel": titel, "varianten": varianten})

def V(name, text, html, marke=""):
    return {"name": name, "text": text, "html": html, "marke": marke}

# ---------- Startseite ----------
recent = card(row("Waldbeer-Fruchtgummi", "heute", "bad", "passt nicht", "🍬") + row("Haferkekse Zimt", "gestern", "ok", "nichts Fragliches", "🍪"), pad="2px 14px")
screen_set("Startseite", [
    V("So macht es der Marktführer (Yuka)", "Öffnet direkt im Kamerabild; Barcode in den Rahmen halten, darunter die Reiterleiste. " + YUKA_NOTE, screen(
        '<div style="position:absolute;inset:0;background:#222"></div>'
        '<div style="position:relative;color:#fff;text-align:center;padding:30px 20px 0;font:700 18px var(--font-head)">Barcode scannen</div>'
        '<div style="position:relative;margin:70px 50px 0;height:180px;border:4px solid var(--ac);border-radius:var(--radius)"></div>'
        '<div style="position:relative;color:#ddd;text-align:center;margin-top:16px;font-size:13px">Produkt fehlt? Fotos von Vorderseite, Zutaten und Nährwerten senden</div>',
        tabs("Scannen", **LEAD_TABS)), "marktfuehrer"),
    V("Kamera-Fläche oben", "Statt Barcode die Zutatenliste: eine große Fläche öffnet mit einem Tipp die Kamera, darunter Profil, E-Nummer-Suche und zuletzt geprüft – alles ohne Wechsel.", screen(
        h1("Prüfen") +
        '<div style="margin:4px 16px;border-radius:var(--radius);background:var(--ac);color:var(--onac);padding:18px">'
        '<div style="font:800 22px/1.2 var(--font-head)">Was steht wirklich drin?</div><div style="opacity:.85;font-size:13px;margin:4px 0 12px">Zutatenliste fotografieren – auch Importware, kein Barcode nötig.</div>'
        '<div style="border:2px dashed currentColor;border-radius:var(--radius);height:120px;display:flex;flex-direction:column;align-items:center;justify-content:center;font-weight:700"><div style="font-size:38px">⌗</div>Zutaten prüfen</div></div>'
        + card('<div style="color:var(--mute);font-size:12px;font-weight:700">DEIN PROFIL</div>' + chip("Halal", True) + chip("Vegetarisch", True) + chip("Übliche Auslegung"))
        + card('<span style="color:var(--mute)">⌕ z. B. E471 oder Gelatine</span>') + sec("ZULETZT GEPRÜFT") + recent, tabs("Prüfen")), "empfehlung"),
    V("Profil-Zentrale", "Oben groß, wofür geprüft wird, und ein breiter Prüfknopf; die Suche ist als eigener Reiter ausgelagert.", screen(
        h1("Hallo!", "Du prüfst für") + card('<div style="display:flex;gap:8px">' + "".join(
            f'<div style="flex:1;text-align:center;padding:10px 4px;border-radius:var(--radius);background:var(--bg);border:2px solid {"var(--ac)" if on else "var(--line)"}"><div style="font-size:22px">{ic}</div><div style="font-size:12px;font-weight:700">{n}</div></div>'
            for n, ic, on in [("Halal", "☾", True), ("Koscher", "✡", False), ("Vegetarisch", "❦", True), ("Vegan", "✿", False)]) + "</div>")
        + btn("⌗  Zutatenliste fotografieren") + sec("OFFENE FRAGEN AN HERSTELLER") + card(row("Schoko-Riegel", "gefragt vor 3 Tagen", "warn", "fraglich", "🍫"), pad="2px 14px")
        + sec("ZULETZT") + recent, tabs("Prüfen")).replace("☾", "①").replace("✡", "②").replace("❦", "③").replace("✿", "④")),
    V("Sucher mit Leiste", "Die Kamera füllt die obere Hälfte schon live; darunter eine Leiste mit Profil und Suche – nah am Marktführer, aber für Zutatenlisten.", screen(
        '<div style="margin:6px 16px;height:360px;border-radius:var(--radius);background:var(--fg);position:relative">'
        '<div style="position:absolute;inset:40px 30px 70px;border:3px solid var(--ac2);border-radius:var(--radius)"></div>'
        '<div style="position:absolute;left:0;right:0;bottom:14px;display:flex;justify-content:center"><div style="width:60px;height:60px;border-radius:50%;border:4px solid var(--bg);background:var(--ac)"></div></div></div>'
        + card(chip("Halal", True) + chip("Vegetarisch", True) + '<span style="float:right;color:var(--mute);margin-top:6px">⌕ E-Nummer</span>')
        + sec("ZULETZT") + recent, tabs("Prüfen"))),
    V("Liste zuerst", "Der Start ist der Verlauf mit schwebendem Kamera-Knopf; gut für Vielprüfer, Neue sehen aber zuerst eine leere Liste.", screen(
        h1("Zutatenklar", "7 Prüfungen · 1 Frage offen") + card(row("Waldbeer-Fruchtgummi", "heute", "bad", "passt nicht", "🍬") + row("Haferkekse Zimt", "gestern", "ok", "nichts Fragliches", "🍪")
        + row("Schoko-Riegel", "vor 3 Tagen", "warn", "fraglich", "🍫") + row("Salami-Pizza", "5.12.", "bad", "passt nicht", "🍕"), pad="2px 14px")
        + '<div style="position:absolute;right:22px;bottom:104px;width:64px;height:64px;border-radius:50%;background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center;font-size:28px">⌗</div>',
        tabs("Prüfen", center=False))),
])

# ---------- Ergebnis ----------
groups = (sec("DARAUF ACHTEN · 3") + card(
    "".join(f'<div style="display:flex;gap:10px;align-items:flex-start;padding:8px 0;border-bottom:1px solid var(--line)">{dot(c)}<div style="flex:1"><b>{n}</b><div style="color:var(--mute);font-size:12px">{w}</div></div>›</div>'
            for n, w, c in [("Gelatine", "Weil meist vom Schwein oder Rind · Tabelle", "bad"), ("E120 Karmin", "Aus Schildläusen · wird unterschiedlich gesehen", "bad"), ("E471", "Herkunft nicht angegeben · Frage an Hersteller", "warn")]), pad="2px 14px")
    + card(f'<div style="display:flex;align-items:center;gap:10px">{dot("ok")}<b style="flex:1">Nichts Fragliches für dein Profil</b><span style="color:var(--mute)">9 ›</span></div>'))
screen_set("Ergebnis", [
    V("So macht es der Marktführer (Yuka)", "Produktbild und Name, daneben eine Note von 0 bis 100 mit Farbpunkt und Wort, darunter „Nachteile“ und „Vorteile“ mit Werten. " + YUKA_NOTE, screen(
        '<div style="display:flex;gap:14px;padding:10px 20px"><div style="width:96px;height:96px;background:var(--line);border-radius:var(--radius)"></div><div><div style="font:700 19px var(--font-head)">Waldbeer-Fruchtgummi</div><div style="color:var(--mute)">Beispielmarke</div>'
        f'<div style="display:flex;align-items:center;gap:8px;margin-top:10px">{dot("bad", 18)}<b style="font-size:20px">12/100</b><span style="color:var(--mute)">Schlecht</span></div></div></div>'
        + sec("NACHTEILE") + card("".join(f'<div style="display:flex;justify-content:space-between;padding:8px 0;border-bottom:1px solid var(--line)"><span>{n}</span><span>{v} {dot(c)}</span></div>' for n, v, c in [("Zusatzstoffe", "2 riskant", "bad"), ("Zucker", "46 g", "bad"), ("Kalorien", "343 kcal", "warn")]), pad="2px 14px")
        + sec("VORTEILE") + card(f'<div style="display:flex;justify-content:space-between;padding:8px 0"><span>Fett</span><span>0,1 g {dot("ok")}</span></div>', pad="2px 14px")
        + btn("Bessere Alternativen ansehen", ghost=True)), "marktfuehrer"),
    V("Großes Urteil, zwei Gruppen", "Statt Punktzahl ein Wort je Ernährungsweise, dann „Darauf achten“ mit Grund und eingeklappt alles Unauffällige; Frage an den Hersteller statt Alternativen.", screen(
        h1("Waldbeer-Fruchtgummi", "Beispielmarke · 12 Zutaten · ganz gelesen")
        + f'<div style="margin:4px 16px;border-radius:var(--radius);border:2px solid var(--bad);padding:14px 16px;display:flex;gap:14px;align-items:center"><div style="font-size:40px;color:var(--bad)">⊗</div><div><div style="font:800 24px var(--font-head);color:var(--bad)">Passt nicht</div><div style="color:var(--mute);font-size:13px">Geprüft für: Halal · Vegetarisch</div></div></div>'
        + groups + '<div style="color:var(--mute);font-size:12px;padding:4px 20px">Kein religiöses Urteil. Nur ein Siegel belegt halal oder koscher.</div>'
        + '<div style="position:absolute;left:0;right:0;bottom:18px">' + btn("⌗ Nächstes Produkt") + "</div>"), "empfehlung"),
    V("Kacheln je Ernährungsweise", "Je Ernährungsweise eine Kachel nebeneinander, darunter der gelesene Text mit markierten Zutaten zum Abgleich mit der Packung.", screen(
        h1("Waldbeer-Fruchtgummi", "Beispielmarke") + '<div style="display:flex;gap:10px;margin:4px 16px">' + "".join(
            f'<div style="flex:1;background:var(--card);border:1px solid var(--line);border-top:5px solid var(--bad);border-radius:var(--radius);padding:12px"><div style="color:var(--mute);font-size:11px;font-weight:700">{n}</div><div style="font:800 18px var(--font-head);color:var(--bad)">Passt nicht</div><div style="color:var(--mute);font-size:12px">{k}</div></div>'
            for n, k in [("HALAL", "1 Zutat"), ("VEGETARISCH", "2 Zutaten")]) + "</div>" + sec("GELESENER TEXT")
        + card('Glukosesirup, Zucker, <mark style="background:var(--bad);color:var(--onac);padding:0 3px">Gelatine</mark>, Citronensäure, Fruchtsaftkonzentrat, <mark style="background:var(--bad);color:var(--onac);padding:0 3px">Karmin</mark>, Carnaubawachs, <mark style="background:var(--warn);color:var(--onac);padding:0 3px">E471</mark>, Aroma', extra="line-height:1.8")
        + btn("✉ Frage an den Hersteller"), tabs("Verlauf"))),
    V("Ampelband oben", "Ein schmales Farbband ganz oben zeigt sofort das Urteil; darunter nur die Zutaten mit Grund – sehr knapp, für schnelle Blicke im Laden.", screen(
        '<div style="background:var(--bad);color:var(--onac);padding:16px 20px"><div style="font:800 26px var(--font-head)">Passt nicht</div><div style="opacity:.9">Halal ✕ · Vegetarisch ✕</div></div>'
        + h1("Waldbeer-Fruchtgummi") + groups + btn("✉ Frage an den Hersteller", ghost=True))),
    V("Eine Ernährungsweise je Reiter", "Oben Umschalter je Profil, darunter das Urteil nur für dieses Profil mit fertiger Herstellerfrage; klar, aber mehr Tipps.", screen(
        h1("Waldbeer-Fruchtgummi") + '<div style="display:flex;gap:6px;margin:0 16px">' + chip("Halal", True) + chip("Vegetarisch") + "</div>"
        + card(f'<div style="color:var(--bad);font:800 24px var(--font-head)">✕ Passt nicht</div><div style="color:var(--mute)">für Halal · 1 Zutat</div>')
        + card('<b>Gelatine</b><div style="color:var(--mute);font-size:13px">Meist vom Schwein oder Rind; Herkunft nicht angegeben.</div>')
        + card('<div style="font-size:13px">„Guten Tag, aus welchem Tier stammt die Gelatine in Ihrem Waldbeer-Fruchtgummi?“</div><div style="color:var(--ac);font-weight:700;margin-top:8px">Kopieren · Teilen · Erinnern</div>'), tabs("Verlauf"))),
])

# ---------- Verlauf ----------
rows_all = (row("Waldbeer-Fruchtgummi", "heute · ✉ gefragt", "bad", "passt nicht", "🍬") + row("Nuss-Müsliriegel", "gestern · nicht ganz gelesen", "warn", "unvollständig", "🥣")
            + row("Haferkekse Zimt", "12.12.", "ok", "nichts Fragliches", "🍪") + row("Rahmjoghurt Vanille", "9.12.", "warn", "fraglich", "🥛") + row("Salami-Pizza", "5.12.", "bad", "passt nicht", "🍕"))
screen_set("Verlauf", [
    V("So macht es der Marktführer (Yuka)", "Liste aller gescannten Produkte mit Bild, Name, Marke und Note mit Farbpunkt, oben eine Suche; unbegrenzt nur im Abo. " + YUKA_NOTE, screen(
        h1("Verlauf") + card('<span style="color:var(--mute)">⌕ Im Verlauf suchen</span>') + card("".join(
            f'<div style="display:flex;align-items:center;gap:12px;padding:10px 0;border-bottom:1px solid var(--line)"><div style="width:46px;height:46px;background:var(--line);border-radius:var(--radius)"></div><div style="flex:1"><b>{n}</b><div style="color:var(--mute);font-size:12px">Beispielmarke</div></div>{dot(c)}<b>{s}</b></div>'
            for n, s, c in [("Fruchtgummi", "12", "bad"), ("Haferkekse", "68", "ok"), ("Joghurt", "45", "warn"), ("Pizza", "20", "bad"), ("Gemüsebrühe", "74", "ok")]), pad="2px 14px"),
        tabs("Verlauf", **LEAD_TABS)), "marktfuehrer"),
    V("Liste mit Punkt und Wort", "Wort statt Note, Filter oben (Gemerkt, Warten auf Antwort, Einkaufsliste); offene Herstellerfragen fallen sofort auf.", screen(
        h1("Verlauf", "7 Prüfungen · 2 gemerkt") + '<div style="padding:0 16px">' + chip("Alle", True) + chip("Gemerkt") + chip("Warten auf Antwort · 1") + chip("Einkaufsliste") + "</div>"
        + card(rows_all, pad="2px 14px"), tabs("Verlauf")), "empfehlung"),
    V("Nach Tagen gegliedert", "Kasten „Warten auf Antwort“ oben, darunter Heute / Gestern / Diese Woche; übersichtlich, aber länger zu scrollen.", screen(
        h1("Verlauf") + card('<b>⏳ Warten auf Antwort · 1</b><div style="color:var(--mute);font-size:13px">Schoko-Riegel · seit 3 Tagen · <span style="color:var(--ac);font-weight:700">Antwort eintragen</span></div>', extra="border-color:var(--ac2)")
        + sec("HEUTE") + card(row("Waldbeer-Fruchtgummi", "3 Zutaten auffällig", "bad", "passt nicht", "🍬"), pad="2px 14px") + sec("GESTERN")
        + card(row("Nuss-Müsliriegel", "nicht ganz gelesen", "warn", "unvollständig", "🥣"), pad="2px 14px") + sec("DIESE WOCHE")
        + card(row("Haferkekse Zimt", "alles unauffällig", "ok", "nichts Fragliches", "🍪"), pad="2px 14px"), tabs("Verlauf"))),
    V("Regal-Kacheln", "Gemerkte Produkte als große Kacheln mit Farbrand, der zeitliche Verlauf darunter; schön zum Wiederfinden im Laden.", screen(
        h1("Mein Regal") + '<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:10px;margin:4px 16px">' + "".join(
            f'<div style="background:var(--card);border:1px solid var(--line);border-bottom:5px solid var(--{c});border-radius:var(--radius);padding:12px 6px;text-align:center"><div style="font-size:26px">{e}</div><div style="font-size:12px;font-weight:700">{n}</div></div>'
            for e, n, c in [("🍬", "Fruchtgummi", "bad"), ("🍪", "Haferkekse", "ok"), ("🥛", "Joghurt", "warn"), ("🍫", "Schoko", "ok"), ("🍲", "Brühe", "ok"), ("＋", "merken", "line")]) + "</div>"
        + sec("ZULETZT") + card(row("Salami-Pizza", "5.12.", "bad", "passt nicht", "🍕"), pad="2px 14px"), tabs("Verlauf"))),
    V("Zähler je Stufe", "Drei große Zähler (passt nicht, fraglich, nichts Fraglich) dienen als Filter; gut für den Überblick, Einzelnes rückt nach unten.", screen(
        h1("Verlauf") + '<div style="display:flex;gap:8px;margin:0 16px">' + "".join(
            f'<div style="flex:1;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:10px;text-align:center"><div style="font:800 26px var(--font-head);color:var(--{c})">{n}</div><div style="font-size:11px;color:var(--mute)">{w}</div></div>'
            for n, w, c in [(2, "passt nicht", "bad"), (2, "fraglich", "warn"), (3, "nichts Fragliches", "ok")]) + "</div>" + card(rows_all, pad="2px 14px"), tabs("Verlauf"))),
])

# ---------- Profil ----------
def tog(on):
    return f'<div style="width:46px;height:28px;border-radius:14px;background:{"var(--ac)" if on else "var(--line)"};position:relative;flex:none"><div style="position:absolute;top:3px;{"right" if on else "left"}:3px;width:22px;height:22px;border-radius:50%;background:var(--bg)"></div></div>'
diets = [("Halal", "Schwein, Alkohol, Herkunft tierischer Stoffe", True), ("Koscher", "nur unpassende Zutaten, Siegel nötig", False), ("Vegetarisch", "kein Fleisch, Fisch, Gelatine", True), ("Vegan", "nichts vom Tier", False)]
screen_set("Profil", [
    V("So macht es der Marktführer (Yuka)", "Konto-Seite mit Anmeldung, Premium-Werbung oben und Einstellungen für persönliche Warnungen (nur Premium). " + YUKA_NOTE, screen(
        h1("Profil") + card('<b>Anmelden / Konto</b><div style="color:var(--mute);font-size:13px">E-Mail-Adresse · Passwort</div>')
        + '<div style="margin:8px 16px;border-radius:var(--radius);background:var(--ac);color:var(--onac);padding:16px"><b>Premium</b><div style="font-size:13px;opacity:.9">Suche, Offline-Modus, persönliche Warnungen</div></div>'
        + sec("PERSÖNLICHE WARNUNGEN") + card("".join(f'<div style="display:flex;justify-content:space-between;padding:8px 0;border-bottom:1px solid var(--line)"><span>{n} 🔒</span>{tog(False)}</div>' for n in ["Palmöl", "Gluten", "Laktose"]), pad="2px 14px")
        + sec("ALLGEMEIN") + card("Hilfe · Datenschutz · Sprache", extra="color:var(--mute)"), tabs("Profil", **LEAD_TABS)), "marktfuehrer"),
    V("Einstellungsliste mit Sprache", "Kein Konto: Ernährungsweisen als Schalter mit Erklärung, Strenge, eigene Zeile „Sprache“ und ein ehrlicher Satz, was auf dem iPhone bleibt.", screen(
        h1("Profil") + sec("ICH ACHTE AUF") + card("".join(f'<div style="display:flex;align-items:center;gap:10px;padding:8px 0;border-bottom:1px solid var(--line)"><div style="flex:1"><b>{n}</b><div style="color:var(--mute);font-size:12px">{s}</div></div>{tog(on)}</div>' for n, s, on in diets), pad="2px 14px")
        + sec("STRENGE") + card('<div style="display:flex;background:var(--bg);border-radius:var(--radius);padding:3px"><div style="flex:1;text-align:center;padding:7px;border-radius:var(--radius);background:var(--ac);color:var(--onac);font-weight:700">Üblich</div><div style="flex:1;text-align:center;padding:7px">Streng</div></div>')
        + sec("SPRACHE") + card('<div style="display:flex;justify-content:space-between"><b>Sprache</b><span style="color:var(--mute)">Wie das iPhone ›</span></div>')
        + '<div style="color:var(--mute);font-size:12px;padding:4px 20px">Dein Profil, deine Prüfungen und dein Verlauf bleiben auf deinem iPhone.</div>', tabs("Profil")), "empfehlung"),
    V("Kacheln und Sprach-Chips", "Ernährungsweisen als 2×2-Kacheln, alle acht Sprachen als Chips direkt sichtbar; schnell, aber voller.", screen(
        h1("Dein Prüfprofil") + '<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin:4px 16px">' + "".join(
            f'<div style="border-radius:var(--radius);padding:14px;{"background:var(--ac);color:var(--onac)" if on else "background:var(--card);border:1px solid var(--line)"}"><b>{"✓ " if on else ""}{n}</b><div style="font-size:12px;opacity:.8">{"aktiv" if on else "aus"}</div></div>' for n, s, on in diets) + "</div>"
        + sec("SPRACHE") + card("".join(chip(n, i == 0) for i, n in enumerate(["Wie das iPhone", "Deutsch", "English", "Français", "Español", "Italiano", "Português", "Nederlands", "Polski"]))), tabs("Profil"))),
    V("Fragebogen-Stil", "Jede Einstellung als klare Frage mit Antwortknöpfen; sehr verständlich für Neue, für Änderungen etwas umständlich.", screen(
        h1("Profil") + card('<b>Worauf achtest du?</b><div>' + "".join(chip(n, on) for n, s, on in diets) + "</div>") + card('<b>Wie streng?</b><div>' + chip("Übliche Auslegung", True) + chip("Streng") + "</div>")
        + card('<b>Alkohol als Trägerstoff im Aroma?</b><div>' + chip("Meiden", True) + chip("Ist in Ordnung") + "</div>") + card('<b>In welcher Sprache?</b><div>' + chip("Wie das iPhone", True) + chip("Andere …") + "</div>"), tabs("Profil"))),
    V("Kompakt mit Abschnitten", "Alles auf einer kurzen Seite: Profil-Zeile, Strenge, Sprache, Abzeichen; Details öffnen sich erst beim Tippen.", screen(
        h1("Profil") + card("".join(f'<div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:1px solid var(--line)"><b>{a}</b><span style="color:var(--mute)">{b} ›</span></div>'
                               for a, b in [("Ich achte auf", "Halal, Vegetarisch"), ("Strenge", "Üblich"), ("Einzelne Themen", "3"), ("Sprache", "Wie das iPhone"), ("Abzeichen", "4 von 6"), ("Abo", "10 Prüfungen gratis")]), pad="2px 14px"), tabs("Profil"))),
])

frage = {
    "id": "zutatenklar-entwuerfe", "projekt": "zutatenklar", "art": "entscheidung",
    "frage": "Zutatenklar: Welcher Grundstil und welche Variante je Bildschirm? Oben den Stil wählen – alle Bildschirme färben sich um. Je Bildschirm zeigt eine Variante, wie es der Marktführer Yuka macht (nur zum Vergleich).",
    "warum": "Gebaut wird mit den markierten Empfehlungen. Eine andere Wahl lässt sich jetzt noch ohne Mehraufwand umsetzen.",
    "stile": STILE, "bildschirme": B,
    "optionen": ["Empfehlungen übernehmen (Stil „Klar und kühl“, je Bildschirm die Empfehlung)", "Ich wähle anders (bitte im Feld „Eigene Antwort“, z. B. „Stil Nacht-Etikett, Ergebnis: Ampelband oben“)", "Ich schaue es mir später an"],
    "empfehlung": 0, "prio": 2, "status": "offen", "quelle": "Apps/Zutatenklar/entwuerfe/gen_frage.py (Zweig claude/zutatenklar-leitbild)", "erstellt": "2026-12-14T14:50:00Z",
}
if __name__ == "__main__":
    out = sys.argv[1]
    json.dump(frage, open(out, "w"), ensure_ascii=False, indent=1)
    sizes = [len(v["html"].encode()) for b in B for v in b["varianten"]]
    print(out, "Varianten:", len(sizes), "max Bytes:", max(sizes))
    # Vorschau mit Stil-Umschalter
    css = "".join(f'.s{i}{{{";".join(f"{k}:{v}" for k, v in s["vars"].items())}}}' for i, s in enumerate(STILE))
    fonts = "".join(s["fonts"] for s in STILE)
    btns = "".join(f'<label><input type="radio" name="st" value="{i}" {"checked" if s["marke"] else ""} onchange="document.getElementById(\'w\').className=\'s\'+this.value"> {H.escape(s["name"])}{" (Empfehlung)" if s["marke"] else ""}</label> ' for i, s in enumerate(STILE))
    secs = "".join(f'<h2>{b["titel"]}</h2><div class="g">' + "".join(
        f'<figure><div class="ph">{v["html"]}</div><figcaption><b>{"So macht es der Marktführer · " if v["marke"] == "marktfuehrer" else "Empfehlung · " if v["marke"] == "empfehlung" else ""}{H.escape(v["name"])}</b><br>{H.escape(v["text"])}</figcaption></figure>'
        for v in b["varianten"]) + "</div>" for b in B)
    page = (f'<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Zutatenklar Auswahl</title>{fonts}'
            f'<style>{css}body{{margin:0;padding:16px;font:14px system-ui;background:#eee}}.g{{display:flex;flex-wrap:wrap;gap:18px}}figure{{margin:0;width:300px}}.ph{{width:300px;height:649px;overflow:hidden;border-radius:30px;box-shadow:0 0 0 6px #222}}.ph>div{{transform:scale(.769);transform-origin:0 0}}figcaption{{font-size:12px;margin-top:8px}}</style></head>'
            f'<body><h1>Zutatenklar: Grundstil und Varianten</h1><p>{btns}</p><div id="w" class="s0">{secs}</div></body></html>')
    open("auswahl.html", "w").write(page)
