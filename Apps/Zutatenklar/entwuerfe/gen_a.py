# Satz A: eigene Entwürfe (Claude) für Zutatenklar, Fragmente für die Entwurfsseite (python3 gen_a.py > satzA.html)
INK = "#243B5A"; AMB = "#D99A2B"; G = "#2E8554"; Y = "#CC8C12"; R = "#BF2E26"
CSS = """<style>
.a-s{font:12.5px/1.35 -apple-system,system-ui,sans-serif;color:#1c2633;background:#f3f1ec;position:absolute;inset:0;overflow:hidden}
.a-s.dark{background:#10151c;color:#e8edf3}
.a-s *{box-sizing:border-box}
.a-sb{display:flex;justify-content:space-between;padding:10px 20px 4px;font-weight:600;font-size:11px}
.a-h{padding:4px 16px 8px}.a-h h1{font:600 24px/1.15 Georgia,'Times New Roman',serif;margin:0}.a-h p{margin:3px 0 0;color:#5f6b78;font-size:11.5px}
.dark .a-h p{color:#9aa7b4}
.a-card{background:#fff;margin:7px 12px;border-radius:14px;padding:11px 12px;box-shadow:0 2px 8px rgba(36,59,90,.08)}
.dark .a-card{background:#1b2430;box-shadow:none}
.a-hero{margin:6px 12px;border-radius:18px;padding:14px;background:linear-gradient(160deg,#2c4a70,#243B5A);color:#fff;position:relative}
.a-hero h2{font:600 19px/1.2 Georgia,serif;margin:0}.a-hero p{margin:4px 0 10px;opacity:.85;font-size:11.5px}
.a-vf{border:2px dashed rgba(255,255,255,.55);border-radius:12px;height:108px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;font-weight:600}
.a-vf i{font-style:normal;font-size:34px;line-height:34px}
.a-dot{display:inline-block;width:9px;height:9px;border-radius:50%;margin-right:6px;vertical-align:middle}
.a-chip{display:inline-block;border-radius:999px;padding:3px 9px;font-size:10.5px;font-weight:600;background:#e6e9ee;margin:2px 3px 0 0;color:#243B5A}
.a-chip.on{background:#243B5A;color:#fff}
.dark .a-chip{background:#27313e;color:#cfd8e3}
.a-row{display:flex;align-items:center;gap:9px}
.a-row .sp{flex:1}
.a-mut{color:#6b7785;font-size:10.5px}.dark .a-mut{color:#93a1af}
.a-th{width:34px;height:34px;border-radius:8px;background:#d9d3c5;flex:none;display:flex;align-items:center;justify-content:center;font-size:16px}
.a-word{font-size:10.5px;font-weight:700;border-radius:999px;padding:2px 8px}
.a-sec{padding:9px 16px 1px;font-size:10.5px;font-weight:700;color:#6b7785;text-transform:uppercase;letter-spacing:.05em}
.a-btn{display:block;text-align:center;background:linear-gradient(#2c4a70,#243B5A);color:#fff;border-radius:12px;padding:10px;margin:8px 12px;font-weight:600}
.a-tab{position:absolute;left:0;right:0;bottom:0;height:66px;background:#fff;border-top:1px solid #e1ddd3;display:flex;justify-content:space-around;align-items:flex-start;padding-top:8px;font-size:9.5px;color:#7a8592}
.dark .a-tab{background:#151c25;border-color:#253040}
.a-tab span{display:flex;flex-direction:column;align-items:center;gap:2px;width:56px}.a-tab .on{color:#243B5A;font-weight:700}.dark .a-tab .on{color:#9db8dc}
.a-tab i{font-style:normal;font-size:16px;line-height:18px}
.a-cam{width:50px;height:50px;border-radius:16px;background:linear-gradient(#2c4a70,#243B5A);color:#fff!important;font-size:22px!important;display:flex;align-items:center;justify-content:center;margin-top:-18px;box-shadow:0 4px 12px rgba(36,59,90,.35)}
.a-big{display:flex;gap:12px;align-items:center;margin:6px 12px;border-radius:14px;padding:13px 14px}
.a-big b{font:600 20px/1.15 Georgia,serif}
.a-big i{font-style:normal;font-size:34px;line-height:34px}
.a-li{display:flex;align-items:center;padding:8px 0;border-bottom:1px solid #eeeae2}.dark .a-li{border-color:#253040}
.a-li:last-child{border-bottom:0}
.a-tog{width:30px;height:18px;border-radius:9px;background:#243B5A;position:relative;flex:none}.a-tog:after{content:'';position:absolute;right:2px;top:2px;width:14px;height:14px;border-radius:50%;background:#fff}
.a-tog.off{background:#cfd4da}.a-tog.off:after{right:auto;left:2px}
.a-seg{display:flex;background:#e6e9ee;border-radius:9px;padding:2px;margin-top:6px}.a-seg span{flex:1;text-align:center;padding:5px;border-radius:7px;font-weight:600;font-size:11px}.a-seg .on{background:#fff;box-shadow:0 1px 3px rgba(0,0,0,.15)}
.a-mark{background:rgba(204,140,18,.18);color:#8a5d06;border-radius:4px;padding:0 3px}.a-mark.r{background:rgba(191,46,38,.15);color:#9b231d}
</style>"""
SB = '<div class="a-sb"><span>9:41</span><span>●●● ◔</span></div>'
M = []

def mock(screen, i, title, desc, body, dark=False):
    M.append(f'<figure class="mock" data-screen="{screen}" data-id="A{i}"><div class="phone"><div class="a-s{" dark" if dark else ""}">{SB}{body}</div></div>'
             f'<figcaption><b>A{i}</b> {title} – {desc}</figcaption></figure>')

def tab(active, dock=True):
    items = [("Prüfen", "⌗"), ("Verlauf", "◷"), ("cam", ""), ("Lexikon", "▤"), ("Profil", "◯")]
    out = []
    for n, ic in items:
        if n == "cam":
            if dock:
                out.append('<span><i class="a-cam">⧉</i></span>')
            continue
        out.append(f'<span class="{"on" if n == active else ""}"><i>{ic}</i>{n}</span>')
    bar = '<div class="a-tab">' + "".join(out) + "</div>"
    if not dock:
        bar += '<div style="position:absolute;right:16px;bottom:78px;width:52px;height:52px;border-radius:50%;background:#243B5A;color:#fff;display:flex;align-items:center;justify-content:center;font-size:22px;box-shadow:0 4px 14px rgba(0,0,0,.3)">⧉</div>'
    return bar

def word(text, col):
    return f'<span class="a-word" style="color:{col};background:{col}22">{text}</span>'

def row(icon, name, sub, col, w):
    return (f'<div class="a-li"><div class="a-th">{icon}</div><div style="margin-left:9px;flex:1"><b>{name}</b><div class="a-mut">{sub}</div></div>'
            f'<span class="a-dot" style="background:{col}"></span>{word(w, col)}</div>')

# --- Start ---
mock("start", 1, "Kamera-Fläche oben", "Die ganze dunkelblaue Fläche ist der Knopf: ein Tipp bis zur Kamera; darunter Profil, E-Nummer-Suche und zuletzt geprüft.",
     '<div class="a-h"><h1>Prüfen</h1></div>'
     '<div class="a-hero"><span style="position:absolute;right:14px;top:14px;width:10px;height:10px;border-radius:50%;background:#D99A2B"></span>'
     '<h2>Was steht wirklich drin?</h2><p>Zutatenliste fotografieren – auch Importware, kein Barcode nötig.</p>'
     '<div class="a-vf"><i>⌗</i>Zutaten prüfen</div><p style="margin:8px 0 0;font-size:10.5px">Noch 9 Prüfungen gratis</p></div>'
     '<div class="a-card"><div class="a-mut" style="font-weight:700">DEIN PROFIL</div><span class="a-chip on">Halal</span><span class="a-chip on">Vegetarisch</span><span class="a-chip">Übliche Auslegung</span></div>'
     '<div class="a-card a-row"><span style="flex:1;background:#f3f1ec;border-radius:8px;padding:7px 9px;color:#8a94a0">z. B. E471 oder Gelatine</span><b style="color:#243B5A">Suchen</b></div>'
     '<div class="a-sec">Zuletzt geprüft</div><div class="a-card" style="padding:2px 12px">'
     + row("🍬", "Waldbeer-Fruchtgummi", "heute", R, "passt nicht") + row("🥣", "Haferkekse Zimt", "gestern", G, "nichts Fragliches") + "</div>"
     + tab("Prüfen"))
mock("start", 2, "Start im Sucher", "Wie beim Leitbild öffnet die App direkt im Kamerabild; Profil und letzte Prüfung liegen als Leiste darüber.",
     '<div style="position:absolute;inset:0;background:linear-gradient(#3a3f45,#23272c)"></div>'
     '<div style="position:relative;color:#fff;padding:8px 16px"><b style="font:600 20px Georgia,serif">Zutatenliste ins Feld halten</b><div style="opacity:.8;font-size:11px">Auch Importware – kein Barcode nötig</div></div>'
     '<div style="position:relative;margin:16px 26px;height:250px;border:3px solid #D99A2B;border-radius:14px;display:flex;align-items:flex-end;justify-content:center;padding-bottom:10px;color:#fff;font-size:11px">Zutaten: Glukosesirup, Zucker, Gelatine, …</div>'
     '<div style="position:relative;display:flex;justify-content:center;margin-top:6px"><div style="width:64px;height:64px;border-radius:50%;border:4px solid #fff;background:#D99A2B"></div></div>'
     '<div style="position:absolute;left:12px;right:12px;bottom:76px;background:#fff;border-radius:12px;padding:8px 10px" class="a-row"><span class="a-chip on">Halal</span><span class="a-chip on">Vegetarisch</span><span class="sp"></span><span class="a-mut">E-Nummer ⌕</span></div>'
     + tab("Prüfen"))

# --- Ergebnis ---
mock("ergebnis", 1, "Großes Urteil, zwei Gruppen", "Oben ein Urteil in Farbe und Wort, darunter je Ernährungsweise eine Zeile, dann „Darauf achten“ und eingeklappt „Nichts Fragliches“.",
     '<div class="a-h" style="padding-top:2px"><p>‹ Verlauf</p><h1 style="font-size:20px">Waldbeer-Fruchtgummi</h1><p>Beispielmarke · 12 Zutaten · Liste ganz gelesen</p></div>'
     f'<div class="a-big" style="background:{R}1f;border:1.5px solid {R}66;color:{R}"><i>⊗</i><div><b>Passt nicht</b><div class="a-mut">Geprüft für: Halal · Vegetarisch</div></div></div>'
     f'<div class="a-card" style="padding:6px 12px"><div class="a-li"><span class="a-dot" style="background:{R}"></span><b style="flex:1">Halal</b>{word("passt nicht", R)}</div>'
     f'<div class="a-li"><span class="a-dot" style="background:{R}"></span><b style="flex:1">Vegetarisch</b>{word("passt nicht", R)}</div></div>'
     '<div class="a-sec">Darauf achten · 3</div><div class="a-card" style="padding:4px 12px">'
     f'<div class="a-li"><span class="a-dot" style="background:{R}"></span><div style="flex:1"><b>Gelatine</b><div class="a-mut">Weil meist vom Schwein oder Rind · Tabelle</div></div>›</div>'
     f'<div class="a-li"><span class="a-dot" style="background:{R}"></span><div style="flex:1"><b>E120 Karmin</b><div class="a-mut">Weil aus Schildläusen · wird unterschiedlich gesehen</div></div>›</div>'
     f'<div class="a-li"><span class="a-dot" style="background:{Y}"></span><div style="flex:1"><b>E471</b><div class="a-mut">Herkunft nicht angegeben · Frage an Hersteller</div></div>›</div></div>'
     f'<div class="a-card a-row"><span class="a-dot" style="background:{G}"></span><b style="flex:1">Nichts Fragliches für dein Profil</b><span class="a-mut">9 ›</span></div>'
     '<div class="a-mut" style="padding:2px 16px">Kein religiöses Urteil. Nur ein Siegel belegt halal oder koscher.</div>'
     '<div class="a-btn" style="position:absolute;left:0;right:0;bottom:10px">⧉ Nächstes Produkt</div>')
mock("ergebnis", 2, "Kacheln je Ernährungsweise", "Je Ernährungsweise eine eigene Kachel nebeneinander, darunter der gelesene Text mit farbig markierten Zutaten.",
     '<div class="a-h"><h1 style="font-size:20px">Waldbeer-Fruchtgummi</h1><p>Beispielmarke</p></div>'
     f'<div style="display:flex;gap:8px;margin:4px 12px"><div class="a-card" style="margin:0;flex:1;border-top:4px solid {R}"><div class="a-mut">HALAL</div><b style="color:{R};font:600 16px Georgia,serif">Passt nicht</b><div class="a-mut">1 Zutat</div></div>'
     f'<div class="a-card" style="margin:0;flex:1;border-top:4px solid {R}"><div class="a-mut">VEGETARISCH</div><b style="color:{R};font:600 16px Georgia,serif">Passt nicht</b><div class="a-mut">2 Zutaten</div></div></div>'
     '<div class="a-sec">Gelesener Text</div><div class="a-card" style="line-height:1.7">Glukosesirup, Zucker, <span class="a-mark r">Gelatine</span>, Säuerungsmittel: Citronensäure, Fruchtsaftkonzentrat (Waldbeere), <span class="a-mark r">Farbstoff: Karmin</span>, Überzugsmittel: Carnaubawachs, <span class="a-mark">Emulgator: E471</span>, Aroma</div>'
     '<div class="a-btn">✉ Frage an den Hersteller</div><div class="a-mut" style="padding:0 16px">Kein religiöses Urteil.</div>' + tab("Verlauf"))

# --- Menü ---
mock("menue", 1, "Leiste mit Kamera-Knopf", "Vier Reiter, in der Mitte der Kamera-Knopf; die Kamera nimmt bis zu drei Fotos auf: Liste, Rest der Liste, Siegel.",
     '<div style="position:absolute;inset:0;background:#1d2228"></div>'
     '<div style="position:relative;color:#fff;padding:6px 16px"><b>Foto 1 von 3: Zutatenliste</b><div style="opacity:.75;font-size:11px">Liste ganz ins Bild, gerade halten</div></div>'
     '<div style="position:relative;margin:12px 24px;height:250px;border:2px solid rgba(255,255,255,.7);border-radius:12px"></div>'
     '<div style="position:relative;display:flex;gap:8px;justify-content:center">'
     '<span class="a-chip on">① Liste</span><span class="a-chip" style="background:#2b333c;color:#cfd8e3">② Rest</span><span class="a-chip" style="background:#2b333c;color:#cfd8e3">③ Siegel</span></div>'
     '<div style="position:relative;display:flex;justify-content:center;margin-top:12px"><div style="width:62px;height:62px;border-radius:50%;border:4px solid #fff;background:#D99A2B"></div></div>'
     + tab("Prüfen"))
mock("menue", 2, "Schwebender Knopf", "Klassische Leiste mit vier Reitern und rundem Kamera-Knopf rechts unten über dem Inhalt (bisherige Oberfläche).",
     '<div class="a-h"><h1>Verlauf</h1></div><div class="a-card" style="padding:2px 12px">'
     + row("🍬", "Waldbeer-Fruchtgummi", "heute", R, "passt nicht") + row("🥣", "Haferkekse Zimt", "gestern", G, "nichts Fragliches")
     + row("🍫", "Schoko-Riegel", "vor 14 Tagen", Y, "fraglich") + "</div>" + tab("Verlauf", dock=False))

# --- Verlauf ---
mock("verlauf", 1, "Liste mit Punkt und Wort", "Je Prüfung Bild, Name, Datum, farbiger Punkt und Wort; Filter oben, „Warten auf Antwort“ in Bernstein.",
     '<div class="a-h"><h1>Verlauf</h1><p>7 Prüfungen · 2 gemerkt</p></div>'
     '<div style="padding:0 12px"><span class="a-chip on">Alle</span><span class="a-chip">Gemerkt</span><span class="a-chip" style="background:#D99A2B33;color:#8a5d06">Warten auf Antwort · 1</span><span class="a-chip">Einkaufsliste</span></div>'
     '<div class="a-card" style="padding:2px 12px">'
     + row("🍬", "Waldbeer-Fruchtgummi", "heute · ✉ gefragt", R, "passt nicht") + row("🥣", "Nuss-Müsliriegel", "gestern · nicht ganz gelesen", Y, "nicht vollständig")
     + row("🍪", "Haferkekse Zimt", "12.12.", G, "nichts Fragliches") + row("🥛", "Rahmjoghurt Vanille", "9.12.", Y, "fraglich")
     + row("🍕", "Salami-Pizza", "5.12.", R, "passt nicht") + row("🍫", "Schoko-Riegel", "30.11. · Antwort da", G, "nichts Fragliches") + "</div>" + tab("Verlauf"))
mock("verlauf", 2, "Regal-Kacheln", "Gemerkte Produkte als Kacheln mit farbigem Rand, darunter der zeitliche Verlauf.",
     '<div class="a-h"><h1>Verlauf</h1></div><div class="a-sec">Gemerkt</div>'
     '<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:7px;margin:4px 12px">'
     + "".join(f'<div class="a-card" style="margin:0;padding:8px;border-bottom:4px solid {c};text-align:center"><div style="font-size:22px">{e}</div><div style="font-size:10px;font-weight:600">{n}</div></div>'
               for e, n, c in [("🍬", "Fruchtgummi", R), ("🍪", "Haferkekse", G), ("🥛", "Joghurt", Y), ("🍫", "Schoko-Riegel", G), ("🍲", "Gemüsebrühe", G), ("＋", "merken", "#ccc")])
     + '</div><div class="a-sec">Zuletzt</div><div class="a-card" style="padding:2px 12px">' + row("🥣", "Nuss-Müsliriegel", "gestern", Y, "nicht vollständig") + row("🍕", "Salami-Pizza", "5.12.", R, "passt nicht") + "</div>" + tab("Verlauf"))

# --- Profil ---
mock("profil", 1, "Einstellungsliste mit Sprache", "Ernährungsweisen als Schalter, Strenge, dann „Sprache: Wie das iPhone“; Zeile, was auf dem iPhone bleibt.",
     '<div class="a-h"><h1>Profil</h1></div><div class="a-sec">Ich achte auf</div><div class="a-card" style="padding:2px 12px">'
     + "".join(f'<div class="a-li"><div style="flex:1"><b>{n}</b><div class="a-mut">{s}</div></div><div class="a-tog{"" if on else " off"}"></div></div>'
               for n, s, on in [("Halal", "Schwein, Alkohol, Herkunft tierischer Stoffe", True), ("Koscher", "nur unpassende Zutaten, Siegel nötig", False), ("Vegetarisch", "kein Fleisch, Fisch, Gelatine", True), ("Vegan", "nichts vom Tier", False)])
     + '</div><div class="a-sec">Strenge</div><div class="a-card"><div class="a-seg"><span class="on">Übliche Auslegung</span><span>Streng</span></div></div>'
     '<div class="a-sec">Sprache</div><div class="a-card a-row"><b style="flex:1">Sprache</b><span class="a-mut">Wie das iPhone ›</span></div>'
     '<div class="a-mut" style="padding:2px 16px">Dein Profil, deine Prüfungen und dein Verlauf bleiben auf deinem iPhone.</div>' + tab("Profil"))
mock("profil", 2, "Sprachen offen gelistet", "Die neun Wahlmöglichkeiten direkt sichtbar mit Häkchen; Ernährungsweisen als Chips oben.",
     '<div class="a-h"><h1>Profil</h1></div><div class="a-card"><div class="a-mut" style="font-weight:700">ICH ACHTE AUF</div><span class="a-chip on">Halal</span><span class="a-chip">Koscher</span><span class="a-chip on">Vegetarisch</span><span class="a-chip">Vegan</span></div>'
     '<div class="a-sec">Sprache</div><div class="a-card" style="padding:2px 12px">'
     + "".join(f'<div class="a-li" style="padding:6px 0"><span style="flex:1">{n}</span>{"<b style=color:#243B5A>✓</b>" if i == 0 else ""}</div>'
               for i, n in enumerate(["Wie das iPhone", "Deutsch", "English", "Français", "Español", "Italiano", "Português", "Nederlands", "Polski"]))
     + "</div>" + tab("Profil"))

# --- Gesamtbild ---
mock("gesamt", 1, "Ruhig und hell", "Papierweißer Grund, Tintenblau für Knöpfe, Bernstein nur als kleiner Akzent; Überschriften mit Serifen wie ein Nachschlagewerk.",
     '<div class="a-h"><h1>Lexikon</h1><p>96 Einträge · ohne Netz und ohne Abo</p></div>'
     '<div class="a-card a-row"><span style="flex:1;color:#8a94a0">⌕ E-Nummer oder Zutat</span></div>'
     '<div class="a-card"><b style="font:600 16px Georgia,serif">E471 · Mono- und Diglyceride</b><div class="a-mut" style="margin:3px 0 7px">Emulgator · Herkunft pflanzlich oder tierisch</div>'
     f'<div class="a-li"><b style="flex:1">Halal</b>{word("fraglich", Y)}</div><div class="a-li"><b style="flex:1">Vegetarisch</b>{word("fraglich", Y)}</div>'
     '<div class="a-mut" style="margin-top:6px">Stand 12/2026 · Quelle: EU-Zusatzstoffliste, Einstufung Zutatenklar</div></div>'
     + tab("Lexikon"))
mock("gesamt", 2, "Dunkelmodus", "Dasselbe Ergebnis im Dunkelmodus: Stufenfarben bleiben lesbar, Tintenblau wird heller.",
     '<div class="a-h"><h1 style="font-size:20px">Haferkekse Zimt</h1><p>Beispielmarke · 7 Zutaten</p></div>'
     f'<div class="a-big" style="background:{G}2a;border:1.5px solid {G}88;color:#5fc48a"><i>✓</i><div><b>Nichts Fragliches gefunden</b><div class="a-mut">Geprüft für: Halal · Vegetarisch</div></div></div>'
     '<div class="a-card"><b>Nächster Schritt</b><div class="a-mut">Im Regal merken, um es beim nächsten Einkauf wiederzufinden.</div></div>'
     f'<div class="a-card a-row"><span class="a-dot" style="background:{G}"></span><b style="flex:1">Nichts Fragliches für dein Profil</b><span class="a-mut">7 ›</span></div>'
     '<div class="a-mut" style="padding:2px 16px">Kein religiöses Urteil. Nur ein Siegel belegt halal oder koscher.</div>' + tab("Verlauf"), dark=True)

print(CSS + "\n" + "\n".join(M))
