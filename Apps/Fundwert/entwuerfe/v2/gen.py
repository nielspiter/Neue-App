#!/usr/bin/env python3
"""Fundwert – Entwurfsrunde 2 (14.12.2026, Konto 2) nach SOLL.md-Nachträgen 15:40–18:15.

Erzeugt: stile.json (5 Grundstile), bildschirme.json (6 Bildschirme × 5 Varianten, statisches HTML nur mit CSS-Variablen),
vorschau.html (alle Bildschirme in einem Stil, umschaltbar). Bilder: render.py.
"""
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))

STILE = [
    {"id": "inventar", "name": "Inventarkarte", "marke": "empfehlung",
     "inspiration": "Museums-Inventarkarte und Karteikasten mit Reitern, Stempel „geschätzt“",
     "text": "Für Erben, Flohmarkt-Gänger und Sammler: Jedes Stück bekommt eine Karteikarte mit Inventar-Nummer wie im Museum. "
             "Kühles Karteikarton-Grau statt Creme, Tinte fast schwarz, Stempelrot nur für Wert und Stempel. Eckig, Haarlinien, "
             "Linienfelder wie ein Formular, Zahlen in Schreibmaschinen-Mono. Übernommen vom Thema: Karteikarte und Stempel; eigen: "
             "Wert-Lineal statt Zahl, Reiter-Register statt Kacheln. Kein Schatten, keine runden Karten.",
     "vars": {"--bg": "#E8ECEE", "--fg": "#14171C", "--mute": "#5B6470", "--ac": "#D0312D", "--ac2": "#1F3A93",
              "--card": "#F7F9FA", "--line": "#A9B3BC", "--radius": "0px", "--font": "'Archivo', sans-serif",
              "--font-head": "'Archivo', sans-serif", "--font-num": "'IBM Plex Mono', monospace", "--on-ac": "#FFFFFF"},
     "fonts": "https://fonts.googleapis.com/css2?family=Archivo:wght@400;600;800&family=IBM+Plex+Mono:wght@400;600&display=swap"},
    {"id": "losnummer", "name": "Losnummer", "marke": "",
     "inspiration": "Auktionskatalog: riesige Losnummern, Schwarz auf Weiß, Ausruf-Preis",
     "text": "Für Leute, die verkaufen wollen: wirkt wie ein Auktionskatalog. Reines Weiß, Schwarz, ein kräftiges Ultramarin. "
             "Bodoni-Ziffern sehr groß, Fließtext in Instrument Sans. Harte Trennlinien, viel Weißraum, keine Flächen-Karten.",
     "vars": {"--bg": "#FFFFFF", "--fg": "#0A0A0A", "--mute": "#6A6A6A", "--ac": "#2433E0", "--ac2": "#0A0A0A",
              "--card": "#FFFFFF", "--line": "#0A0A0A", "--radius": "0px", "--font": "'Instrument Sans', sans-serif",
              "--font-head": "'Bodoni Moda', serif", "--font-num": "'Bodoni Moda', serif", "--on-ac": "#FFFFFF"},
     "fonts": "https://fonts.googleapis.com/css2?family=Bodoni+Moda:opsz,wght@6..96,500;6..96,800&family=Instrument+Sans:wght@400;600&display=swap"},
    {"id": "vitrine", "name": "Vitrine bei Nacht", "marke": "",
     "inspiration": "Beleuchtete Museumsvitrine im dunklen Saal, Lichtkegel auf dem Stück",
     "text": "Für Sammler, die abends ihre Stücke durchsehen: dunkler Saal, das Stück im Lichtkegel, Lichtgelb als einziger Akzent. "
             "Syne für Titel (breit, eigen), Manrope für Text. Dünne Rahmen statt Flächen, Lichtkegel als wiederkehrendes Zeichen.",
     "vars": {"--bg": "#0D0F14", "--fg": "#ECEAE4", "--mute": "#8E939C", "--ac": "#F5CF47", "--ac2": "#7FA7FF",
              "--card": "#151922", "--line": "#2C3340", "--radius": "2px", "--font": "'Manrope', sans-serif",
              "--font-head": "'Syne', sans-serif", "--font-num": "'Syne', sans-serif", "--on-ac": "#0D0F14"},
     "fonts": "https://fonts.googleapis.com/css2?family=Syne:wght@600;800&family=Manrope:wght@400;600&display=swap"},
    {"id": "preisschild", "name": "Preisschild", "marke": "",
     "inspiration": "Flohmarkt-Klebepunkte und Anhängeschilder mit Lochöse",
     "text": "Für den Flohmarkt am Samstagmorgen: Weiß mit Neonpink-Klebepunkten, Anhängeschilder mit Loch, Preise wie mit Edding. "
             "Bricolage Grotesque für Titel, Rubik für Text. Runde Punkte nur als Preisetikett, sonst gerade Kanten.",
     "vars": {"--bg": "#FBFBF8", "--fg": "#1A1A1A", "--mute": "#6E6E6E", "--ac": "#FF2E88", "--ac2": "#FFB000",
              "--card": "#FFFFFF", "--line": "#1A1A1A", "--radius": "6px", "--font": "'Rubik', sans-serif",
              "--font-head": "'Bricolage Grotesque', sans-serif", "--font-num": "'Bricolage Grotesque', sans-serif", "--on-ac": "#FFFFFF"},
     "fonts": "https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:wght@600;800&family=Rubik:wght@400;600&display=swap"},
    {"id": "messschieber", "name": "Messschieber", "marke": "",
     "inspiration": "Restaurierungswerkstatt: Millimeterpapier, Messschieber, Lupe",
     "text": "Für Genaue, die nachmessen und vergleichen: Millimeterpapier-Raster, Kobaltblau wie Zeichentusche, Messschieber-Gelb für Markierungen. "
             "Red Hat Display und Red Hat Mono. Maßlinien und Teilstriche als Schmuck, Zahlen mit Einheit.",
     "vars": {"--bg": "#F1F4F7", "--fg": "#10223A", "--mute": "#5A6B80", "--ac": "#0B4FCC", "--ac2": "#E8B400",
              "--card": "#FFFFFF", "--line": "#9DB2CC", "--radius": "3px", "--font": "'Red Hat Display', sans-serif",
              "--font-head": "'Red Hat Display', sans-serif", "--font-num": "'Red Hat Mono', monospace", "--on-ac": "#FFFFFF"},
     "fonts": "https://fonts.googleapis.com/css2?family=Red+Hat+Display:wght@400;700;900&family=Red+Hat+Mono:wght@400;600&display=swap"},
]

BASE = ("*{box-sizing:border-box;margin:0;padding:0}.s{width:390px;height:844px;overflow:hidden;position:relative;background:var(--bg);"
        "color:var(--fg);font:15px/1.35 var(--font)}.h{font-family:var(--font-head)}.n{font-family:var(--font-num)}.m{color:var(--mute)}"
        ".ac{color:var(--ac)}.b{font-weight:700}.sb{height:44px;display:flex;justify-content:space-between;padding:14px 22px 0;font:600 14px var(--font)}"
        ".hl{border-top:1px solid var(--line)}")


def svg_item(kind, w=64, h=64, col="var(--fg)"):
    """Gezeichnete Platzhalter statt Fotos (keine echten Stücke)."""
    p = {
        "teller": f'<ellipse cx="32" cy="32" rx="28" ry="28" fill="none" stroke="{col}" stroke-width="2"/><ellipse cx="32" cy="32" rx="17" ry="17" fill="none" stroke="{col}" stroke-width="1"/><path d="M32 18c4 5 4 9 0 14-4-5-4-9 0-14z" fill="{col}" opacity=".5"/>',
        "vase": f'<path d="M24 6h16v6c0 4 10 10 10 26 0 14-8 20-18 20S14 52 14 38c0-16 10-22 10-26z" fill="none" stroke="{col}" stroke-width="2"/><path d="M18 34h28" stroke="{col}"/>',
        "uhr": f'<circle cx="32" cy="34" r="22" fill="none" stroke="{col}" stroke-width="2"/><path d="M32 34V20M32 34l9 6" stroke="{col}" stroke-width="2"/><path d="M28 8h8v4h-8z" fill="{col}"/>',
        "stuhl": f'<path d="M18 6v52M46 6v52M18 34h28M18 6h28M22 14h20M22 22h20" stroke="{col}" stroke-width="2" fill="none"/>',
        "leuchter": f'<path d="M32 10v40M20 58h24M26 50h12M14 22c0 10 36 10 36 0" stroke="{col}" stroke-width="2" fill="none"/><path d="M12 14h4v8h-4zM48 14h4v8h-4zM30 4h4v6h-4z" fill="{col}"/>',
    }[kind]
    return f'<svg width="{w}" height="{h}" viewBox="0 0 64 64">{p}</svg>'


ICON = {
    "start": '<path d="M4 11l8-7 8 7v9H4z" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "fragen": '<path d="M4 5h16v11H9l-5 4z" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "kasten": '<path d="M3 8h18v12H3zM6 4h12v4M9 13h6" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "profil": '<circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M4 21c1-5 15-5 16 0" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "cam": '<path d="M3 8h4l2-3h6l2 3h4v11H3z" fill="none" stroke="currentColor" stroke-width="1.8"/><circle cx="12" cy="13" r="3.5" fill="none" stroke="currentColor" stroke-width="1.8"/>',
}


def ic(name, size=22):
    return f'<svg width="{size}" height="{size}" viewBox="0 0 24 24">{ICON[name]}</svg>'


def dock(active, kind="eigen"):
    """Menüleiste. kind=eigen: Kern-Leiste mit eckigem Mittelknopf (Stempel); marktfuehrer: runder schwebender Knopf."""
    names = [("start", "Start"), ("fragen", "Fragen"), None, ("kasten", "Sammlung"), ("profil", "Profil")]
    if kind == "marktfuehrer":
        names = [("start", "Home"), ("fragen", "Helfer"), None, ("kasten", "Sammlung"), ("profil", "Einstell.")]
    cells = []
    for it in names:
        if it is None:
            if kind == "marktfuehrer":
                cells.append(f'<div style="width:64px;height:64px;border-radius:50%;background:var(--ac);color:var(--on-ac);display:flex;align-items:center;justify-content:center;margin-top:-30px;box-shadow:0 4px 12px rgba(0,0,0,.25)">{ic("cam",28)}</div>')
            else:
                cells.append(f'<div style="width:58px;height:46px;background:var(--fg);color:var(--bg);display:flex;align-items:center;justify-content:center;border-radius:var(--radius);outline:2px solid var(--ac);outline-offset:2px">{ic("cam",26)}</div>')
            continue
        k, t = it
        on = k == active
        col = "var(--ac)" if on else "var(--mute)"
        bar = 'border-top:3px solid var(--ac);' if (on and kind != "marktfuehrer") else 'border-top:3px solid transparent;'
        cells.append(f'<div style="{bar}padding-top:6px;width:62px;text-align:center;color:{col};font:600 10px var(--font)">{ic(k)}<div>{t}</div></div>')
    return (f'<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);border-top:1px solid var(--line);'
            f'display:flex;justify-content:space-around;align-items:flex-start;padding:0 6px">{"".join(cells)}</div>')


def lineal(lo, hi, flo=None, w=330, scale=(0, 200)):
    """Markenzeichen 2: Wert-Lineal (Spanne auf einer Skala mit Teilstrichen, Flohmarkt-Preis als Dreieck)."""
    a, b = scale
    x = lambda v: 10 + (v - a) / (b - a) * (w - 20)
    ticks = "".join(f'<path d="M{x(v):.0f} 22v{8 if v % 50 == 0 else 4}" stroke="var(--fg)" stroke-width="1"/>' for v in range(a, b + 1, 10))
    labels = "".join(f'<text x="{x(v):.0f}" y="44" font-size="9" text-anchor="middle" fill="var(--mute)" font-family="var(--font-num)">{v}</text>' for v in range(a, b + 1, 50))
    band = f'<rect x="{x(lo):.0f}" y="10" width="{x(hi) - x(lo):.0f}" height="12" fill="var(--ac)"/>'
    f = ""
    if flo is not None:
        f = (f'<path d="M{x(flo):.0f} 8l-6-8h12z" fill="var(--fg)"/>'
             f'<text x="{x(flo) + 9:.0f}" y="7" font-size="9" fill="var(--fg)" font-family="var(--font-num)">Standpreis {flo} €</text>')
    return f'<svg width="{w}" height="48" viewBox="0 0 {w} 48"><path d="M10 22H{w - 10}" stroke="var(--fg)"/>{ticks}{band}{labels}{f}</svg>'


def stamp(t, rot=-6, size=11):
    return (f'<span style="display:inline-block;border:2px solid var(--ac);color:var(--ac);padding:2px 6px;font:700 {size}px var(--font-num);'
            f'letter-spacing:.08em;transform:rotate({rot}deg);text-transform:uppercase">{t}</span>')


def page(body, extra=""):
    return f'<style>{BASE}{extra}</style><div class="s"><div class="sb n"><span>9:41</span><span>●●● ▮</span></div>{body}</div>'


# ---------------------------------------------------------------- 1 Start
def start_mf():
    tiles = "".join(f'<div style="background:var(--card);border-radius:16px;padding:14px;box-shadow:0 2px 8px rgba(0,0,0,.08)"><div style="width:34px;height:34px;border-radius:50%;background:var(--ac);opacity:.85;margin-bottom:8px"></div><div class="b" style="font-size:13px">{t}</div><div class="m" style="font-size:11px">{s}</div></div>'
                    for t, s in [("Zustand prüfen", "Schritt für Schritt"), ("Marke finden", "Stempel lesen"), ("Wert-Tipps", "Was zählt"), ("Pflege", "Reinigen")])
    arts = "".join(f'<div style="min-width:150px;height:110px;border-radius:16px;background:var(--card);box-shadow:0 2px 8px rgba(0,0,0,.08);padding:10px"><div style="height:56px;border-radius:10px;background:var(--line);opacity:.5"></div><div class="b" style="font-size:12px;margin-top:6px">{t}</div></div>' for t in ["Porzellan erkennen", "Silber-Punzen"])
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Antik-Erkenner</div>'
         f'<div style="margin-top:12px;border-radius:20px;background:var(--ac);color:var(--on-ac);padding:22px;height:170px;position:relative">'
         f'<div class="h b" style="font-size:22px">Antiquität bestimmen</div><div style="opacity:.85;font-size:13px">Foto machen, Wert erfahren</div>'
         f'<div style="position:absolute;right:20px;bottom:20px;width:62px;height:62px;border-radius:50%;background:var(--on-ac);color:var(--ac);display:flex;align-items:center;justify-content:center">{ic("cam",30)}</div></div>'
         f'<div class="h b" style="margin:20px 0 10px;font-size:18px">Werkzeuge</div><div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">{tiles}</div>'
         f'<div class="h b" style="margin:20px 0 10px;font-size:18px">Grundwissen</div><div style="display:flex;gap:10px">{arts}</div></div>')
    return page(b + dock("start", "marktfuehrer"))


def start_p1():
    card = (f'<div style="position:relative;margin:0 16px">'
            f'<div style="position:absolute;left:14px;right:-4px;top:-14px;height:20px;border:1px solid var(--line);background:var(--card)"></div>'
            f'<div style="position:absolute;left:7px;right:2px;top:-7px;height:20px;border:1px solid var(--line);background:var(--card)"></div>'
            f'<div style="position:relative;background:var(--card);border:1px solid var(--fg);padding:12px 14px 10px">'
            f'<div style="display:flex;justify-content:space-between" class="n m"><span style="font-size:11px">INV. 0042 · 13.12.2026</span><span style="font-size:11px">Porzellan</span></div>'
            f'<div style="display:flex;gap:12px;margin-top:8px;align-items:center">{svg_item("teller",72,72)}'
            f'<div><div class="h" style="font:800 20px/1.1 var(--font-head)">Speiseteller, Zwiebelmuster</div>'
            f'<div class="m" style="font-size:12px;margin-top:3px">um 1900 · Sachsen · Bestimmung wahrscheinlich</div></div></div>'
            f'<div style="display:flex;align-items:baseline;gap:8px;margin-top:8px"><span class="n b ac" style="font-size:24px">80–140 €</span>{stamp("geschätzt")}</div>'
            f'<div style="margin-top:12px">{lineal(80, 140, 35)}</div></div></div>')
    rows = "".join(f'<div style="display:flex;align-items:center;gap:12px;padding:11px 0;border-bottom:1px solid var(--line)"><span class="n b" style="width:22px;height:22px;border:1px solid var(--fg);display:flex;align-items:center;justify-content:center;font-size:11px">{k}</span><span class="b" style="flex:1">{t}</span><span class="m n" style="font-size:11px">{s}</span></div>'
                   for k, t, s in [("A", "Flohmarkt-Preis prüfen", "Standpreis → Urteil"), ("B", "Möbel einschätzen", "mit Herrichten"), ("C", "Marke zeigen", "Boden, Punze"), ("D", "Zustand prüfen", "6 Punkte")])
    b = (f'<div style="padding:2px 16px 14px;display:flex;justify-content:space-between;align-items:baseline"><span class="h" style="font:800 26px var(--font-head);letter-spacing:-.02em">Fundwert</span><span class="n m" style="font-size:11px">Kasten: 23 Karten</span></div>'
         f'<div class="n m" style="padding:0 16px 18px;font-size:11px;letter-spacing:.06em">ZULETZT EINGEORDNET</div>{card}'
         f'<div style="margin:16px 16px 0;padding:14px;background:var(--fg);color:var(--bg);display:flex;align-items:center;gap:12px">{ic("cam",26)}<div><div class="b" style="font-size:16px">Neues Stück aufnehmen</div><div style="font-size:11px;opacity:.75">bis 4 Fotos · Boden und Marke helfen</div></div><span class="n" style="margin-left:auto;font-size:11px;opacity:.75">2 frei</span></div>'
         f'<div style="padding:16px 16px 0"><div class="n m" style="font-size:11px;letter-spacing:.06em;margin-bottom:2px">WERKZEUG</div>{rows}</div>')
    return page(b + dock("start"))


def start_v2():
    items = [("13.12.", "Speiseteller, Zwiebelmuster", "80–140 €", "teller"), ("09.12.", "Tischuhr, Messing", "120–260 €", "uhr"),
             ("02.12.", "Kerzenleuchter, versilbert", "25–60 €", "leuchter"), ("28.11.", "Bauernstuhl, Fichte", "60–150 €", "stuhl")]
    tl = "".join(f'<div style="display:flex;gap:12px;padding:10px 0"><div class="n m" style="width:44px;font-size:11px;padding-top:4px">{d}</div><div style="width:2px;background:var(--line)"></div>{svg_item(k,44,44)}<div style="flex:1"><div class="b">{t}</div><div class="n ac b">{v}</div></div></div>' for d, t, v, k in items)
    b = (f'<div style="padding:4px 20px"><div class="h" style="font:800 30px var(--font-head)">Fundbuch</div><div class="m">4 Einträge diese Woche</div>'
         f'<div style="margin:14px 0;padding:14px;border:2px solid var(--fg);display:flex;gap:10px;align-items:center">{ic("cam",24)}<span class="b">Neuer Eintrag mit Foto</span></div>{tl}'
         f'<div class="hl" style="margin-top:8px;padding-top:10px;font-size:13px" class="m">Werkzeug: Flohmarkt · Möbel · Marke · Zustand</div></div>')
    return page(b + dock("start"))


def start_v3():
    b = (f'<div style="padding:4px 20px"><div class="h" style="font:800 26px var(--font-head)">Was kostet es am Stand?</div>'
         f'<div style="margin-top:14px;padding:16px;background:var(--card);border:1px solid var(--line)"><div class="m" style="font-size:12px">Standpreis eingeben</div>'
         f'<div class="n b" style="font-size:44px;border-bottom:2px solid var(--fg)">35 €</div><div style="margin-top:12px;padding:12px;background:var(--fg);color:var(--bg);text-align:center" class="b">Foto machen und prüfen</div></div>'
         f'<div style="display:flex;gap:6px;margin-top:14px">' + "".join(f'<div style="flex:1;padding:8px 4px;text-align:center;border:1px solid var(--line);font-size:11px">{t}</div>' for t in ["Schnäppchen", "fair", "eher teuer", "zu teuer"]) +
         f'</div><div class="h b" style="margin-top:22px;font-size:17px">Oder ganz in Ruhe bestimmen</div><div style="margin-top:8px;padding:12px;border:1px solid var(--fg)">Stück bestimmen →</div>'
         f'<div style="margin-top:8px;padding:12px;border:1px solid var(--line)">Möbel einschätzen →</div></div>')
    return page(b + dock("start"))


def start_v4():
    b = (f'<div style="position:absolute;top:44px;left:0;right:0;height:430px;background:#111;"><div style="position:absolute;inset:60px 50px;border:2px dashed var(--ac2)"></div>'
         f'<div style="position:absolute;left:0;right:0;top:200px;text-align:center;color:#fff;font-size:13px">Stück in den Rahmen</div></div>'
         f'<div style="position:absolute;top:490px;left:16px;right:16px"><div class="h b" style="font-size:18px">Zuletzt</div>'
         f'<div style="display:flex;gap:10px;margin-top:8px">' + "".join(f'<div style="flex:1;border:1px solid var(--line);padding:8px;text-align:center">{svg_item(k,40,40)}<div class="n ac" style="font-size:11px">{v}</div></div>' for k, v in [("teller", "80–140 €"), ("uhr", "120–260 €"), ("vase", "40–90 €")]) +
         f'</div><div class="m" style="margin-top:12px;font-size:12px">Werkzeug: Flohmarkt · Möbel · Marke · Zustand</div></div>')
    return page(b + dock("start"))


# ---------------------------------------------------------------- 2 Kamera + Auswertung
def cam_mf():
    b = (f'<div style="position:absolute;top:0;left:0;right:0;bottom:0;background:#0b0b0b;color:#fff">'
         f'<div style="position:absolute;inset:150px 40px 260px;border:3px solid #fff;border-radius:24px"></div>'
         f'<div style="position:absolute;top:110px;width:100%;text-align:center;font-size:14px">Stück in den Rahmen bringen</div>'
         f'<div style="position:absolute;bottom:200px;left:60px;right:60px;height:4px;background:#555;border-radius:2px"><div style="width:30%;height:4px;background:#fff"></div></div>'
         f'<div style="position:absolute;bottom:70px;left:0;right:0;display:flex;justify-content:space-around;align-items:center"><div style="width:44px;height:44px;border-radius:10px;background:#444"></div>'
         f'<div style="width:78px;height:78px;border-radius:50%;border:5px solid #fff;background:var(--ac)"></div><div style="width:44px;height:44px;border-radius:50%;background:#333"></div></div></div>')
    return page(b)


def cam_p1():
    fields = "".join(f'<div style="flex:1;border:1px solid {"var(--ac)" if i == 1 else "var(--line)"};padding:6px 4px;background:var(--card)"><div class="n" style="font-size:10px;color:var(--mute)">{i}/4</div><div style="font-size:11px" class="b">{t}</div><div class="n" style="font-size:10px;color:{"var(--ac)" if s == "fehlt" else "var(--fg)"}">{s}</div></div>'
                     for i, (t, s) in enumerate([("Vorne", "✓ da"), ("Boden/Marke", "jetzt"), ("Detail", "fehlt"), ("Rückseite", "frei")]))
    form = "".join(f'<div style="display:flex;border-bottom:1px solid var(--line);padding:7px 0"><span class="n m" style="width:96px;font-size:11px">{k}</span><span class="b" style="font-size:13px">{v}</span></div>'
                   for k, v in [("ART", "Speiseteller"), ("ZEIT", "um 1900 …"), ("HERKUNFT", "wird gelesen …"), ("WERT", "—")])
    b = (f'<div style="position:absolute;top:44px;left:0;right:0;height:380px;background:#0f1113">'
         f'<div style="position:absolute;inset:40px 46px 60px"><div style="position:absolute;left:0;top:0;width:28px;height:28px;border-left:3px solid var(--ac);border-top:3px solid var(--ac)"></div><div style="position:absolute;right:0;top:0;width:28px;height:28px;border-right:3px solid var(--ac);border-top:3px solid var(--ac)"></div><div style="position:absolute;left:0;bottom:0;width:28px;height:28px;border-left:3px solid var(--ac);border-bottom:3px solid var(--ac)"></div><div style="position:absolute;right:0;bottom:0;width:28px;height:28px;border-right:3px solid var(--ac);border-bottom:3px solid var(--ac)"></div>'
         f'<div style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center">{svg_item("teller",150,150,"#cfd6dc")}</div></div>'
         f'<div style="position:absolute;bottom:14px;width:100%;text-align:center;color:#fff;font-size:12px" class="n">BODEN MIT MARKE ZEIGEN</div></div>'
         f'<div style="position:absolute;top:432px;left:12px;right:12px;display:flex;gap:6px">{fields}</div>'
         f'<div style="position:absolute;top:500px;left:12px;right:12px;padding:10px 12px;border:1px solid var(--fg);background:var(--card)"><div style="display:flex;justify-content:space-between"><span class="n b" style="font-size:11px">KARTE WIRD AUSGEFÜLLT</span><span class="n m" style="font-size:11px">INV. 0043</span></div>{form}</div>'
         f'<div style="position:absolute;bottom:24px;left:12px;right:12px;display:flex;gap:8px"><div style="flex:1;padding:15px;background:var(--fg);color:var(--bg);text-align:center" class="b">Auslösen</div><div style="padding:15px;border:1px solid var(--fg)" class="b">Fertig</div></div>')
    return page(b)


def cam_v2():
    b = (f'<div style="padding:6px 20px"><div class="n m" style="font-size:12px">SCHRITT 2 VON 4</div><div class="h b" style="font-size:24px">Jetzt den Boden mit der Marke</div>'
         f'<div style="margin-top:12px;height:420px;background:#101214;display:flex;align-items:center;justify-content:center">{svg_item("teller",160,160,"#ccc")}</div>'
         f'<div class="m" style="margin-top:10px;font-size:13px">Tipp: schräges Licht macht eingeprägte Marken lesbar.</div>'
         f'<div style="margin-top:16px;padding:15px;background:var(--fg);color:var(--bg);text-align:center" class="b">Foto machen</div><div class="m" style="text-align:center;margin-top:10px">Überspringen</div></div>')
    return page(b)


def cam_v3():
    steps = "".join(f'<div style="display:flex;gap:10px;padding:9px 0;border-bottom:1px solid var(--line)"><span class="n" style="color:{c}">{s}</span><span>{t}</span></div>'
                    for s, t, c in [("●", "Form und Material erkannt", "var(--ac)"), ("●", "Marke wird gelesen", "var(--ac)"), ("○", "Zeit eingrenzen", "var(--mute)"), ("○", "Preise vergleichen", "var(--mute)")])
    b = (f'<div style="padding:6px 20px"><div style="height:300px;background:#101214;position:relative;display:flex;align-items:center;justify-content:center">{svg_item("vase",140,140,"#ccc")}'
         f'<div style="position:absolute;left:0;right:0;top:120px;height:2px;background:var(--ac2);box-shadow:0 0 12px var(--ac2)"></div></div>'
         f'<div class="h b" style="font-size:22px;margin-top:16px">Wird ausgewertet</div>{steps}<div class="m" style="margin-top:12px;font-size:12px">dauert etwa 10 Sekunden</div></div>')
    return page(b)


def cam_v4():
    grid = "".join(f'<div style="height:110px;background:{"#1a1d21" if i < 2 else "var(--card)"};border:1px solid var(--line);display:flex;align-items:center;justify-content:center;color:var(--mute);font-size:12px">{"" if i < 2 else "+ Foto"}</div>' for i in range(4))
    b = (f'<div style="padding:6px 20px"><div class="h b" style="font-size:24px">Fotos zum Stück</div><div class="m">Aus der Galerie oder neu aufnehmen</div>'
         f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:14px">{grid}</div>'
         f'<div style="margin-top:18px;padding:15px;background:var(--fg);color:var(--bg);text-align:center" class="b">2 Fotos auswerten</div></div>')
    return page(b)


# ---------------------------------------------------------------- 3 Ergebnis
def erg_mf():
    sim = "".join(f'<div style="min-width:110px;border-radius:14px;background:var(--card);box-shadow:0 2px 8px rgba(0,0,0,.08);padding:8px"><div style="height:70px;border-radius:10px;background:var(--line);opacity:.5"></div><div class="b" style="font-size:12px;margin-top:4px">{p}</div></div>' for p in ["95 €", "130 €", "160 €"])
    b = (f'<div style="height:250px;background:var(--line);opacity:.6;display:flex;align-items:center;justify-content:center">{svg_item("teller",160,160)}</div>'
         f'<div style="padding:14px 20px"><div class="h b" style="font-size:24px">Meissen-Teller</div><div class="m" style="font-size:13px">Porzellan · 19. Jh.</div>'
         f'<div class="h b ac" style="font-size:32px;margin-top:6px">90–160 €</div>'
         f'<div style="display:flex;gap:10px;margin-top:12px"><div style="flex:1;padding:13px;border-radius:14px;background:var(--ac);color:var(--on-ac);text-align:center" class="b">Zur Sammlung</div><div style="flex:1;padding:13px;border-radius:14px;border:1px solid var(--line);text-align:center">Sammlung ansehen</div></div>'
         f'<div class="b" style="margin-top:16px">Ähnliche Stücke</div><div style="display:flex;gap:10px;margin-top:8px">{sim}</div>'
         f'<div class="b" style="margin-top:14px">Seltenheit</div><div style="height:8px;border-radius:4px;background:var(--line);margin-top:6px"><div style="width:62%;height:8px;border-radius:4px;background:var(--ac)"></div></div></div>')
    return page(b)


def erg_p1():
    rows = "".join(f'<div style="display:flex;border-bottom:1px solid var(--line);padding:6px 0"><span class="n m" style="width:92px;font-size:11px">{k}</span><span style="flex:1;font-size:13px" class="b">{v}</span><span class="n" style="font-size:10px;color:var(--mute)">{s}</span></div>'
                   for k, v, s in [("ART", "Speiseteller, Zwiebelmuster", "sicher"), ("ZEIT", "um 1890–1920", "wahrsch."), ("HERKUNFT", "Sachsen", "wahrsch."), ("ERKANNT AN", "Blaudekor, Fahne, Standring", "")])
    pro = "".join(f'<div style="font-size:12px;padding:2px 0">{t}</div>' for t in ["+ Unterglasur-Blau verläuft leicht", "+ Abnutzung am Standring"])
    con = "".join(f'<div style="font-size:12px;padding:2px 0">{t}</div>' for t in ["− Marke auf Foto unscharf", "− Muster wird viel nachgemacht"])
    b = (f'<div style="margin:0 12px;background:var(--card);border:1px solid var(--fg);padding:12px 14px;position:relative">'
         f'<div style="display:flex;justify-content:space-between" class="n"><span style="font-size:11px">INV. 0043</span><span style="font-size:11px" class="m">14.12.2026</span></div>'
         f'<div style="display:flex;gap:12px;margin-top:8px">{svg_item("teller",84,84)}<div style="flex:1"><div class="h" style="font:800 21px/1.1 var(--font-head)">Speiseteller mit Zwiebelmuster</div><div style="margin-top:6px">{stamp("geschätzt · kein Gutachten", -4, 10)}</div></div></div>'
         f'<div style="margin-top:10px">{rows}</div>'
         f'<div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:10px"><span class="n m" style="font-size:11px">WERT · unklar</span><span class="n b ac" style="font-size:26px">80–140 €</span></div>'
         f'<div style="margin-top:10px">{lineal(80, 140, 35, 330)}</div><div class="n m" style="font-size:10px">Händler verlangen etwa 150–220 € · KI-Schätzung aus Fotos</div>'
         f'<div style="margin-top:10px;border:1px solid var(--line)"><div class="n b" style="font-size:11px;padding:6px 8px;border-bottom:1px solid var(--line)">ORIGINAL ODER NACHBAU?  Foto reicht nicht sicher</div>'
         f'<div style="display:flex"><div style="flex:1;padding:6px 8px;border-right:1px solid var(--line)">{pro}</div><div style="flex:1;padding:6px 8px">{con}</div></div></div></div>'
         f'<div style="position:absolute;bottom:22px;left:12px;right:12px;display:flex;gap:8px"><div style="flex:1;padding:15px;background:var(--fg);color:var(--bg);text-align:center" class="b">In den Kasten</div><div style="padding:15px;border:1px solid var(--fg)" class="b">Angaben ergänzen</div></div>')
    return page(b)


def erg_v2():
    tabs = "".join(f'<span style="padding:8px 10px;border-bottom:{"3px solid var(--ac)" if i == 0 else "1px solid var(--line)"}" class="b">{t}</span>' for i, t in enumerate(["Wert", "Echtheit", "Geschichte", "Pflege"]))
    b = (f'<div style="padding:6px 20px;display:flex;gap:12px">{svg_item("teller",70,70)}<div><div class="h b" style="font-size:20px">Speiseteller</div><div class="m">Zwiebelmuster · um 1900</div></div></div>'
         f'<div style="display:flex;padding:0 20px;margin-top:6px">{tabs}</div><div style="padding:16px 20px"><div class="n b ac" style="font-size:40px">80–140 €</div>'
         f'<div class="m">Bestimmung wahrscheinlich · Wert unklar</div>{lineal(80, 140, 35, 340)}<div style="margin-top:12px;padding:14px;background:var(--fg);color:var(--bg);text-align:center" class="b">In die Sammlung</div></div>')
    return page(b)


def erg_v3():
    b = (f'<div style="padding:6px 20px"><div class="n m" style="font-size:12px">FLOHMARKT-URTEIL BEI 35 €</div><div class="h" style="font:800 46px/1 var(--font-head);margin-top:6px">Schnäppchen</div>'
         f'<div style="margin-top:6px">falls es kein Nachbau ist</div><div style="margin-top:14px;display:flex;gap:12px;align-items:center">{svg_item("teller",70,70)}<div><div class="b">Speiseteller, Zwiebelmuster</div><div class="n ac b">Wert 80–140 €</div></div></div>'
         f'<div class="b" style="margin-top:16px">Vor dem Kauf prüfen</div>' + "".join(f'<div style="padding:9px 0;border-bottom:1px solid var(--line)">☐ {t}</div>' for t in ["Marke am Boden unter Glasur?", "Haarrisse gegen Licht", "Blau leicht verlaufen?"]) +
         f'<div style="margin-top:16px;padding:14px;background:var(--fg);color:var(--bg);text-align:center" class="b">Merken</div></div>')
    return page(b)


def erg_v4():
    b = (f'<div style="padding:6px 20px"><div class="h b" style="font-size:22px">Speiseteller, Zwiebelmuster</div><div class="n ac b" style="font-size:30px">80–140 €</div>'
         f'<div class="b" style="margin-top:14px">So einordnen</div><div style="display:flex;gap:8px;margin-top:8px">' + "".join(f'<div style="flex:1;border:1px solid var(--line);padding:8px"><div class="n m" style="font-size:10px">{k}</div><div class="n b" style="font-size:16px">{v}</div></div>' for k, v in [("FLOHMARKT", "15–45 €"), ("VERKAUF", "80–140 €"), ("HÄNDLER", "150–220 €")]) +
         f'</div><div class="b" style="margin-top:14px">Merkmale</div>' + "".join(f'<div style="padding:8px 0;border-bottom:1px solid var(--line)">{t}</div>' for t in ["Blaudekor unter Glasur", "Fahne mit Relief", "Standring unglasiert"]) +
         f'<div style="margin-top:14px;padding:14px;background:var(--fg);color:var(--bg);text-align:center" class="b">In die Sammlung</div></div>')
    return page(b)


# ---------------------------------------------------------------- 4 Sammlung
DATA = [("0043", "Speiseteller, Zwiebelmuster", 80, 140, "teller", "Porzellan"), ("0041", "Tischuhr, Messing", 120, 260, "uhr", "Uhren"),
        ("0039", "Kerzenleuchter, versilbert", 25, 60, "leuchter", "Silber"), ("0036", "Bauernstuhl, Fichte", 60, 150, "stuhl", "Möbel"),
        ("0031", "Bodenvase, Steinzeug", 40, 90, "vase", "Keramik")]


def sam_mf():
    cards = "".join(f'<div style="border-radius:16px;background:var(--card);box-shadow:0 2px 8px rgba(0,0,0,.08);padding:8px"><div style="height:90px;border-radius:12px;background:var(--line);opacity:.5;display:flex;align-items:center;justify-content:center">{svg_item(k,50,50)}</div><div class="b" style="font-size:12px;margin-top:6px">{t.split(",")[0]}</div><div class="ac b" style="font-size:12px">{lo}–{hi} €</div></div>' for _, t, lo, hi, k, _c in DATA[:4])
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Sammlung</div><div style="margin-top:10px;border-radius:18px;background:var(--ac);color:var(--on-ac);padding:16px"><div style="font-size:12px;opacity:.85">Gesamtwert</div><div class="h b" style="font-size:28px">325–700 €</div><div style="font-size:12px">5 Stücke</div></div>'
         f'<div style="display:flex;gap:8px;margin:12px 0">' + "".join(f'<span style="padding:6px 12px;border-radius:20px;background:var(--card);font-size:12px">{t}</span>' for t in ["Alle", "Porzellan", "Silber", "Möbel"]) +
         f'</div><div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">{cards}</div></div>')
    return page(b + dock("kasten", "marktfuehrer"))


def sam_p1():
    tabs = "".join(f'<div style="writing-mode:vertical-rl;transform:rotate(180deg);padding:10px 4px;border:1px solid var(--line);border-left:none;background:{"var(--fg)" if i == 0 else "var(--card)"};color:{"var(--bg)" if i == 0 else "var(--fg)"};font:600 10px var(--font-num);margin-bottom:3px">{t}</div>'
                   for i, t in enumerate(["ALLE 23", "PORZELLAN 7", "SILBER 4", "MÖBEL 5", "UHREN 3", "KERAMIK 4"]))
    rows = "".join(f'<div style="background:var(--card);border:1px solid var(--line);border-bottom:none;padding:8px 10px;display:flex;gap:10px;align-items:center">{svg_item(k,36,36)}<div style="flex:1;min-width:0"><div class="n m" style="font-size:10px">INV. {n} · {c.upper()}</div><div class="b" style="font-size:13px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{t}</div>'
                   f'<div style="height:6px;background:var(--line);position:relative;margin-top:4px"><div style="position:absolute;left:{lo / 3:.0f}%;width:{(hi - lo) / 3:.0f}%;height:6px;background:var(--ac)"></div></div></div><div class="n b" style="font-size:12px;width:70px;text-align:right">{lo}–{hi} €</div></div>'
                   for n, t, lo, hi, k, c in DATA)
    b = (f'<div style="padding:2px 16px 8px"><div class="h" style="font:800 26px var(--font-head)">Karteikasten</div>'
         f'<div style="display:flex;justify-content:space-between;align-items:baseline;border-top:2px solid var(--fg);border-bottom:1px solid var(--line);padding:6px 0;margin-top:6px"><span class="n m" style="font-size:11px">BESTAND 23 STÜCKE</span><span class="n b ac" style="font-size:20px">2.140–4.310 €</span></div>'
         f'<div style="display:flex;gap:6px;margin-top:8px"><div style="flex:1;border:1px solid var(--line);padding:7px 10px;background:var(--card)" class="m">Suchen …</div><div style="border:1px solid var(--line);padding:7px 10px;background:var(--card)" class="n">↓ WERT</div></div></div>'
         f'<div style="display:flex;padding:0 16px 0 0"><div style="width:30px">{tabs}</div><div style="flex:1;border-bottom:1px solid var(--line)">{rows}</div></div>'
         f'<div class="n m" style="padding:8px 16px;font-size:10px">Verlauf · Flohmarkt-Verlauf · Bericht für Versicherung</div>')
    return page(b + dock("kasten"))


def sam_v2():
    shelf = "".join(f'<div style="display:flex;gap:10px;align-items:flex-end;padding:10px 6px;border-bottom:6px solid var(--fg)">' + "".join(f'<div style="flex:1;text-align:center">{svg_item(k,56,56)}<div class="n" style="font-size:10px">{lo}–{hi} €</div></div>' for _, _t, lo, hi, k, _c in DATA[i:i + 3]) + '</div>' for i in (0, 3))
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Vitrine</div><div class="n ac b" style="font-size:20px">2.140–4.310 €</div><div style="margin-top:16px">{shelf}</div></div>')
    return page(b + dock("kasten"))


def sam_v3():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Nach Raum</div>' + "".join(
        f'<div style="margin-top:12px;border:1px solid var(--line);padding:10px"><div style="display:flex;justify-content:space-between"><span class="b">{r}</span><span class="n ac">{v}</span></div><div class="m" style="font-size:12px">{s}</div></div>'
        for r, v, s in [("Wohnzimmer", "900–1.800 €", "8 Stücke · Uhr, Leuchter, Vasen"), ("Esszimmer", "700–1.400 €", "9 Stücke · Porzellan"), ("Dachboden", "540–1.110 €", "6 Stücke · Möbel")]) + '</div>')
    return page(b + dock("kasten"))


def sam_v4():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Sammlung</div><table style="width:100%;border-collapse:collapse;margin-top:10px;font-size:12px">'
         f'<tr class="n m"><td style="padding:6px 0">NR</td><td>STÜCK</td><td style="text-align:right">WERT</td></tr>' + "".join(
        f'<tr style="border-top:1px solid var(--line)"><td class="n" style="padding:9px 0">{n}</td><td class="b">{t}</td><td class="n" style="text-align:right">{lo}–{hi}</td></tr>' for n, t, lo, hi, _k, _c in DATA) +
         '</table></div>')
    return page(b + dock("kasten"))


# ---------------------------------------------------------------- 5 Fragen
def fra_mf():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:26px">Antik-Helfer</div>'
         f'<div style="margin-top:14px;align-self:flex-start;max-width:80%;padding:12px;border-radius:18px;background:var(--card);box-shadow:0 2px 8px rgba(0,0,0,.08)">Hallo! Frag mich alles zu deinen Antiquitäten.</div>'
         f'<div style="display:flex;flex-wrap:wrap;gap:8px;margin-top:12px">' + "".join(f'<span style="padding:8px 12px;border-radius:18px;border:1px solid var(--ac);color:var(--ac);font-size:12px">{t}</span>' for t in ["Ist das echt?", "Wie reinigen?", "Wo verkaufen?"]) +
         f'</div></div><div style="position:absolute;left:16px;right:16px;bottom:100px;padding:12px 16px;border-radius:24px;background:var(--card);box-shadow:0 2px 8px rgba(0,0,0,.08)" class="m">Frage stellen …</div>')
    return page(b + dock("fragen", "marktfuehrer"))


def fra_p1():
    slips = [("0043", "teller", "Wie erkenne ich, ob die Marke echt ist?", "Echte Schwertermarke liegt unter der Glasur, Striche leicht verlaufen. Fühlen Sie: keine Erhebung. Für Sicherheit ein Foto im Streiflicht.", True),
             ("0041", "uhr", "Lohnt sich eine Reparatur des Werks?", None, False)]
    s = "".join(f'<div style="margin:0 16px 12px;background:var(--card);border:1px solid var(--line);border-left:6px solid var(--fg);padding:10px 12px">'
                f'<div style="display:flex;gap:8px;align-items:center">{svg_item(k,28,28)}<span class="n m" style="font-size:10px">ZU INV. {n}</span><span style="margin-left:auto" class="n">{stamp("beantwortet" if done else "offen", -3, 9)}</span></div>'
                f'<div class="b" style="margin-top:6px">{q}</div>' + (f'<div class="n" style="font-size:12px;margin-top:6px;padding-top:6px;border-top:1px dashed var(--line)">{a}</div>' if a else "") + '</div>' for n, k, q, a, done in slips)
    sugg = "".join(f'<div style="padding:8px 0;border-bottom:1px solid var(--line);display:flex;gap:10px"><span class="n" style="width:16px;height:16px;border:1px solid var(--fg)"></span><span style="font-size:13px">{t}</span></div>' for t in ["Wie reinige ich das, ohne zu schaden?", "Wo verkaufe ich es am besten?", "Was ist an der Marke zu sehen?"])
    b = (f'<div style="padding:2px 16px 10px"><div class="h" style="font:800 26px var(--font-head)">Anfragezettel</div><div class="m" style="font-size:12px">Jede Frage hängt an einem Stück aus dem Kasten</div></div>{s}'
         f'<div style="margin:0 16px;border:1px solid var(--fg);padding:10px 12px;background:var(--card)"><div class="n b" style="font-size:11px">NEUER ZETTEL · Stück: INV. 0043 ▾</div>{sugg}</div>')
    return page(b + dock("fragen"))


def fra_v2():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:24px">Speiseteller</div><div class="m">Fragen zu diesem Stück</div>'
         f'<div style="margin-top:14px;margin-left:60px;padding:10px;background:var(--fg);color:var(--bg)">Ist die Marke echt?</div>'
         f'<div style="margin-top:10px;margin-right:40px;padding:10px;border:1px solid var(--line);background:var(--card)">Die echte Marke liegt unter der Glasur …</div></div>'
         f'<div style="position:absolute;left:16px;right:16px;bottom:100px;padding:12px;border:1px solid var(--fg)" class="m">Frage zu diesem Stück …</div>')
    return page(b + dock("fragen"))


def fra_v3():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:26px">Merkblätter</div>' + "".join(
        f'<div style="padding:12px 0;border-bottom:1px solid var(--line)"><div class="b">{t}</div><div class="m" style="font-size:12px">{s}</div></div>'
        for t, s in [("Marken lesen", "Porzellan, Silber, Möbel"), ("Echt oder Nachbau", "6 Prüfpunkte"), ("Richtig verkaufen", "Wo, wann, wie"), ("Pflege", "Was man nie tun sollte")]) +
         f'<div style="margin-top:16px;padding:14px;border:1px solid var(--fg)" class="b">Eigene Frage zu einem Stück →</div></div>')
    return page(b + dock("fragen"))


def fra_v4():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:26px">Fragen</div>' + "".join(
        f'<div style="display:flex;gap:10px;padding:10px 0;border-bottom:1px solid var(--line)">{svg_item(k,40,40)}<div style="flex:1"><div class="b" style="font-size:13px">{t}</div><div class="m" style="font-size:12px">{c} Fragen</div></div></div>'
        for k, t, c in [("teller", "Speiseteller", 2), ("uhr", "Tischuhr", 1), ("stuhl", "Bauernstuhl", 0)]) + '</div>')
    return page(b + dock("fragen"))


# ---------------------------------------------------------------- 6 Profil
def pro_mf():
    grp = lambda items: '<div style="border-radius:14px;background:var(--card);margin-top:12px">' + "".join(f'<div style="display:flex;gap:12px;align-items:center;padding:13px 14px;border-bottom:1px solid var(--line)"><span style="width:28px;height:28px;border-radius:8px;background:var(--ac);opacity:.8"></span><span style="flex:1">{t}</span><span class="m">›</span></div>' for t in items) + '</div>'
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Einstellungen</div><div style="margin-top:12px;border-radius:18px;background:var(--ac);color:var(--on-ac);padding:16px" class="b">Premium holen · 7 Tage gratis</div>'
         + grp(["Währung", "Sprache", "App-Symbol"]) + grp(["Mitgliedschaft verwalten", "Konto löschen", "Info", "App teilen"]) + '</div>')
    return page(b + dock("profil", "marktfuehrer"))


def pro_p1():
    langs = "".join(f'<span class="n" style="padding:6px 0;width:38px;text-align:center;border:1px solid {"var(--fg)" if l == "DE" else "var(--line)"};background:{"var(--fg)" if l == "DE" else "var(--card)"};color:{"var(--bg)" if l == "DE" else "var(--fg)"};font-size:11px">{l}</span>' for l in ["DE", "EN", "FR", "ES", "IT", "PT", "NL", "PL"])
    boxes = "".join(f'<span style="width:44px;height:44px;border:1px solid var(--line);display:flex;align-items:center;justify-content:center">{stamp("frei" if i else "benutzt", -8, 8)}</span>' for i in range(3))
    row = lambda k, v: f'<div style="display:flex;border-bottom:1px solid var(--line);padding:11px 0"><span class="n m" style="width:110px;font-size:11px">{k}</span><span style="flex:1" class="b">{v}</span><span class="m">›</span></div>'
    b = (f'<div style="padding:2px 16px"><div class="h" style="font:800 26px var(--font-head)">Stammblatt</div>'
         f'<div style="margin-top:10px;border:1px solid var(--fg);background:var(--card);padding:10px 12px"><div class="n b" style="font-size:11px">GRATIS-EINSCHÄTZUNGEN</div><div style="display:flex;gap:8px;margin-top:8px">{boxes}<span style="margin-left:auto;align-self:center;font-size:12px" class="m">2 von 3 frei</span></div>'
         f'<div style="margin-top:10px;padding:11px;background:var(--fg);color:var(--bg);text-align:center" class="b">Unbegrenzt: 34,99 € im Jahr</div></div>'
         f'<div class="n m" style="font-size:11px;margin-top:14px">SPRACHE</div><div style="display:flex;gap:4px;margin-top:6px">{langs}</div>'
         + row("WÄHRUNG", "Euro (€)") + row("SICHERUNG", "Datei im iPhone") + row("DATENSCHUTZ", "Fotos nur zur Auswertung") + row("ABO", "Verwalten, kündigen") +
         f'<div style="margin-top:12px;font-size:11px" class="m n">Fundwert schätzt aus Fotos. Kein Gutachten, keine Echtheitsgarantie.</div></div>')
    return page(b + dock("profil"))


def pro_v2():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Profil</div>' + "".join(
        f'<div style="padding:12px 0;border-bottom:1px solid var(--line);display:flex;justify-content:space-between"><span>{t}</span><span class="m">{v}</span></div>'
        for t, v in [("Sprache", "Deutsch"), ("Währung", "€"), ("Abo", "2 frei"), ("Sicherung", "aus"), ("Datenschutz", ""), ("Hilfe", "")]) + '</div>')
    return page(b + dock("profil"))


def pro_v3():
    langs = "".join(f'<div style="padding:10px 0;border-bottom:1px solid var(--line);display:flex;justify-content:space-between"><span>{l}</span><span class="ac">{"✓" if l == "Deutsch" else ""}</span></div>' for l in ["Wie das iPhone", "Deutsch", "English", "Français", "Español", "Italiano", "Português", "Nederlands", "Polski"])
    b = f'<div style="padding:4px 20px"><div class="h b" style="font-size:26px">Sprache</div>{langs}</div>'
    return page(b + dock("profil"))


def pro_v4():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Profil</div><div style="margin-top:12px;display:grid;grid-template-columns:1fr 1fr;gap:8px">' + "".join(
        f'<div style="border:1px solid var(--line);padding:12px"><div class="n m" style="font-size:10px">{k}</div><div class="b">{v}</div></div>'
        for k, v in [("SPRACHE", "Deutsch"), ("WÄHRUNG", "Euro"), ("GRATIS", "2 von 3"), ("SICHERUNG", "Datei")]) + '</div></div>')
    return page(b + dock("profil"))


BILDSCHIRME = [
    ("start", "Start", [
        (start_mf, "So macht es der Marktführer (AntiqSnap)", "Große farbige Karte „Bestimmen“ mit rundem Kamera-Knopf, Werkzeuge als 2×2-Kacheln mit Symbol im Kreis, Lernartikel als Karussell, runder schwebender Kamera-Knopf.", "marktfuehrer"),
        (start_p1, "Karteikasten (Empfehlung)", "Hauptelement ist die zuletzt eingeordnete Karteikarte mit Inventar-Nummer, Stempel „geschätzt“ und Wert-Lineal mit Standpreis; darunter ein breiter Balken „Neues Stück aufnehmen“ und das Werkzeug als Registerliste A–D. Unterschied: Karte statt Werbe-Kachel, Liste statt Kachel-Raster, Spanne als Lineal.", "empfehlung"),
        (start_v2, "Fundbuch", "Zeitleiste der letzten Funde mit Datum und Spanne, Aufnehmen als Rahmen-Knopf darüber.", ""),
        (start_v3, "Flohmarkt zuerst", "Startet mit der Standpreis-Eingabe und dem Urteil, Bestimmen erst darunter.", ""),
        (start_v4, "Sucher auf dem Start", "Kamera-Sucher direkt oben, letzte Funde darunter.", ""),
    ]),
    ("kamera", "Aufnahme und Auswertung", [
        (cam_mf, "So macht es der Marktführer (AntiqSnap)", "Vollbild-Kamera mit rundem Rahmen, Zoom-Regler, Galerie links, runder Auslöser; danach Schritt-Liste.", "marktfuehrer"),
        (cam_p1, "Aufnahmebogen (Empfehlung)", "Oben Sucher mit Ecken in Stempelrot und Ansage „Boden mit Marke zeigen“, darunter vier Aufnahme-Felder wie auf einem Formular (da/jetzt/fehlt/frei), dann die Karteikarte, die sich während der Auswertung ausfüllt. Breiter Auslöser unten statt runder Knopf.", "empfehlung"),
        (cam_v2, "Schritt für Schritt", "Ein Foto je Bildschirm mit Anleitung.", ""),
        (cam_v3, "Strahl und Schritte", "Auswertung mit Scan-Strahl und Liste.", ""),
        (cam_v4, "Galerie zuerst", "Vier Foto-Felder, Auswahl aus der Galerie.", ""),
    ]),
    ("ergebnis", "Ergebnis", [
        (erg_mf, "So macht es der Marktführer (AntiqSnap)", "Großes Foto oben, Name, ein Preis groß, zwei runde Knöpfe, Karussell ähnlicher Stücke, Seltenheit als Regler.", "marktfuehrer"),
        (erg_p1, "Inventarkarte (Empfehlung)", "Das Ergebnis ist eine ausgefüllte Karteikarte: Felder Art/Zeit/Herkunft/Erkannt an mit Sicherheit je Zeile, Stempel „geschätzt · kein Gutachten“, Wert-Lineal mit Standpreis, Händlerpreis, „Original oder Nachbau?“ als Für/Gegen-Spalten. Knöpfe „In den Kasten“ und „Angaben ergänzen“ unten.", "empfehlung"),
        (erg_v2, "Reiter", "Wert, Echtheit, Geschichte, Pflege als Reiter.", ""),
        (erg_v3, "Urteil zuerst", "Flohmarkt-Urteil groß, Prüfliste vor dem Kauf.", ""),
        (erg_v4, "Drei Märkte", "Flohmarkt, Verkauf, Händler nebeneinander.", ""),
    ]),
    ("sammlung", "Sammlung", [
        (sam_mf, "So macht es der Marktführer (AntiqSnap)", "Farbige Gesamtwert-Karte, Filter-Pillen, 2-spaltiges Raster runder Foto-Karten.", "marktfuehrer"),
        (sam_p1, "Karteikasten (Empfehlung)", "Seitliche Register-Reiter nach Art mit Anzahl, Karten als gestapelte Zeilen mit Inventar-Nummer und Mini-Lineal, Bestand und Gesamtspanne als eine Linie oben, Suche und Sortierung daneben.", "empfehlung"),
        (sam_v2, "Regal", "Stücke auf Regalbrettern.", ""),
        (sam_v3, "Nach Raum", "Gruppiert nach Zimmern.", ""),
        (sam_v4, "Tabelle", "Bestandsliste als Tabelle.", ""),
    ]),
    ("fragen", "Fragen", [
        (fra_mf, "So macht es der Marktführer (AntiqSnap)", "Freier Chat-Helfer mit Sprechblasen, Vorschlags-Pillen und runder Eingabezeile.", "marktfuehrer"),
        (fra_p1, "Anfragezettel (Empfehlung)", "Jede Frage ist ein Zettel an einem Stück (Inventar-Nummer), Stempel offen/beantwortet, Antwort darunter; neuer Zettel mit Stückwahl und Vorschlägen als Ankreuzliste. Kein freier Chat.", "empfehlung"),
        (fra_v2, "Gespräch je Stück", "Sprechblasen zu einem Stück.", ""),
        (fra_v3, "Merkblätter", "Fertige Antworten, eigene Frage darunter.", ""),
        (fra_v4, "Nach Stück", "Liste der Stücke mit Zahl der Fragen.", ""),
    ]),
    ("profil", "Profil", [
        (pro_mf, "So macht es der Marktführer (AntiqSnap)", "Premium-Banner, gruppierte runde Listen mit farbigen Symbol-Quadraten.", "marktfuehrer"),
        (pro_p1, "Stammblatt (Empfehlung)", "Formular-Blatt: Gratis-Einschätzungen als drei Stempelfelder, Preis klar darunter, Sprache als 8 Kürzel-Reiter direkt wählbar, Zeilen mit Feldnamen links, Hinweis „kein Gutachten“.", "empfehlung"),
        (pro_v2, "Schlichte Liste", "Einfache Zeilen mit Wert rechts.", ""),
        (pro_v3, "Sprache zuerst", "Sprachliste mit Häkchen.", ""),
        (pro_v4, "Kacheln", "Vier Felder im Raster.", ""),
    ]),
]


def main():
    out = []
    for sid, name, vs in BILDSCHIRME:
        out.append({"id": sid, "name": name, "varianten": [{"name": n, "text": t, "marke": m, "html": f()} for f, n, t, m in vs]})
    json.dump(STILE, open(os.path.join(HERE, "stile.json"), "w"), ensure_ascii=False, indent=1)
    json.dump(out, open(os.path.join(HERE, "bildschirme.json"), "w"), ensure_ascii=False, indent=1)
    big = max((len(v["html"]), b["id"], v["name"]) for b in out for v in b["varianten"])
    print("größtes HTML:", big)


if __name__ == "__main__":
    main()
