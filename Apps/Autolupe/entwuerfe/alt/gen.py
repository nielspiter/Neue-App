# -*- coding: utf-8 -*-
"""Autolupe – Design-Entwürfe (Regeln SOLL.md §8/§9, Koordination Nachträge 14.12.2026 15:40–18:35).

Erzeugt entwuerfe.json: 5 Grundstile und 7 Bildschirme × 5 Varianten (je 1 × Marktführer-Nachzeichnung carVertical,
1 × Empfehlung). Farben, Schriften, Ecken nur über CSS-Variablen; kein Script, keine externen Bilder.
Wenn pruefer.json (blinder Zweitbewerter) und pruefer_zuordnung.json vorliegen, werden Bewertung, Abstand und
bewertung.md mit erzeugt.
Aufruf: python3 gen.py
"""
import json, os, re
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))


def fonts(q):
    return f'<link href="https://fonts.googleapis.com/css2?{q}&display=swap" rel="stylesheet">'


# ============================================================== Grundstile
STILE = [
    {
        "name": "Prüfbericht",
        "inspiration": "Prüfbericht der Hauptuntersuchung und Werkstatt-Auftragszettel: nummerierte Feldkästen, Mängelspalten, Prüfstempel",
        "text": "Übernommen vom Prüfbericht: nummerierte Felder mit kleiner Versal-Beschriftung, Tabellenlinien statt Karten, ein einziger "
                "Stempelton (Zinnober) nur für Befunde, Zahlen in Festbreite wie gedruckt. Bewusst eigen: keine Prüforganisations-Farben "
                "oder -Zeichen, schmale Antonio-Titel und die technische Bai Jamjuree statt Behördenschrift, fast weißes Formular statt Papier-Creme "
                "und ohne Stahlgrau (Abstand zur Leitplanke von Wegbuch). "
                "Warum passend: Wer ein gebrauchtes Auto prüft, will ein Protokoll, dem man glaubt – sachlich, dicht, mit klarer Markierung, "
                "was auffällt. Hoher Kontrast (Schwarz auf Hellgrau) hält auf dem Hof bei Sonne.",
        "vars": {"--bg": "#F5F6F7", "--fg": "#0F1114", "--mute": "#4C535C", "--ac": "#D9381E", "--ac2": "#0F1114",
                 "--card": "#FFFFFF", "--line": "#0F1114", "--radius": "2px",
                 "--font": "'Bai Jamjuree', 'Arial Narrow', sans-serif", "--font-head": "'Antonio', 'Arial Narrow', sans-serif",
                 "--onac": "#FFFFFF", "--lw": "1.5px", "--mono": "'Fragment Mono', ui-monospace, monospace",
                 "--hw": "700", "--tt": "uppercase", "--ls": ".01em", "--fst": "normal", "--cam": "#131518",
                 "--soft": "#DADDE1", "--onac2": "#FFFFFF", "--oncam": "#FFFFFF", "--tex": "none"},
        "fonts": fonts("family=Bai+Jamjuree:wght@400;500;600;700&family=Antonio:wght@600;700&family=Fragment+Mono"),
        "marke": "empfehlung",
    },
    {
        "name": "Nachtgarage",
        "inspiration": "Werkstattgrube bei Nacht: Handlampe, schablonierte Wandbeschriftung (Stellplatz-Nummern), Display eines Lackschichtdicken-Messgeräts",
        "text": "Übernommen aus der Werkstatt: Schablonenschrift (Allerta Stencil) wie gesprühte Stellplatz-Nummern, ein warmes Handlampen-Gelb "
                "als einziges Licht, dünne Linien wie Gerätekanten. Bewusst eigen: kein Leuchten, keine Verläufe, Grundschrift Titillium Web "
                "(technisch, gut lesbar), dunkles Graphit statt Schwarz. Warum passend: Viele Besichtigungen finden abends in Tiefgaragen und "
                "Hinterhöfen statt; dunkle Flächen blenden nicht, das Gelb zeigt nur, was zählt.",
        "vars": {"--bg": "#121417", "--fg": "#ECEEF0", "--mute": "#A1A9B3", "--ac": "#FFC83D", "--ac2": "#ECEEF0",
                 "--card": "#1C1F23", "--line": "#5A626C", "--radius": "4px",
                 "--font": "'Titillium Web', sans-serif", "--font-head": "'Allerta Stencil', sans-serif",
                 "--onac": "#121417", "--lw": "1px", "--mono": "'Titillium Web', sans-serif",
                 "--hw": "400", "--tt": "uppercase", "--ls": ".04em", "--fst": "normal", "--cam": "#000000",
                 "--soft": "#2B3036", "--onac2": "#121417", "--oncam": "#FFFFFF", "--tex": "none"},
        "fonts": fonts("family=Titillium+Web:wght@400;600;700;900&family=Allerta+Stencil"),
        "marke": "",
    },
    {
        "name": "Plakette",
        "inspiration": "Runde Prüfplakette am Kennzeichen: Jahresfarbe, Monatsziffern im Kreis, kräftiger Druck",
        "text": "Übernommen von der Plakette: eine kräftige Jahresfarbe (Rosa) als große Fläche, runde Formen und Ziffern im Kreis – die zwölf "
                "Monatsfelder werden zu den zwölf Foto-Stationen. Bewusst eigen: keine amtlichen Zeichen, Grundschrift Kanit mit schräg "
                "gestellten, fetten Titeln, schwarze 2,5-px-Konturen statt Schatten. Warum passend: Plakette heißt für jeden Autofahrer "
                "„geprüft“; die kräftige Fläche macht die App unverwechselbar und auf dem Hof sofort auffindbar.",
        "vars": {"--bg": "#FFFFFF", "--fg": "#16121A", "--mute": "#5A5160", "--ac": "#E8257A", "--ac2": "#16121A",
                 "--card": "#FFEAF3", "--line": "#16121A", "--radius": "14px",
                 "--font": "'Kanit', sans-serif", "--font-head": "'Kanit', sans-serif",
                 "--onac": "#FFFFFF", "--lw": "2.5px", "--mono": "'Kanit', sans-serif",
                 "--hw": "800", "--tt": "none", "--ls": "-.01em", "--fst": "italic", "--cam": "#16121A",
                 "--soft": "#FFD2E5", "--onac2": "#FFFFFF", "--oncam": "#FFFFFF", "--tex": "none"},
        "fonts": fonts("family=Kanit:ital,wght@0,400;0,500;0,600;1,800"),
        "marke": "",
    },
    {
        "name": "Technikzeichnung",
        "inspiration": "Werkstatthandbuch mit Explosionszeichnung: Haarlinien, Positionsnummern mit Bezugslinien, Korrekturstift",
        "text": "Übernommen aus der technischen Zeichnung: 1-px-Haarlinien auf 12-px-Raster wie Zeichenkarton, Positionsnummern mit Bezugslinien "
                "an der Auto-Draufsicht, gesperrte, leichte Versal-Titel (Jost 500) wie die Normschrift im Schriftfeld, Tusche-Dunkelblau. "
                "(Ersetzt die breite Syncopate, die in der Gegenprobe als „beliebiges Startup-Theme“ galt.) Bewusst eigen: Magenta als Korrekturstift nur für Befunde "
                "(nicht Pausblau wie eine Lichtpause), Grundschrift Jost, keine Flächen – alles Linie. Warum passend: Für technisch "
                "Interessierte wirkt der Bericht wie aus dem Werkstatthandbuch: präzise, ruhig, nachprüfbar.",
        "vars": {"--bg": "#FFFFFF", "--fg": "#0B1B33", "--mute": "#46566C", "--ac": "#D1007A", "--ac2": "#0B1B33",
                 "--card": "#FFFFFF", "--line": "#0B1B33", "--radius": "0px",
                 "--font": "'Jost', sans-serif", "--font-head": "'Jost', sans-serif",
                 "--onac": "#FFFFFF", "--lw": "1px", "--mono": "'Jost', sans-serif",
                 "--hw": "500", "--tt": "uppercase", "--ls": ".07em", "--fst": "normal", "--cam": "#0B1B33",
                 "--soft": "#E1E8F1", "--onac2": "#FFFFFF", "--oncam": "#FFFFFF",
                 "--tex": "repeating-linear-gradient(0deg,#E9EEF5 0 1px,transparent 1px 12px),repeating-linear-gradient(90deg,#E9EEF5 0 1px,transparent 1px 12px)"},
        "fonts": fonts("family=Jost:wght@300;400;500;600;700"),
        "marke": "",
    },
    {
        "name": "Kennzeichen",
        "inspiration": "Weißes Kfz-Kennzeichen: schwarzer Prägerand, schmaler blauer Länderstreifen links, breite eckige Prägeziffern",
        "text": "Übernommen vom Nummernschild: weiße Schilder mit schwarzem 2,5-px-Prägerand und 6-px-Ecken, breite, eckige Titel (Tektur) "
                "wie gepresste Ziffern, Blau nur für Markierungen und den Startknopf. Bewusst eigen: keine Sterne, kein "
                "Länderkürzel, weißer statt grauer Grund, keine großen Schilderflächen in Blau (Abstand zum Wegweiser-Stil von Wegbuch, den die Gegenprobe als zu nah sah), "
                "Grundschrift Pathway Extreme. Warum passend: Das Kennzeichen ist das erste, was man am fremden Auto liest – vertraut, "
                "eindeutig, für jede Altersgruppe sofort lesbar.",
        "vars": {"--bg": "#FFFFFF", "--fg": "#0A0A0A", "--mute": "#3E4651", "--ac": "#0039A6", "--ac2": "#0A0A0A",
                 "--card": "#FFFFFF", "--line": "#0A0A0A", "--radius": "6px",
                 "--font": "'Pathway Extreme', sans-serif", "--font-head": "'Tektur', sans-serif",
                 "--onac": "#FFFFFF", "--lw": "2.5px", "--mono": "'Tektur', sans-serif",
                 "--hw": "700", "--tt": "uppercase", "--ls": ".02em", "--fst": "normal", "--cam": "#0A0A0A",
                 "--soft": "#E3E6EA", "--onac2": "#FFFFFF", "--oncam": "#FFFFFF", "--tex": "none"},
        "fonts": fonts("family=Pathway+Extreme:wght@400;500;600;700&family=Tektur:wght@500;700"),
        "marke": "",
    },
]

# ============================================================== Bausteine
P = {
    "garage": "M3 10l9-6 9 6v10H3zM7 20v-7h10v7M7 16h10",
    "docs": "M7 3h10v14H7zM4 6v15h11M10 7h4M10 10h4M10 13h2",
    "check": "M5 12l5 5 9-10",
    "clip": "M8 4h8v3H8zM6 5H4v16h16V5h-2M8 12l2 2 4-4M8 17h8",
    "user": "M9 4h6v6H9zM4 21v-4l3-3h10l3 3v4",
    "home": "M4 11l8-7 8 7v9H4z",
    "doc": "M6 3h9l4 4v14H6zM14 3v5h5",
    "cam": "M3 8h4l2-3h6l2 3h4v11H3zM12 10a3.5 3.5 0 1 0 0 7 3.5 3.5 0 0 0 0-7z",
    "chev": "M9 6l6 6-6 6",
    "lock": "M6 11h12v9H6zM9 11V8a3 3 0 0 1 6 0v3",
    "share": "M12 3v12M7 8l5-5 5 5M5 13v7h14v-7",
    "info": "M12 8v.5M12 11v6",
    "skip": "M5 6l7 6-7 6M13 6l7 6-7 6",
    "flash": "M13 3 6 13h5l-1 8 7-10h-5z",
    "x": "M6 6l12 12M18 6 6 18",
    "km": "M4 18a8 8 0 1 1 16 0M12 18l4-5",
    "tire": "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 3v5M12 16v5M3 12h5M16 12h5",
    "plus": "M12 5v14M5 12h14",
    "link": "M10 14l4-4M9 7l2-2a4 4 0 0 1 6 6l-2 2M15 17l-2 2a4 4 0 0 1-6-6l2-2",
    "key": "M8 14a4 4 0 1 1 0-8 4 4 0 0 1 0 8zM11 10h10M18 10v4M21 10v3",
    "trash": "M5 7h14M9 7V4h6v3M7 7l1 13h8l1-13",
    "walk": "M5 19c3-9 11-9 14 0M12 5v6M9 8l3 3 3-3",
    "scan": "M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 12h10",
}


def ic(n, s=20, w=2):
    return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" stroke-width="{w}"><path d="{P[n]}"/></svg>'


HEAD = "font-family:var(--font-head);font-weight:var(--hw);text-transform:var(--tt);letter-spacing:var(--ls);font-style:var(--fst)"
BOX = "border:var(--lw) solid var(--line);border-radius:var(--radius)"
MONO = "font-family:var(--mono)"
FLEX = "display:flex;align-items:center"

CAR = {"name": "VW Golf VII 1.4 TSI", "ez": "EZ 03/2016", "km": "118.400 km", "preis": "12.900 €", "fin": "WVWZZZAUZGW123456"}

# 12 Stationen: Nummer -> (x, y, Name)
ST = {1: (50, -4, "Front und Scheinwerfer"), 2: (95, 22, "Kotflügel vorn rechts"), 3: (97, 98, "Türen rechts"),
      4: (95, 150, "Seitenwand hinten rechts"), 5: (50, 210, "Heck und Klappe"), 6: (5, 150, "Seitenwand hinten links"),
      7: (3, 98, "Türen links"), 8: (5, 22, "Kotflügel vorn links"), 9: (50, 36, "Motorraum"), 10: (50, 104, "Cockpit und Tacho"),
      11: (97, 58, "Reifen und Bremsen"), 12: (50, 176, "Kofferraum")}
# Befunde Golf: a = auffällig, p = prüfen, o = ohne Befund, x = noch offen
STATE_DONE = {1: "p", 2: "a", 3: "o", 4: "o", 5: "o", 6: "p", 7: "o", 8: "o", 9: "o", 10: "o", 11: "a", 12: "o"}
STATE_RUN = {1: "p", 2: "c", 3: "x", 4: "x", 5: "x", 6: "x", 7: "x", 8: "o", 9: "o", 10: "o", 11: "x", 12: "x"}


def car(w, state=STATE_DONE, nums=True, lines=False, r=7.5):
    h = int(w * 232 / 112)
    body = ('<path d="M30 8Q50 2 70 8Q80 12 80 30V176Q80 194 70 196Q50 200 30 196Q20 194 20 176V30Q20 12 30 8Z" '
            'style="fill:var(--card);stroke:var(--fg);stroke-width:1.6"/>'
            '<path d="M27 62Q50 55 73 62L68 82Q50 78 32 82ZM31 150Q50 154 69 150L73 166Q50 172 27 166ZM28 24Q50 19 72 24'
            'M20 116H28M72 116H80M20 70 13 66V75L20 77M80 70 87 66V75L80 77" style="fill:none;stroke:var(--fg);stroke-width:1.2"/>'
            '<path d="M15 34h5v24h-5zM80 34h5v24h-5zM15 146h5v24h-5zM80 146h5v24h-5z" style="fill:var(--fg)"/>')
    m = ""
    for n, (x, y, _) in ST.items():
        s = state.get(n, "o")
        if not nums and s == "o" and w < 100:
            continue
        if lines and n in (2, 3, 4, 6, 7, 8, 11):
            tx = 80 if x > 50 else 20
            m += f'<path d="M{x} {y}H{tx}" style="stroke:var(--mute)" stroke-width=".8"/>'
        fill, stroke, tcol, dash, sw = {
            "a": ("var(--ac)", "var(--ac)", "var(--onac)", "", 1.5),
            "p": ("var(--card)", "var(--ac)", "var(--fg)", ' stroke-dasharray="3 2"', 2.2),
            "o": ("var(--card)", "var(--fg)", "var(--fg)", "", 1),
            "x": ("var(--soft)", "var(--soft)", "var(--mute)", "", 1),
            "c": ("var(--ac)", "var(--fg)", "var(--onac)", "", 3),
        }[s]
        da = ";stroke-dasharray:3 2" if dash else ""
        m += (f'<circle cx="{x}" cy="{y}" r="{r}" style="fill:{fill};stroke:{stroke};stroke-width:{sw}{da}"/>')
        if nums:
            m += (f'<text x="{x}" y="{y + 2.9}" style="fill:{tcol};font:700 8px var(--font);text-anchor:middle">{n}</text>')
    return (f'<svg width="{w}" height="{h}" viewBox="-6 -14 112 232" style="stroke-linecap:round">{body}{m}</svg>')


def legend(size=12):
    def dot(st, t):
        css = {"a": "background:var(--ac)", "p": "border:2px dashed var(--ac)", "o": "border:1px solid var(--fg)", "x": "background:var(--soft)"}[st]
        return (f'<span style="{FLEX};gap:4px"><i style="display:inline-block;width:10px;height:10px;border-radius:50%;box-sizing:border-box;{css}"></i>{t}</span>')
    return (f'<div style="{FLEX};gap:10px;flex-wrap:wrap;font-size:{size}px;color:var(--mute)">{dot("a", "auffällig")}{dot("p", "nachsehen")}'
            f'{dot("o", "ohne Befund")}</div>')


FIN_PARTS = [("WVW", "Volkswagen Pkw"), ("ZZZ", "Füllzeichen"), ("AU", "Golf VII"), ("Z", "Prüfzeichen"),
             ("G", "Modelljahr 2016"), ("W", "Werk Wolfsburg"), ("123456", "Serien-Nr.")]


def fin_strip(cw=18, fs=15, labels=True, lab_fs=12):
    """Fahrgestellnummer-Streifen: 17 Zeichenkästen in 7 Gruppen, darunter die entschlüsselten Felder als Legende."""
    out = ""
    for i, (chars, lab_) in enumerate(FIN_PARTS):
        hl = i in (2, 4, 5)
        cells = "".join(f'<span>{c}</span>' for c in chars)
        out += (f'<div style="display:grid;grid-auto-flow:column;grid-auto-columns:{cw}px;justify-items:center;margin-right:2px;border:var(--lw) solid var(--line);'
                f'{"background:var(--ac);color:var(--onac)" if hl else "background:var(--card)"};font:600 {fs}px/{int(fs * 1.75)}px var(--mono)">{cells}</div>')
    leg = ""
    if labels:
        leg = ('<div style="display:flex;flex-wrap:wrap;gap:2px 10px;margin-top:5px;font-size:' + str(lab_fs) + 'px;line-height:1.25">' +
               "".join(f'<span><b style="{MONO};{"color:var(--ac)" if i in (2, 4, 5) else ""}">{c}</b> {t}</span>'
                       for i, (c, t) in enumerate(FIN_PARTS) if i not in (1, 6)) + '</div>')
    return f'<div style="display:flex">{out}</div>{leg}'


def frame(inner, bg="var(--bg)"):
    return (f'<div style="width:390px;height:844px;position:relative;overflow:hidden;background:{bg};background-image:var(--tex);color:var(--fg);'
            f'font:15px/1.35 var(--font);box-sizing:border-box">{inner}</div>')


def sb(col="var(--fg)"):
    return (f'<div style="display:flex;justify-content:space-between;padding:13px 26px 6px;font:600 14px var(--font);color:{col}">'
            '<span>9:41</span><span>▮▮▮ 82 %</span></div>')


def title(t, size=30, extra=""):
    return f'<div style="{HEAD};font-size:{size}px;line-height:1.02;{extra}">{t}</div>'


def lab(t, extra=""):
    """kleine Feldbeschriftung wie im Prüfbericht"""
    return f'<div style="font:600 11px/1.2 var(--font);letter-spacing:.08em;text-transform:uppercase;color:var(--mute);{extra}">{t}</div>'


def tab_mf(act):
    items = [("home", "Start"), ("doc", "Meine Berichte"), ("user", "Konto")]
    out = ""
    for k, t in items:
        c = "var(--ac)" if k == act else "var(--mute)"
        out += f'<div style="flex:1;text-align:center;color:{c};font-size:11px">{ic(k, 24, 1.7)}<br>{t}</div>'
    return ('<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);'
            f'box-shadow:0 -1px 4px var(--soft);display:flex;padding-top:9px">{out}</div>')


def tab_p1(act, run=False):
    """Platz-1-Leiste: Garage · Berichte · [Besichtigung starten] · Checklisten · Profil, Knopf beschriftet und über der Leiste."""
    items = [("garage", "Garage"), ("docs", "Berichte"), None, ("clip", "Checklisten"), ("user", "Profil")]
    out = ""
    for it in items:
        if it is None:
            t = "Rundgang<br>fortsetzen 3/12" if run else "Besichtigung<br>starten"
            out += (f'<div style="flex:1.5;margin:-18px 4px 0;height:58px;background:var(--ac);color:var(--onac);{BOX};'
                    f'display:flex;align-items:center;justify-content:center;gap:6px;font:700 13px/1.1 var(--font);text-align:left">'
                    f'{ic("walk", 22, 2.2)}<span>{t}</span></div>')
            continue
        k, t = it
        on = k == act
        out += (f'<div style="flex:1;text-align:center;padding-top:7px;border-top:3px solid {"var(--ac)" if on else "transparent"};'
                f'color:{"var(--fg)" if on else "var(--mute)"};font:{"700" if on else "500"} 11px var(--font)">{ic(k, 23, 1.8)}<br>{t}</div>')
    return ('<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);'
            f'border-top:var(--lw) solid var(--line);display:flex;padding:0 4px">{out}</div>')


def btn(t, icon=None, solid=True, extra=""):
    st = ("background:var(--ac);color:var(--onac)" if solid else "background:var(--card);color:var(--fg)")
    return (f'<div style="{FLEX};justify-content:center;gap:8px;height:50px;{BOX};{st};font:700 16px var(--font);{extra}">'
            f'{ic(icon, 20, 2.2) if icon else ""}{t}</div>')


def segs(n_done, cur=None, n=12, h=8, gap=3, labels=False):
    out = ""
    for i in range(1, n + 1):
        if i == cur:
            c = "var(--ac)"
        elif (i in n_done) if isinstance(n_done, (set, frozenset)) else i <= n_done:
            c = "var(--fg)"
        else:
            c = "var(--soft)"
        out += f'<div style="flex:1;height:{h}px;background:{c}"></div>'
    return f'<div style="display:flex;gap:{gap}px">{out}</div>'


def tread_scale(width=330, val=3.0, rear=5.5):
    """Reifenprofil-Skala 0–8 mm: gesetzliche Grenze 1,6 mm, Rat der Fachleute 3/4 mm."""
    px = lambda mm: round(mm / 8 * width, 1)
    ticks = (f'<div style="position:absolute;left:0;top:0;width:{width + 1}px;height:8px;'
             f'background:repeating-linear-gradient(90deg,var(--fg) 0 1px,transparent 1px {px(1)}px)"></div>' +
             "".join(f'<div style="position:absolute;left:{px(i) - 3}px;top:9px;font:11px var(--mono);color:var(--mute)">{i}</div>' for i in (0, 2, 4, 6, 8)))
    return (f'<div style="position:relative;width:{width}px;height:50px">'
            f'<div style="position:absolute;left:0;top:24px;width:{px(1.6)}px;height:14px;background:var(--ac)"></div>'
            f'<div style="position:absolute;left:{px(1.6)}px;top:24px;width:{px(1.4)}px;height:14px;'
            f'background:repeating-linear-gradient(135deg,var(--ac) 0 2px,transparent 2px 6px)"></div>'
            f'<div style="position:absolute;left:{px(3)}px;top:24px;right:0;height:14px;background:var(--soft)"></div>'
            f'{ticks}<div style="position:absolute;left:{px(val) - 1}px;top:20px;width:3px;height:30px;background:var(--fg)"></div>'
            f'<div style="position:absolute;left:{px(rear) - 1}px;top:20px;width:3px;height:30px;background:var(--mute)"></div>'
            f'</div><div style="display:flex;justify-content:space-between;font-size:12px;color:var(--mute);width:{width}px">'
            f'<span>unter 1,6 mm verboten</span><span><b style="color:var(--fg)">vorn 3,0</b> · hinten 5,5 mm</span></div>')


def km_strip(width=330):
    """Kilometer-Plausibilitätsstreifen: üblicher Bereich für 9¾ Jahre (10–15 Tsd./Jahr), Stand 118.400."""
    px = lambda k: round(k / 200 * width, 1)
    return (f'<div style="position:relative;width:{width}px;height:36px;border-bottom:var(--lw) solid var(--line)">'
            f'<div style="position:absolute;left:{px(97)}px;width:{px(146) - px(97)}px;top:8px;height:20px;background:var(--soft)"></div>'
            f'<div style="position:absolute;left:{px(118.4) - 1}px;top:2px;width:3px;height:34px;background:var(--fg)"></div>'
            f'<div style="position:absolute;left:{px(118.4) + 6}px;top:10px;font:700 13px var(--mono)">118.400</div></div>'
            f'<div style="display:flex;justify-content:space-between;width:{width}px;font:11px var(--mono);color:var(--mute);padding-top:3px">'
            f'<span>0</span><span>üblich 97–146 Tsd. km</span><span>200 Tsd.</span></div>')


def spanne(width=330, lo=400, hi=700, mx=1000):
    px = lambda e: round(e / mx * width, 1)
    return (f'<div style="position:relative;width:{width}px;height:18px;background:var(--soft)">'
            f'<div style="position:absolute;left:{px(lo)}px;width:{px(hi) - px(lo)}px;top:0;bottom:0;background:var(--ac)"></div></div>'
            f'<div style="display:flex;justify-content:space-between;width:{width}px;font:11px var(--mono);color:var(--mute);padding-top:2px">'
            f'<span>0 €</span><span>{lo}–{hi} €</span><span>{mx} €</span></div>')


def strip(s, prefix):
    """Leerraum entfernen und mehrfach genutzte Inline-Stile zu Klassen zusammenfassen (Präfix je Variante)."""
    s = re.sub(r">\s+<", "><", s.strip())

    def headcls(m):
        st = m.group(1)
        if HEAD not in st:
            return m.group(0)
        rest = st.replace(HEAD, "").strip(";").replace(";;", ";")
        return f' class="{prefix}h"' + (f' style="{rest}"' if rest else "")
    s = re.sub(r' style="([^"]*)"', headcls, s)
    cnt = Counter(re.findall(r' style="([^"]*)"', s))
    css, n = [], 0
    for st, c in cnt.most_common():
        if c < 2 or len(st) * (c - 1) < 12:
            continue
        n += 1
        cl = f"{prefix}{n}"
        s = s.replace(f' style="{st}"', f' class="{cl}"')
        s = s.replace(f' class="{prefix}h" class="{cl}"', f' class="{prefix}h {cl}"')
        css.append(f".{cl}{{{st}}}")
    css = [f".{prefix} svg{{fill:none;stroke:currentColor;stroke-linecap:square;flex:none}}", f".{prefix}h{{{HEAD}}}"] + css
    s = s.replace("<div ", f'<div class="{prefix}" ', 1)
    i = s.index(">") + 1
    return s[:i] + "<style>" + "".join(css) + "</style>" + s[i:]


def row(l, r, extra="", size=15):
    return (f'<div style="{FLEX};justify-content:space-between;gap:10px;padding:9px 0;border-bottom:1px solid var(--line);font-size:{size}px;{extra}">'
            f'<span>{l}</span><span style="text-align:right">{r}</span></div>')


# ============================================================== 1 GARAGE (Start)
def garage_mf():
    feats = [("km", "Kilometerstände", "Hinweise auf zurückgedrehte Tachos"), ("tire", "Schäden und Unfälle", "Datum, Ort und Reparaturkosten"),
             ("lock", "Diebstahl", "Abgleich mit Fahndungslisten"), ("doc", "Marktwert", "Preisverlauf vergleichbarer Autos")]
    rows = "".join(f'<div style="{FLEX};gap:12px;padding:10px 0"><span style="width:40px;height:40px;border-radius:50%;background:var(--soft);'
                   f'color:var(--ac);display:flex;align-items:center;justify-content:center">{ic(k, 20, 1.8)}</span>'
                   f'<div><div style="font-weight:600">{t}</div><div style="font-size:13px;color:var(--mute)">{s}</div></div></div>' for k, t, s in feats)
    body = (sb() + '<div style="padding:8px 20px">'
            '<div style="font:700 28px/1.15 var(--font);margin:14px 0 8px">Vorgeschichte eines Autos prüfen</div>'
            '<div style="color:var(--mute);margin-bottom:18px">Fahrgestellnummer eingeben und Bericht erhalten.</div>'
            '<div style="background:var(--card);border-radius:calc(var(--radius) + 10px);padding:16px;box-shadow:0 2px 10px var(--soft)">'
            '<div style="height:50px;border:1px solid var(--soft);border-radius:calc(var(--radius) + 6px);display:flex;align-items:center;padding:0 14px;color:var(--mute)">FIN eingeben, z. B. WVWZZZ…</div>'
            '<div style="height:50px;margin-top:12px;border-radius:calc(var(--radius) + 6px);background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center;font-weight:700">Bericht holen</div>'
            '<div style="text-align:center;font-size:13px;color:var(--ac);margin-top:10px">Wo finde ich die FIN?</div></div>'
            f'<div style="font:700 19px var(--font);margin:22px 0 4px">Das steht im Bericht</div>{rows}</div>' + tab_mf("home"))
    return frame(body)


def garage_p1():
    befunde = [("2", "Lack Kotflügel vorn rechts weicht ab", "mittel sicher", True),
               ("11", "Reifen vorn nur 3 mm", "sicher", True),
               ("1", "Spalt Haube rechts breiter", "unsicher", False)]
    bl = "".join(f'<div style="display:flex;gap:7px;padding:6px 0;border-bottom:1px solid var(--line)">'
                 f'<b style="{MONO};font-size:12px;min-width:16px;color:{"var(--ac)" if a else "var(--mute)"}">{n}</b>'
                 f'<div style="font-size:14px;line-height:1.2">{t}<div style="font-size:12px;color:var(--mute)">{s}</div></div></div>'
                 for n, t, s, a in befunde)
    steps = [("FIN", True), ("Rundgang", True), ("Probefahrt", False), ("Papiere", False), ("Verhandeln", False)]
    tl = "".join(f'<div style="flex:1"><div style="height:6px;background:{"var(--fg)" if d else "var(--soft)"}"></div>'
                 f'<div style="font-size:11px;padding-top:3px;color:{"var(--fg)" if d else "var(--mute)"}">{t}</div></div>' for t, d in steps)
    merk = [("Opel Astra K 1.4 Turbo", "2017 · 96.000 km", "11.800 €"), ("Škoda Octavia III 1.4 TSI", "2016 · 134.000 km", "11.400 €")]
    ml = "".join(f'<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid var(--line);font-size:13px">'
                 f'<span>{a} · {b}</span><b style="{MONO}">{c}</b></div>' for a, b, c in merk)
    body = (sb() + '<div style="padding:2px 16px 0">'
            f'<div style="{FLEX};justify-content:space-between">{lab("Garage · 1 von 3")}'
            f'<span style="{FLEX};gap:5px;font:600 13px var(--font);{BOX};padding:5px 8px;background:var(--card)">{ic("scan", 16)}FIN prüfen</span></div>'
            f'{title(CAR["name"], 34, "margin-top:6px")}'
            f'<div style="font:500 14px var(--font);color:var(--mute);margin:3px 0 10px">{CAR["ez"]} · {CAR["km"]} · {CAR["preis"]} · Leipzig</div>'
            f'{fin_strip(18, 15)}'
            f'<div style="display:flex;gap:12px;margin-top:12px"><div style="flex:none">{car(132)}</div>'
            f'<div style="flex:1"><div style="{HEAD};font-size:44px;line-height:.9;color:var(--ac)">3</div>'
            f'<div style="font:600 14px var(--font);margin-bottom:2px">Stellen auffällig, 9 ohne Befund</div>{bl}'
            f'<div style="margin-top:8px;font-size:12px;color:var(--mute)">Nachverhandeln, geschätzt</div>'
            f'<div style="font:700 22px var(--mono)">400–700 €</div></div></div>'
            f'<div style="display:flex;gap:3px;margin-top:10px">{tl}</div>'
            f'<div style="margin-top:8px">{lab("Gemerkt")}{ml}</div></div>' + tab_p1("garage"))
    return frame(body)


def garage_auftrag():
    rows_ = [("Marke · Modell", "Volkswagen Golf VII"), ("Motor", "1.4 TSI, 92 kW"), ("Erstzulassung", "03/2016"),
             ("Kilometer (Tacho)", "118.400"), ("Inserat", "12.900 €"), ("Ort", "privat, Leipzig")]
    tb = "".join(f'<div style="display:flex;border-bottom:1px solid var(--line)"><div style="width:42%;padding:7px 8px;font-size:12px;color:var(--mute);border-right:1px solid var(--line)">{a}</div>'
                 f'<div style="padding:7px 8px;font:600 15px var(--mono)">{b}</div></div>' for a, b in rows_)
    body = (sb() + '<div style="padding:4px 16px">'
            f'{title("Prüfauftrag Nr. 1", 26)}<div style="font-size:13px;color:var(--mute);margin-bottom:10px">angelegt heute 14:02 · Rundgang 12 von 12</div>'
            f'<div style="{BOX};background:var(--card);padding:10px">{lab("Fahrgestellnummer · offline entschlüsselt")}'
            f'<div style="margin-top:6px">{fin_strip(17, 14, True, 12)}</div></div>'
            f'<div style="{BOX};background:var(--card);margin-top:10px">{tb}</div>'
            f'<div style="display:flex;gap:10px;margin-top:12px;align-items:flex-start">{car(96)}'
            f'<div style="flex:1;font-size:14px"><b>Befund:</b> 2 Stellen auffällig (2, 11), 2 nachsehen (1, 6).'
            f'<div style="margin-top:8px;font:700 20px var(--mono);color:var(--ac)">−400 bis −700 €</div>'
            f'<div style="font-size:12px;color:var(--mute)">Verhandlungsspielraum</div></div></div>'
            f'<div style="margin-top:12px">{btn("Prüfbericht öffnen", "doc")}</div></div>' + tab_p1("garage"))
    return frame(body)


def garage_zeitleiste():
    steps = [("14:02", "Fahrgestellnummer", "Golf VII, Modelljahr 2016, Wolfsburg – passt zum Inserat.", "d"),
             ("14:09", "Rundgang, 12 Stationen", "2 auffällig: Lack Kotflügel vorn rechts, Reifen vorn 3 mm.", "a"),
             ("jetzt", "Probefahrt", "Kalt starten, Kupplung, Geradeauslauf, Bremsen.", "n"),
             ("", "Papiere", "Serviceheft, HU-Bericht, Rechnungen, Fahrzeugbrief.", "o"),
             ("", "Verhandeln", "Spielraum 400–700 € aus 3 Punkten.", "o")]
    tl = ""
    for t, h, s, k in steps:
        dot = {"d": "background:var(--fg)", "a": "background:var(--ac)", "n": "background:var(--bg);border:3px solid var(--ac)", "o": "background:var(--bg);border:1.5px solid var(--mute)"}[k]
        tl += (f'<div style="display:flex;gap:10px"><div style="width:44px;text-align:right;font:12px var(--mono);color:var(--mute);padding-top:2px">{t}</div>'
               f'<div style="position:relative;width:16px"><div style="position:absolute;left:7px;top:0;bottom:0;width:2px;background:var(--soft)"></div>'
               f'<div style="position:relative;width:16px;height:16px;border-radius:50%;box-sizing:border-box;{dot}"></div></div>'
               f'<div style="flex:1;padding-bottom:14px"><div style="font:700 {"19" if k == "n" else "16"}px var(--font)">{h}</div>'
               f'<div style="font-size:13px;color:var(--mute)">{s}</div></div></div>')
    body = (sb() + '<div style="padding:4px 16px">'
            f'{lab("Garage")}{title("Golf VII · 118.400 km", 28, "margin:4px 0 2px")}'
            f'<div style="font:13px var(--mono);color:var(--mute);margin-bottom:14px">{CAR["fin"]}</div>{tl}'
            f'<div style="display:flex;gap:10px;align-items:center;border-top:var(--lw) solid var(--line);padding-top:10px">{car(70, nums=False)}'
            f'<div style="font-size:13px">{legend(12)}<div style="margin-top:6px">Gemerkt: Astra K (11.800 €), Octavia III (11.400 €)</div></div></div></div>'
            + tab_p1("garage"))
    return frame(body)


def garage_karte():
    body = (sb() + '<div style="padding:2px 16px">'
            f'<div style="{FLEX};justify-content:space-between">{title("Golf VII 1.4 TSI", 26)}<span style="font:700 16px var(--mono)">12.900 €</span></div>'
            f'<div style="display:flex;justify-content:center;margin-top:4px">{car(206, lines=True, r=8)}</div>'
            f'<div style="display:flex;justify-content:space-between;margin-top:2px">{legend(12)}</div>'
            f'<div style="margin-top:10px">{fin_strip(18, 15, True, 12)}</div>'
            f'<div style="display:flex;gap:8px;margin-top:10px"><div style="flex:1;{BOX};padding:8px;background:var(--card)">{lab("Reifen vorn")}<b style="font:700 20px var(--mono)">3,0 mm</b></div>'
            f'<div style="flex:1.4;{BOX};padding:8px;background:var(--card)">{lab("Nachverhandeln")}<b style="font:700 20px var(--mono);color:var(--ac)">400–700 €</b></div></div>'
            '<div style="font-size:12px;color:var(--mute);margin-top:8px">Gemerkt: Opel Astra K · Škoda Octavia III</div></div>' + tab_p1("garage"))
    return frame(body)


# ============================================================== 2 RUNDGANG (Foto-Station)
def guide_svg(w=300):
    """Schablone vordere rechte Ecke: Radlauf, Scheinwerfer, Haubenkante, Spalt."""
    return (f'<svg width="{w}" height="{int(w * .62)}" viewBox="0 0 300 186" style="stroke:var(--oncam)" stroke-width="2" stroke-dasharray="8 6">'
            '<path d="M12 176V70Q120 48 214 54L292 82V150H170M12 176H52M150 176a50 50 0 0 0-100 0"/>'
            '<path d="M214 54 206 104H292M218 64 288 86 286 100 214 96Z" stroke-dasharray="3 5"/>'
            '<path d="M100 176a34 34 0 1 1 0.1 0" stroke-dasharray="2 6"/></svg>')


def rund_mf():
    body = (sb() + '<div style="padding:6px 20px">'
            '<div style="display:flex;justify-content:space-between;font-size:13px;color:var(--mute)"><span>‹ Zurück</span><span>Schritt 2 von 12</span></div>'
            '<div style="height:6px;border-radius:3px;background:var(--soft);margin:8px 0 16px"><div style="width:17%;height:6px;border-radius:3px;background:var(--ac)"></div></div>'
            '<div style="font:700 24px/1.2 var(--font)">Fotografiere den Kotflügel vorn rechts</div>'
            '<div style="color:var(--mute);margin:6px 0 14px">Halte das Handy etwa einen Meter entfernt.</div>'
            '<div style="height:330px;border-radius:calc(var(--radius) + 12px);background:var(--cam);display:flex;align-items:center;justify-content:center">'
            f'{guide_svg(280)}</div>'
            '<div style="display:flex;gap:10px;background:var(--card);border-radius:calc(var(--radius) + 10px);padding:12px;margin-top:14px;box-shadow:0 2px 8px var(--soft)">'
            f'<span style="width:34px;height:34px;border-radius:50%;background:var(--soft);color:var(--ac);display:flex;align-items:center;justify-content:center">{ic("info", 18)}</span>'
            '<div style="font-size:14px">Achte auf gleichmäßiges Licht und ein scharfes Bild.</div></div>'
            '<div style="height:52px;margin-top:16px;border-radius:calc(var(--radius) + 6px);background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center;font-weight:700">Foto aufnehmen</div>'
            '<div style="text-align:center;color:var(--ac);margin-top:12px">Überspringen</div></div>')
    return frame(body)


def rund_p1():
    tips = [("Lack im Gegenlicht", "schräg ansehen: Wellen, anderer Farbton als die Tür?"),
            ("Spalt Haube – Kotflügel", "überall gleich breit wie links (Station 8)?"),
            ("Radlauf innen", "Rostblasen, frischer Unterbodenschutz?")]
    tl = "".join(f'<div style="display:flex;gap:8px;padding:6px 0;border-bottom:1px solid var(--line)"><b style="{MONO};color:var(--ac);font-size:13px">{i}</b>'
                 f'<div style="font-size:16px;line-height:1.25"><b>{a}</b> – {b}</div></div>' for i, (a, b) in enumerate(tips, 1))
    cam = (f'<div style="position:relative;height:392px;background:var(--cam);color:var(--bg)">{sb("var(--oncam)")}'
           f'<div style="position:absolute;left:12px;top:44px;background:var(--bg);color:var(--fg);{BOX};padding:6px 9px">'
           f'<div style="font:700 12px var(--mono);color:var(--ac)">STATION 02 / 12</div>{title("Kotflügel vorn rechts", 22)}</div>'
           f'<div style="position:absolute;right:10px;top:42px;background:var(--bg);{BOX};padding:2px 4px">{car(52, STATE_RUN, nums=False, r=11)}</div>'
           f'<div style="position:absolute;left:44px;top:170px">{guide_svg(300)}</div>'
           '<div style="position:absolute;left:12px;bottom:10px;font:600 13px var(--font);color:var(--oncam)">Rahmen an Rad und Scheinwerfer ausrichten · ca. 1 m</div></div>')
    body = (cam + '<div style="padding:10px 16px 0">' + segs(set([1, 8, 9, 10]), cur=2) +
            '<div style="display:flex;justify-content:space-between;font:11px var(--mono);color:var(--mute);margin-top:3px"><span>4 fertig</span><span>noch ca. 9 Min.</span></div>'
            f'<div style="margin-top:6px">{lab("Worauf achten")}{tl}</div>'
            f'<div style="margin-top:8px;font-size:13px;display:flex;gap:6px"><b style="{MONO};color:var(--mute)">01</b>'
            '<span>Zuletzt ausgewertet: Spalt Haube rechts breiter – <b>unsicher</b>, bitte bei Station 8 vergleichen.</span></div></div>'
            '<div style="position:absolute;left:16px;right:16px;bottom:22px;display:flex;align-items:center;justify-content:space-between">'
            f'<span style="{FLEX};gap:6px;font:600 15px var(--font);color:var(--mute)">{ic("skip", 18)}Überspringen</span>'
            f'<span style="width:74px;height:74px;border-radius:50%;border:4px solid var(--fg);display:flex;align-items:center;justify-content:center">'
            '<span style="width:58px;height:58px;border-radius:50%;background:var(--ac)"></span></span>'
            f'<span style="font:600 15px var(--font);text-align:right">1 von 4<br><span style="color:var(--mute);font-size:12px">Fotos</span></span></div>')
    return frame(body)


def rund_liste():
    pts = [("Farbton gleich wie Tür?", "fotografiert", True), ("Spalt zur Haube gleich breit?", "fotografiert", True),
           ("Radlauf innen ohne Rost?", "Foto fehlt", False), ("Scheinwerfer klar, nicht beschlagen?", "Foto fehlt", False)]
    pl = "".join(f'<div style="{FLEX};gap:10px;padding:10px 0;border-bottom:1px solid var(--line)">'
                 f'<span style="width:54px;height:40px;{BOX};background:{"var(--cam)" if d else "var(--soft)"}"></span>'
                 f'<div style="flex:1"><div style="font:600 16px var(--font)">{t}</div><div style="font-size:12px;color:{"var(--fg)" if d else "var(--ac)"}">{s}</div></div>'
                 f'<span style="color:var(--ac)">{ic("cam", 24)}</span></div>' for t, s, d in pts)
    body = (sb() + '<div style="padding:4px 16px">'
            f'<div style="{FLEX};justify-content:space-between">{lab("Rundgang · Station 2 von 12")}<span style="color:var(--mute)">{ic("x", 20)}</span></div>'
            f'{title("Kotflügel vorn rechts", 30, "margin:4px 0 8px")}' + segs(set([1, 8, 9, 10]), cur=2, h=6) +
            f'<div style="height:200px;background:var(--cam);margin-top:12px;display:flex;align-items:center;justify-content:center;{BOX}">{guide_svg(240)}</div>'
            f'<div style="margin-top:8px">{lab("Prüfpunkte dieser Station")}{pl}</div>'
            f'<div style="margin-top:14px;display:flex;gap:10px">{btn("Weiter zu 3", "chev", True, "flex:1")}'
            f'{btn("Überspringen", None, False, "flex:.8;font-size:14px")}</div></div>')
    return frame(body)


def rund_weg():
    body = (sb() + '<div style="padding:2px 16px">'
            f'{lab("Rundgang im Uhrzeigersinn")}{title("2 · Kotflügel vorn rechts", 24, "margin:4px 0 0")}'
            f'<div style="display:flex;gap:6px;align-items:flex-start;margin-top:6px"><div>{car(170, STATE_RUN, r=9)}</div>'
            f'<div style="flex:1;font-size:13px;padding-top:8px"><b style="font-size:15px">Nächste Schritte</b>'
            f'<div style="border-left:3px solid var(--ac);padding:4px 8px;margin:6px 0">2 Kotflügel vorn rechts<br><span style="color:var(--mute)">jetzt</span></div>'
            f'<div style="border-left:3px solid var(--soft);padding:4px 8px">11 Reifen und Bremsen</div>'
            f'<div style="border-left:3px solid var(--soft);padding:4px 8px;margin-top:4px">3 Türen rechts</div></div></div>'
            f'<div style="position:relative;height:196px;background:var(--cam);margin-top:10px;{BOX};display:flex;align-items:center;justify-content:center">{guide_svg(220)}'
            '<span style="position:absolute;left:8px;bottom:6px;color:var(--oncam);font-size:12px">Lack schräg ansehen, Spalt zur Haube</span></div>'
            '<div style="display:flex;align-items:center;justify-content:space-between;margin-top:12px">'
            '<span style="color:var(--mute)">Überspringen</span><span style="width:66px;height:66px;border-radius:50%;background:var(--ac);border:4px solid var(--fg);box-sizing:border-box"></span>'
            '<span style="font-size:13px">Foto 1 / 4</span></div></div>')
    return frame(body)


def rund_voll():
    body = (f'<div style="position:absolute;inset:0;background:var(--cam)"></div>{sb("var(--oncam)")}'
            '<div style="position:absolute;left:12px;right:12px;top:44px;display:flex;gap:3px">' +
            "".join(f'<div style="flex:1;height:5px;background:{"var(--ac)" if i == 2 else ("var(--oncam)" if i in (1, 8, 9, 10) else "var(--mute)")}"></div>' for i in range(1, 13)) +
            '</div><div style="position:absolute;left:14px;top:60px;color:var(--oncam)">'
            f'<div style="font:700 13px var(--mono);color:var(--ac)">02</div>{title("Kotflügel vorn rechts", 30)}</div>'
            f'<div style="position:absolute;left:30px;top:250px">{guide_svg(330)}</div>'
            '<div style="position:absolute;left:14px;right:14px;top:500px;color:var(--oncam);font:500 16px/1.35 var(--font)">'
            'Schräg gegen das Licht: Hat der Kotflügel denselben Farbton wie die Tür? Ist der Spalt zur Haube so breit wie links?</div>'
            '<div style="position:absolute;left:0;right:0;bottom:0;height:150px;background:var(--bg);display:flex;align-items:center;justify-content:space-around">'
            f'<span style="color:var(--mute);text-align:center;font-size:13px">{ic("skip", 22)}<br>Überspringen</span>'
            '<span style="width:78px;height:78px;border-radius:50%;border:4px solid var(--fg);display:flex;align-items:center;justify-content:center"><span style="width:62px;height:62px;border-radius:50%;background:var(--ac)"></span></span>'
            f'<span style="text-align:center;font-size:13px">{ic("flash", 22)}<br>Licht</span></div>')
    return frame(body, "var(--cam)")


# ============================================================== 3 PRÜFBERICHT
def bericht_mf():
    secs = [("km", "Kilometerstand", "6 Einträge · keine Auffälligkeit"), ("tire", "Schäden", "1 Eintrag gefunden"),
            ("lock", "Diebstahl", "nicht gemeldet"), ("doc", "Marktwert", "12.300–13.400 €"), ("cam", "Fotos", "4 historische Fotos")]
    cards = "".join(f'<div style="{FLEX};gap:12px;background:var(--card);border-radius:calc(var(--radius) + 10px);padding:12px;margin-bottom:10px;box-shadow:0 1px 6px var(--soft)">'
                    f'<span style="width:38px;height:38px;border-radius:50%;background:var(--soft);color:var(--ac);display:flex;align-items:center;justify-content:center">{ic(k, 19)}</span>'
                    f'<div style="flex:1"><div style="font-weight:700">{t}</div><div style="font-size:13px;color:var(--mute)">{s}</div></div>{ic("chev", 18)}</div>' for k, t, s in secs)
    chart = ('<svg width="320" height="70" viewBox="0 0 320 70" style="stroke:var(--ac)" stroke-width="2.5"><path d="M0 64L60 52 120 40 180 30 240 18 300 8"/>'
             '<path d="M0 66H320" style="stroke:var(--soft)" stroke-width="1"/></svg>')
    body = (sb() + '<div style="padding:6px 16px">'
            '<div style="font:700 24px var(--font)">Volkswagen Golf</div><div style="font-size:13px;color:var(--mute)">WVWZZZAUZGW123456 · 2016</div>'
            '<div style="background:var(--card);border-radius:calc(var(--radius) + 10px);padding:14px;margin:14px 0;box-shadow:0 1px 6px var(--soft)">'
            f'<div style="font-weight:700;margin-bottom:6px">Kilometerverlauf</div>{chart}</div>{cards}'
            '<div style="height:50px;border-radius:calc(var(--radius) + 6px);background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center;font-weight:700">PDF herunterladen</div></div>'
            + tab_mf("doc"))
    return frame(body)


BEFUNDE = [
    ("2", "Lack Kotflügel vorn rechts weicht ab", "mittel sicher", "Im Gegenlicht heller als die Tür, feinere Oberfläche – wahrscheinlich nachlackiert.", "200–300 €", "a"),
    ("11", "Reifen vorn 3,0 mm", "sicher", "Zwei neue Sommerreifen werden bald fällig.", "200–300 €", "a"),
    ("1", "Spalt Haube rechts 2 mm breiter", "unsicher", "Kann Einstellung sein; zusammen mit Befund 2 nachfragen.", "0–100 €", "p"),
]


def bericht_p1():
    bl = ""
    for n, t, s, g, e, k in BEFUNDE:
        bl += (f'<div style="display:flex;gap:10px;padding:8px 0;border-bottom:1px solid var(--line)">'
               f'<div style="width:5px;background:{"var(--ac)" if k == "a" else "var(--soft)"}"></div>'
               f'<div style="flex:1"><div style="{FLEX};justify-content:space-between;gap:6px"><b style="font-size:15px;line-height:1.2">{t}</b>'
               f'<span style="font:700 13px var(--mono);white-space:nowrap">{e}</span></div>'
               f'<div style="font-size:12px;color:var(--mute);margin-top:2px"><b style="color:var(--fg)">{s}</b> · Station {n} · {g}</div></div></div>')
    body = (sb() + '<div style="padding:2px 16px">'
            f'<div style="{FLEX};justify-content:space-between">{lab("Prüfbericht · Golf VII · heute 14:21")}<span style="{FLEX};gap:4px;font:600 13px var(--font)">{ic("share", 16)}PDF</span></div>'
            f'{title("Kaufbar – aber nur mit Abschlag.", 32, "margin:6px 0 4px")}'
            '<div style="font-size:14px;color:var(--mute)">3 Befunde, 9 Stationen ohne Befund. Kein Gutachten – eine Einschätzung aus 21 Fotos.</div>'
            f'<div style="margin-top:10px;display:flex;justify-content:space-between;align-items:baseline">{lab("Spanne, geschätzt")}<b style="font:700 26px var(--mono);color:var(--ac)">400–700 €</b></div>'
            f'{spanne(358)}{bl}'
            f'<div style="margin-top:10px">{lab("Reifenprofil", "margin-bottom:4px")}{tread_scale(358)}</div>'
            f'<div style="margin-top:8px">{lab("Kilometer passend zum Alter?", "margin-bottom:2px")}{km_strip(358)}</div>'
            '<div style="font-size:12px;color:var(--mute);margin-top:4px">Lenkrad, Pedale, Fahrersitz: Abnutzung passt zu 118.400 km.</div></div>'
            + tab_p1("docs"))
    return frame(body)


def bericht_tabelle():
    rows_ = [("1", "Front", "Spalt Haube +2 mm", "unsicher", "p"), ("2", "Kotflügel v. r.", "Lack weicht ab", "mittel", "a"),
             ("3", "Türen rechts", "ohne Befund", "", "o"), ("4", "Seitenwand h. r.", "ohne Befund", "", "o"), ("5", "Heck", "ohne Befund", "", "o"),
             ("6", "Seitenwand h. l.", "Rostansatz Radlauf?", "unsicher", "p"), ("7", "Türen links", "ohne Befund", "", "o"),
             ("8", "Kotflügel v. l.", "ohne Befund", "", "o"), ("9", "Motorraum", "trocken, sauber", "", "o"), ("10", "Cockpit", "km plausibel", "sicher", "o"),
             ("11", "Reifen", "vorn 3,0 mm", "sicher", "a"), ("12", "Kofferraum", "ohne Befund", "", "o")]
    tb = "".join(f'<div style="display:flex;border-bottom:1px solid var(--line);font-size:13px;{"background:var(--soft)" if k != "o" else ""}">'
                 f'<span style="width:26px;padding:6px 4px;{MONO};{"color:var(--ac);font-weight:700" if k == "a" else ""}">{n}</span><span style="width:118px;padding:6px 4px">{s}</span>'
                 f'<span style="flex:1;padding:6px 4px;{"font-weight:700" if k != "o" else "color:var(--mute)"}">{b}</span><span style="width:62px;padding:6px 4px;font-size:12px">{c}</span></div>'
                 for n, s, b, c, k in rows_)
    body = (sb() + '<div style="padding:2px 16px">'
            f'{title("Prüfprotokoll", 30)}<div style="font-size:13px;color:var(--mute);margin-bottom:8px">VW Golf VII 1.4 TSI · {CAR["fin"]}</div>'
            f'<div style="{BOX};background:var(--card)"><div style="display:flex;font:600 11px var(--font);text-transform:uppercase;letter-spacing:.06em;color:var(--mute);border-bottom:var(--lw) solid var(--line)">'
            '<span style="width:26px;padding:5px 4px">Nr</span><span style="width:118px;padding:5px 4px">Stelle</span><span style="flex:1;padding:5px 4px">Befund</span><span style="width:62px;padding:5px 4px">Sicher</span></div>'
            f'{tb}</div>'
            f'<div style="display:flex;justify-content:space-between;margin-top:10px;font:700 18px var(--font)"><span>Nachverhandeln</span><span style="{MONO};color:var(--ac)">400–700 €</span></div>'
            f'<div style="display:flex;gap:10px;margin-top:10px">{btn("Als PDF teilen", "share", True, "flex:1")}{btn("Fragen", None, False, "flex:.6")}</div></div>'
            + tab_p1("docs"))
    return frame(body)


def bericht_karte():
    bl = "".join(f'<div style="display:flex;gap:8px;padding:7px 0;border-bottom:1px solid var(--line)"><b style="{MONO};width:22px;color:{"var(--ac)" if k == "a" else "var(--fg)"}">{n}</b>'
                 f'<div style="flex:1;font-size:14px"><b>{t}</b><div style="font-size:12px;color:var(--mute)">{s} · {e}</div></div></div>' for n, t, s, g, e, k in BEFUNDE)
    body = (sb() + '<div style="padding:2px 16px">'
            f'{lab("Prüfbericht")}{title("Golf VII · 3 Befunde", 26, "margin:4px 0")}'
            f'<div style="display:flex;gap:8px"><div>{car(150)}</div>'
            f'<div style="flex:1;padding-top:10px">{legend(12)}<div style="margin-top:14px">{lab("Spielraum")}<b style="font:700 26px/1.1 var(--mono);color:var(--ac)">400–<br>700 €</b></div>'
            '<div style="margin-top:10px;font-size:13px">Kilometer passen zum Alter und zur Abnutzung.</div></div></div>'
            f'{bl}<div style="margin-top:12px">{btn("Verhandlungsliste", "chev")}</div></div>' + tab_p1("docs"))
    return frame(body)


def bericht_zettel():
    args = [("Kotflügel vorn rechts nachlackiert?", "Frage nach Rechnung oder Unfall.", "200–300 €"),
            ("Reifen vorn 3,0 mm", "Zwei neue Sommerreifen 205/55 R16.", "200–300 €"),
            ("Spalt Haube rechts", "Nur zusammen mit Punkt 1 ansprechen.", "0–100 €")]
    al = "".join(f'<div style="display:flex;gap:10px;padding:10px 0;border-bottom:1px dashed var(--line)"><b style="{HEAD};font-size:22px;color:var(--ac)">{i}</b>'
                 f'<div style="flex:1"><b>{a}</b><div style="font-size:13px;color:var(--mute)">{b}</div></div><b style="{MONO};font-size:14px">{c}</b></div>'
                 for i, (a, b, c) in enumerate(args, 1))
    body = (sb() + '<div style="padding:4px 18px">'
            f'{lab("Verhandlungszettel")}<div style="display:flex;align-items:baseline;gap:10px;margin-top:8px"><span style="font:500 18px var(--mono);text-decoration:line-through;color:var(--mute)">12.900 €</span>'
            f'{title("12.200–12.500 €", 34)}</div><div style="font-size:14px">realistischer Preis nach den Befunden</div>'
            f'<div style="margin-top:14px">{al}</div>'
            '<div style="margin-top:12px;font-size:13px;color:var(--mute)">Ohne Befund: Türen, Heck, Motorraum (trocken), Kofferraum, Tacho passend zu 118.400 km.</div>'
            f'<div style="margin-top:14px;{BOX};padding:10px;background:var(--card);font-size:14px"><b>Satz für den Verkäufer:</b> „Der rechte Kotflügel ist nachlackiert und vorn brauchen '
            'die Reifen bald Ersatz. Bei 12.300 € nehme ich ihn heute.“</div>'
            f'<div style="margin-top:12px">{btn("Ganzen Bericht teilen (PDF)", "share")}</div></div>' + tab_p1("docs"))
    return frame(body)


# ============================================================== 4 MENÜLEISTE (gezeigt auf „Checklisten“)
CHECK = [("Haube kalt? Motor lief vorher nicht", True), ("Kaltstart: kein Klappern, kein blauer Rauch", True),
         ("Keine Warnleuchte nach dem Start", True), ("Kupplung greift nicht erst ganz oben", False),
         ("Geradeauslauf bei 80 km/h, Lenkrad gerade", False), ("Bremsen: zieht nicht zur Seite", False),
         ("Klimaanlage kühlt in 2 Minuten", False)]


def checkliste(n=7, size=16):
    out = ""
    for t, d in CHECK[:n]:
        out += (f'<div style="{FLEX};gap:12px;padding:10px 0;border-bottom:1px solid var(--line)">'
                f'<span style="width:24px;height:24px;{BOX};display:flex;align-items:center;justify-content:center;'
                f'{"background:var(--fg);color:var(--bg)" if d else "background:var(--card)"}">{ic("check", 16, 3) if d else ""}</span>'
                f'<span style="font-size:{size}px;{"color:var(--mute);text-decoration:line-through" if d else ""}">{t}</span></div>')
    return out


def check_kopf(sz=32):
    chips = "".join(f'<span style="padding:6px 9px;{BOX};font:600 13px var(--font);white-space:nowrap;{"background:var(--fg);color:var(--bg)" if i == 0 else "background:var(--card)"}">{t}</span>'
                    for i, t in enumerate(["Probefahrt 3/11", "Papiere 2/7", "Kaufvertrag", "Fragen 5"]))
    return (title("Checklisten", sz) + f'<div style="display:flex;gap:6px;margin:8px 0 4px;overflow:hidden">{chips}</div>'
            '<div style="font-size:13px;color:var(--mute)">VW Golf VII · gehört zum Bericht von heute</div>')


def menue_mf():
    faq = ["Wo finde ich die Fahrgestellnummer?", "Was steht in einem Bericht?", "Wie bekomme ich mein Geld zurück?", "Kann ich auch ein Kennzeichen eingeben?"]
    fl = "".join(f'<div style="{FLEX};justify-content:space-between;padding:13px 0;border-bottom:1px solid var(--soft)"><span>{t}</span>{ic("chev", 18)}</div>' for t in faq)
    body = (sb() + '<div style="padding:8px 20px"><div style="font:700 28px var(--font);margin:8px 0 6px">Hilfe</div>'
            '<div style="font-size:14px;color:var(--mute);margin-bottom:8px">Häufige Fragen zu Berichten und Guthaben.</div>' + fl +
            '<div style="background:var(--card);border-radius:calc(var(--radius) + 10px);padding:14px;margin-top:16px;box-shadow:0 1px 6px var(--soft)">'
            '<b>Noch Fragen?</b><div style="font-size:14px;color:var(--mute)">Schreib unserem Kundendienst.</div></div></div>'
            + tab_mf("user"))
    return frame(body)


def menue_p1():
    body = (sb() + '<div style="padding:4px 16px">' + check_kopf() + '<div style="margin:8px 0 2px">' + segs(3, n=11, h=10) + '</div>' + checkliste() +
            f'<div style="margin-top:12px;{BOX};background:var(--card);padding:10px;font-size:14px;line-height:1.35"><b>Warum die Haube?</b> Ist sie warm, wurde '
            'der Motor vorgewärmt – Startprobleme und Klappern beim Kaltstart bleiben dann verborgen. Lieber einen neuen Termin ausmachen.</div></div>'
            + tab_p1("clip"))
    return frame(body)


def tab_band(act):
    items = [("garage", "Garage"), ("docs", "Berichte"), ("clip", "Checklisten"), ("user", "Profil")]
    tabs = "".join(f'<div style="flex:1;text-align:center;padding-top:6px;color:{"var(--fg)" if k == act else "var(--mute)"};font:{"700" if k == act else "500"} 11px var(--font)">'
                   f'{ic(k, 22, 1.8)}<br>{t}</div>' for k, t in items)
    return ('<div style="position:absolute;left:0;right:0;bottom:0;background:var(--bg);border-top:var(--lw) solid var(--line)">'
            f'<div style="{FLEX};justify-content:space-between;background:var(--ac);color:var(--onac);padding:10px 16px;font:700 16px var(--font)">'
            f'<span style="{FLEX};gap:8px">{ic("walk", 22, 2.2)}Besichtigung starten</span><span style="font:500 12px var(--font)">12 Stationen · 15 Min. ›</span></div>'
            f'<div style="display:flex;height:62px">{tabs}</div></div>')


def menue_band():
    body = sb() + '<div style="padding:4px 16px">' + check_kopf() + checkliste(6) + '</div>' + tab_band("clip")
    return frame(body)


def tab_text(act):
    items = ["Garage", "Berichte", "Checklisten", "Profil"]
    t = "".join(f'<span style="padding:6px 0;border-bottom:3px solid {"var(--ac)" if x == act else "transparent"};font:{"700" if x == act else "500"} 14px var(--font);'
                f'color:{"var(--fg)" if x == act else "var(--mute)"}">{x}</span>' for x in items)
    return ('<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:var(--lw) solid var(--line);'
            f'display:flex;align-items:flex-start;justify-content:space-between;padding:10px 14px 0;gap:8px">{t}'
            f'<span style="background:var(--ac);color:var(--onac);{BOX};padding:6px 8px;font:700 13px var(--font);margin-top:-2px">+ Besichtigung</span></div>')


def menue_text():
    body = sb() + '<div style="padding:4px 16px">' + check_kopf() + checkliste() + '</div>' + tab_text("Checklisten")
    return frame(body)


def tab_num(act):
    items = [("garage", "Garage"), ("docs", "Berichte"), None, ("clip", "Listen"), ("user", "Profil")]
    out = ""
    for it in items:
        if it is None:
            out += (f'<div style="width:84px;height:84px;margin-top:-26px;background:var(--fg);color:var(--bg);{BOX};display:flex;flex-direction:column;'
                    f'align-items:center;justify-content:center"><b style="{HEAD};font-size:30px;line-height:1;color:var(--ac)">12</b>'
                    '<span style="font:600 11px/1.1 var(--font);text-align:center">Stationen<br>starten</span></div>')
            continue
        k, t = it
        out += (f'<div style="flex:1;text-align:center;padding-top:10px;color:{"var(--fg)" if k == act else "var(--mute)"};font:600 11px var(--font)">'
                f'{ic(k, 22, 1.8)}<br>{t}</div>')
    return ('<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);border-top:var(--lw) solid var(--line);'
            f'display:flex;align-items:flex-start;padding:0 6px">{out}</div>')


def menue_block():
    body = sb() + '<div style="padding:4px 16px">' + check_kopf() + checkliste() + '</div>' + tab_num("clip")
    return frame(body)


# ============================================================== 5 BERICHTE / VERGLEICH
CARS3 = [("Golf VII", "12.900", "118.400", "2016", "3", "400–700", "3,0", "12.200–12.500", {1: "p", 2: "a", 11: "a"}),
         ("Astra K", "11.800", "96.000", "2017", "1", "200–400", "5,5", "11.400–11.600", {6: "p"}),
         ("Octavia III", "11.400", "134.000", "2016", "5", "900–1.400", "2,1", "10.000–10.500", {1: "a", 4: "a", 11: "a", 9: "p", 7: "p"})]


def berichte_mf():
    reps = [("Volkswagen Golf", "WVWZZZAUZGW123456", "14.12.2026"), ("Opel Astra", "W0LBD6EB5HG012345", "11.12.2026"),
            ("Škoda Octavia", "TMBAG7NE6G0123456", "09.12.2026")]
    cards = "".join(f'<div style="background:var(--card);border-radius:calc(var(--radius) + 10px);padding:14px;margin-bottom:12px;box-shadow:0 1px 6px var(--soft)">'
                    f'<div style="font:700 17px var(--font)">{a}</div><div style="font-size:13px;color:var(--mute)">{b}</div>'
                    f'<div style="display:flex;justify-content:space-between;margin-top:10px;font-size:13px"><span style="color:var(--mute)">{c}</span>'
                    f'<span style="color:var(--ac);font-weight:700">Bericht ansehen ›</span></div></div>' for a, b, c in reps)
    body = (sb() + '<div style="padding:8px 16px"><div style="font:700 28px var(--font);margin:8px 0 14px">Meine Berichte</div>' + cards +
            '<div style="height:50px;border-radius:calc(var(--radius) + 6px);border:1.5px solid var(--ac);color:var(--ac);display:flex;align-items:center;justify-content:center;font-weight:700">Neuen Bericht holen</div></div>'
            + tab_mf("doc"))
    return frame(body)


def berichte_p1():
    def col(c, best=False):
        name, preis, km, j, nb, sp, rf, real, st = c
        s = {i: "o" for i in range(1, 13)}
        s.update(st)
        return (f'<div style="flex:1;min-width:0;padding:0 4px;{"background:var(--card);" if best else ""}">'
                f'<div style="{HEAD};font-size:18px;text-align:center;padding-top:4px">{name}</div>'
                f'<div style="display:flex;justify-content:center">{car(78, s, nums=False, r=10)}</div></div>')
    rows_ = [("Preis", 1, "€"), ("Kilometer", 2, ""), ("Befunde", 4, ""), ("Spielraum", 5, "€"), ("Reifen vorn", 6, "mm"), ("realistisch, geschätzt", 7, "€")]
    tb = ""
    for lbl, idx, u in rows_:
        cells = "".join(f'<div style="flex:1;text-align:center;font:{"700" if idx in (4, 7) else "500"} {"13" if idx == 7 else "15"}px var(--mono);'
                        f'{"color:var(--ac);" if (idx == 4 and c[4] == "5") or (idx == 6 and c[6] == "2,1") else ""}">{c[idx]}</div>' for c in CARS3)
        tb += (f'<div style="border-bottom:1px solid var(--line);padding:5px 0">{lab(f"{lbl} {u}".strip(), "padding:0 2px")}'
               f'<div style="display:flex">{cells}</div></div>')
    others = row('Golf VI 1.6 TDI <span style="font-size:12px;color:var(--mute)">03.12.</span>', '<span style="font-size:13px">verworfen</span>', size=14) + \
        row('BMW 118i F20 <span style="font-size:12px;color:var(--mute)">28.11.</span>', '<span style="font-size:13px">5 Befunde</span>', size=14)
    body = (sb() + '<div style="padding:2px 12px">'
            f'<div style="{FLEX};justify-content:space-between">{title("Berichte", 30)}<span style="{FLEX};gap:4px;font:600 13px var(--font)">{ic("share", 16)}PDF</span></div>'
            f'<div style="display:flex;{BOX};margin:6px 0 6px;font:600 14px var(--font)"><span style="flex:1;text-align:center;padding:6px;background:var(--fg);color:var(--bg)">Vergleich (3)</span>'
            '<span style="flex:1;text-align:center;padding:6px">Alle (5)</span></div>'
            f'<div style="display:flex">{"".join(col(c, i == 1) for i, c in enumerate(CARS3))}</div>{tb}'
            '<div style="font-size:12px;color:var(--mute);padding:4px 2px">Unterlegt: wenigste Befunde je Euro. Reifen und Lack schon abgezogen.</div>'
            f'<div style="padding:0 2px">{others}</div></div>' + tab_p1("docs"))
    return frame(body)


def berichte_liste():
    reps = [("VW Golf VII 1.4 TSI", "heute · 3 Befunde · 400–700 €", True), ("Opel Astra K 1.4 Turbo", "11.12. · 1 Befund · 200–400 €", True),
            ("Škoda Octavia III 1.4 TSI", "09.12. · 5 Befunde · 900–1.400 €", False), ("VW Golf VI 1.6 TDI", "03.12. · verworfen", False),
            ("BMW 118i F20", "28.11. · 5 Befunde · 1.100–1.600 €", False)]
    rl = "".join(f'<div style="{FLEX};gap:12px;padding:12px 0;border-bottom:1px solid var(--line)">'
                 f'<span style="width:26px;height:26px;{BOX};display:flex;align-items:center;justify-content:center;{"background:var(--ac);color:var(--onac)" if s else "background:var(--card)"}">{ic("check", 16, 3) if s else ""}</span>'
                 f'<div style="flex:1"><div style="font:600 16px var(--font)">{a}</div><div style="font-size:13px;color:var(--mute)">{b}</div></div>{ic("chev", 18)}</div>' for a, b, s in reps)
    body = (sb() + '<div style="padding:4px 16px">' + title("Berichte", 32) +
            '<div style="font-size:14px;color:var(--mute);margin:2px 0 8px">Bis zu drei ankreuzen, dann vergleichen.</div>' + rl +
            f'<div style="margin-top:16px">{btn("2 Autos vergleichen", "docs")}</div></div>' + tab_p1("docs"))
    return frame(body)


def berichte_rang():
    mx = 1400
    rr = ""
    for i, c in enumerate(sorted(CARS3, key=lambda c: int(c[5].split("–")[1].replace(".", "")))):
        lo, hi = [int(x.replace(".", "")) for x in c[5].split("–")]
        rr += (f'<div style="padding:10px 0;border-bottom:1px solid var(--line)"><div style="{FLEX};justify-content:space-between">'
               f'<span><b style="{HEAD};font-size:24px;margin-right:8px">{i + 1}</b><b style="font-size:16px">{c[0]}</b></span><span style="{MONO};font-size:14px">{c[1]} €</span></div>'
               f'<div style="position:relative;height:14px;background:var(--soft);margin-top:6px"><div style="position:absolute;left:{lo / mx * 100:.0f}%;width:{(hi - lo) / mx * 100:.0f}%;top:0;bottom:0;background:var(--ac)"></div></div>'
               f'<div style="font-size:12px;color:var(--mute);margin-top:3px">{c[4]} Befunde · Spielraum {c[5]} € · {c[2]} km</div></div>')
    body = (sb() + '<div style="padding:4px 16px">' + title("Rangliste", 32) +
            '<div style="font-size:14px;color:var(--mute);margin:2px 0 6px">Geordnet nach Kosten, die auf dich zukommen.</div>' + rr +
            f'<div style="margin-top:16px">{lab("Weitere Berichte")}' + row("VW Golf VI 1.6 TDI", "verworfen", size=14) + row("BMW 118i F20", "5 Befunde", size=14) + '</div></div>' + tab_p1("docs"))
    return frame(body)


def berichte_kartei():
    tabs = "".join(f'<span style="padding:7px 10px;{BOX};border-bottom:none;{"background:var(--card);font-weight:700" if i == 0 else "background:var(--soft)"};font-size:13px">{c[0]}</span>' for i, c in enumerate(CARS3))
    c = CARS3[0]
    body = (sb() + '<div style="padding:4px 16px">' + title("Berichte", 30) +
            f'<div style="display:flex;gap:4px;margin-top:10px">{tabs}</div>'
            f'<div style="{BOX};background:var(--card);padding:12px;margin-top:-1px">'
            f'<div style="display:flex;gap:10px">{car(110)}<div style="flex:1">{row("Preis", c[1] + " €", size=14)}{row("Kilometer", c[2], size=14)}{row("Befunde", c[4], size=14)}'
            f'{row("Spielraum", c[5] + " €", size=14)}</div></div>'
            f'<div style="margin-top:8px;font-size:14px"><b>Gegen Astra K:</b> 1.100 € teurer, 22.400 km mehr, 2 Befunde mehr.</div></div>'
            f'<div style="margin-top:14px;display:flex;gap:10px">{btn("Öffnen", "doc", True, "flex:1")}{btn("PDF", "share", False, "flex:.6")}</div></div>' + tab_p1("docs"))
    return frame(body)


# ============================================================== 6 FAHRGESTELLNUMMER (Ergebnis)
def fin_mf():
    data = [("Kilometerstände", "6 Einträge"), ("Schadenseinträge", "1 Eintrag"), ("Historische Fotos", "4 Fotos"), ("Diebstahl", "geprüft"), ("Ausstattung", "38 Merkmale")]
    dl = "".join(f'<div style="{FLEX};justify-content:space-between;padding:12px 0;border-bottom:1px solid var(--soft)"><span>{a}</span>'
                 f'<span style="{FLEX};gap:6px;color:var(--mute)">{b}{ic("lock", 16)}</span></div>' for a, b in data)
    body = (sb() + '<div style="padding:6px 20px">'
            '<div style="height:50px;border:1px solid var(--soft);border-radius:calc(var(--radius) + 6px);display:flex;align-items:center;padding:0 14px;background:var(--card)">WVWZZZAUZGW123456</div>'
            '<div style="font:700 24px var(--font);margin:20px 0 4px">Wir haben Daten gefunden</div>'
            '<div style="background:var(--card);border-radius:calc(var(--radius) + 10px);padding:14px;margin:12px 0;box-shadow:0 1px 6px var(--soft)">'
            '<div style="font:700 18px var(--font)">Volkswagen Golf</div><div style="color:var(--mute);font-size:14px">2016 · Benzin · Schrägheck</div></div>'
            f'{dl}<div style="height:52px;margin-top:20px;border-radius:calc(var(--radius) + 6px);background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center;font-weight:700">Vollständigen Bericht holen</div>'
            '<div style="text-align:center;font-size:12px;color:var(--mute);margin-top:8px">Einmalkauf, Bericht im Konto gespeichert</div></div>' + tab_mf("home"))
    return frame(body)


def fin_p1():
    ab = [("Hersteller", "Volkswagen", "Inserat: VW", True), ("Modell", "Golf VII (AU)", "Inserat: Golf", True),
          ("Modelljahr", "2016", "Inserat: EZ 03/2016", True), ("Werk", "Wolfsburg", "steht nicht im Inserat", None)]
    al = "".join(f'<div style="display:flex;gap:8px;align-items:center;padding:8px 0;border-bottom:1px solid var(--line)">'
                 f'<span style="width:20px;color:{"var(--fg)" if ok else "var(--mute)"}">{ic("check", 18, 3) if ok else "–"}</span>'
                 f'<span style="width:92px;font-size:12px;color:var(--mute)">{a}</span><b style="flex:1;font-size:16px">{b}</b><span style="font-size:12px;color:var(--mute)">{c}</span></div>' for a, b, c, ok in ab)
    body = (sb() + '<div style="padding:2px 16px">'
            f'<div style="{FLEX};justify-content:space-between">{lab("Fahrgestellnummer · auf dem iPhone entschlüsselt")}<span style="color:var(--mute)">{ic("x", 20)}</span></div>'
            f'{title("Ein Golf VII aus Wolfsburg, Modelljahr 2016.", 30, "margin:8px 0 12px")}'
            f'{fin_strip(18, 16, True, 13)}'
            f'<div style="margin-top:12px;{FLEX};justify-content:space-between">{lab("Abgleich mit dem Inserat")}<b style="font-size:13px">3 von 3 passen</b></div>{al}'
            '<div style="font-size:13px;margin-top:10px;line-height:1.35"><b>Gegenprobe:</b> Nummer an Frontscheibe, B-Säule und Fahrzeugschein (Feld E) vergleichen – '
            'VW rechnet in Europa keine Prüfziffer („Z“). <span style="color:var(--mute)">Mehr ›</span></div>'
            f'<div style="margin-top:10px;{FLEX};gap:6px;font-size:14px;font-weight:600">{ic("link", 18)}Rückrufe für Golf VII beim KBA</div>'
            '<div style="font-size:12px;color:var(--mute);margin-top:3px">Unfall- und Kilometer-Historie kauft Autolupe nicht ein – der Rundgang prüft das Auto selbst.</div>'
            f'<div style="margin-top:14px">{btn("Rundgang starten · 12 Stationen", "walk")}</div>'
            '<div style="text-align:center;margin-top:10px;font:600 14px var(--font)">Nur in die Garage legen</div></div>'
            + tab_p1("garage"))
    return frame(body)


def fin_tabelle():
    rows_ = [("1–3", "WVW", "Hersteller", "Volkswagen Pkw"), ("4–6", "ZZZ", "Füllzeichen", "ohne Bedeutung"), ("7–8", "AU", "Typ", "Golf VII"),
             ("9", "Z", "Prüfzeichen", "in Europa immer Z"), ("10", "G", "Modelljahr", "2016"), ("11", "W", "Werk", "Wolfsburg"), ("12–17", "123456", "Seriennummer", "")]
    tb = "".join(f'<div style="display:flex;border-bottom:1px solid var(--line);font-size:14px"><span style="width:50px;padding:8px 4px;{MONO};color:var(--mute);font-size:12px">{a}</span>'
                 f'<b style="width:76px;padding:8px 4px;{MONO}">{b}</b><span style="width:98px;padding:8px 4px;color:var(--mute);font-size:13px">{c}</span><b style="flex:1;padding:8px 4px">{d}</b></div>' for a, b, c, d in rows_)
    body = (sb() + '<div style="padding:4px 16px">' + title("FIN entschlüsselt", 30) +
            f'<div style="font:600 19px var(--mono);letter-spacing:.06em;margin:8px 0;{BOX};background:var(--card);padding:10px;text-align:center">WVWZZZAUZGW123456</div>'
            f'<div style="{BOX};background:var(--card)">{tb}</div>'
            '<div style="margin-top:12px;font-size:14px"><b>Passt zum Inserat:</b> Marke, Modell und Jahr stimmen überein.</div>'
            f'<div style="margin-top:14px">{btn("Auto anlegen und Rundgang starten", "walk")}</div></div>' + tab_p1("garage"))
    return frame(body)


def fin_schild():
    body = (sb() + '<div style="padding:4px 16px">' + lab("Wie auf dem Typenschild") +
            f'<div style="margin-top:8px;{BOX};background:var(--card);padding:14px;position:relative">'
            '<div style="position:absolute;left:6px;top:6px;width:8px;height:8px;border-radius:50%;background:var(--mute)"></div>'
            '<div style="position:absolute;right:6px;top:6px;width:8px;height:8px;border-radius:50%;background:var(--mute)"></div>'
            f'{title("Volkswagen AG", 20, "text-align:center")}<div style="text-align:center;font:600 20px var(--mono);letter-spacing:.08em;margin:8px 0">WVWZZZAUZGW123456</div>'
            '<div style="display:flex;justify-content:space-around;font-size:13px;color:var(--mute)"><span>Typ AU</span><span>MJ 2016</span><span>Werk W</span></div></div>'
            f'<div style="margin-top:14px">{row("Modell", "<b>Golf VII</b>")}{row("Modelljahr", "<b>2016</b> – Inserat EZ 03/2016 ✓")}{row("Werk", "<b>Wolfsburg</b>")}{row("Prüfzeichen", "Z (in Europa üblich)")}</div>'
            '<div style="margin-top:12px;font-size:14px;line-height:1.4">Vergleiche diese Nummer mit dem Schild an der B-Säule rechts und mit Feld E im Fahrzeugschein.</div>'
            f'<div style="margin-top:14px">{btn("Weiter zum Rundgang", "walk")}</div></div>' + tab_p1("garage"))
    return frame(body)


def fin_satz():
    body = (sb() + '<div style="padding:20px 18px">' + lab("Ergebnis") +
            f'{title("Das ist ein Volkswagen Golf VII, gebaut für 2016 in Wolfsburg.", 34, "margin:10px 0 16px")}'
            '<div style="font-size:16px;line-height:1.45">Marke, Modell und Jahr passen zum Inserat. Eine Unfall- oder Kilometer-Historie '
            'kauft Autolupe nicht ein – der Rundgang prüft stattdessen das Auto vor dir.</div>'
            f'<div style="margin-top:18px;font:600 17px var(--mono);letter-spacing:.05em">WVW ZZZ AU Z G W 123456</div>'
            f'<div style="margin-top:20px">{btn("Rundgang starten", "walk")}</div>'
            f'<div style="margin-top:10px">{btn("Nur merken", None, False)}</div></div>' + tab_p1("garage"))
    return frame(body)


# ============================================================== 7 PROFIL
def profil_mf():
    rows_ = ["Transaktionen", "Einstellungen", "Sprache", "Hilfe-Center", "Datenschutz"]
    rl = "".join(f'<div style="{FLEX};justify-content:space-between;padding:14px 0;border-bottom:1px solid var(--soft)"><span>{r}</span>{ic("chev", 18)}</div>' for r in rows_)
    body = (sb() + '<div style="padding:8px 20px"><div style="font:700 28px var(--font);margin:8px 0 16px">Mein Konto</div>'
            '<div style="display:flex;gap:14px;align-items:center;background:var(--card);border-radius:calc(var(--radius) + 10px);padding:14px;box-shadow:0 1px 6px var(--soft)">'
            '<span style="width:52px;height:52px;border-radius:50%;background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center;font:700 20px var(--font)">MK</span>'
            '<div><div style="font-weight:700">m.kaufmann@beispiel.de</div><div style="font-size:13px;color:var(--mute)">Angemeldet mit Apple</div></div></div>'
            '<div style="background:var(--card);border-radius:calc(var(--radius) + 10px);padding:14px;margin:14px 0;box-shadow:0 1px 6px var(--soft)">'
            '<div style="font-size:13px;color:var(--mute)">Guthaben</div><div style="font:700 22px var(--font)">0 Berichte</div>'
            '<div style="color:var(--ac);font-weight:700;margin-top:6px">Berichte kaufen ›</div></div>'
            f'{rl}<div style="color:var(--ac);text-align:center;margin-top:18px">Abmelden</div></div>' + tab_mf("user"))
    return frame(body)


def seg(opts, on):
    return (f'<span style="display:inline-flex;{BOX};overflow:hidden">' +
            "".join(f'<span style="padding:5px 10px;font:600 13px var(--font);{"background:var(--fg);color:var(--bg)" if o == on else ""}">{o}</span>' for o in opts) + '</span>')


def profil_p1():
    body = (sb() + '<div style="padding:2px 16px">'
            f'{lab("Profil")}{title("Kein Konto. Alles bleibt auf diesem iPhone.", 30, "margin:6px 0 6px")}'
            '<div style="font-size:13px;color:var(--mute)">Zur Auswertung gehen nur die Fotos einer Station an die KI – dort wird nichts gespeichert.</div>'
            f'<div style="margin-top:12px;{BOX};background:var(--card);padding:10px 12px">'
            f'<div style="{FLEX};justify-content:space-between"><b style="font-size:16px">Gratis-Stand</b><span style="font:600 12px var(--font);background:var(--ac);color:var(--onac);padding:3px 6px;border-radius:var(--radius)">1 Besichtigung frei</span></div>'
            '<div style="font-size:13px;margin-top:4px">Immer gratis: FIN, Checklisten, gespeicherte Berichte.</div>'
            f'<div style="display:flex;gap:8px;margin-top:8px;font:600 14px var(--mono)"><span style="flex:1;{BOX};padding:8px;text-align:center">Monat 6,99 €</span>'
            f'<span style="flex:1;{BOX};padding:8px;text-align:center;border-color:var(--ac)">Jahr 24,99 €</span></div>'
            '<div style="font-size:12px;color:var(--mute);margin-top:4px">Jahr: 3 Tage gratis, danach 24,99 € pro Jahr. Kündbar in den Apple-Einstellungen.</div></div>'
            f'<div style="margin-top:10px">{row("Entfernung", seg(["km", "Meilen"], "km"))}{row("Land", "Deutschland ›")}{row("Sprache", "Deutsch ›")}'
            f'{row("Währung", "Euro (€) ›")}</div>'
            f'<div style="margin-top:12px">{lab("Deine Daten · 5 Berichte, 84 Fotos")}{row("Alle Berichte als PDF sichern", ic("share", 18))}</div>'
            f'<div style="margin-top:18px;display:flex;justify-content:space-between;align-items:center;font-size:14px">'
            f'<span style="color:var(--ac);font-weight:700;{BOX};border-color:var(--ac);padding:8px 10px">Alles löschen …</span>'
            '<span style="font-size:12px;color:var(--mute);text-align:right">mit Rückfrage,<br>nicht rückgängig</span></div></div>' + tab_p1("user"))
    return frame(body)


def profil_gruppen():
    def grp(t, rows_):
        return (f'<div style="margin-top:12px">{lab(t)}<div style="{BOX};background:var(--card);padding:0 12px;margin-top:4px">'
                + "".join(row(a, b, "", 15) for a, b in rows_).replace('border-bottom:1px solid var(--line)', 'border-bottom:1px solid var(--soft)') + '</div></div>')
    body = (sb() + '<div style="padding:4px 16px">' + title("Profil", 32) +
            grp("Abo", [("Autolupe Jahr", "24,99 €"), ("Nächste Zahlung", "14.12.2027")]) +
            grp("Einstellungen", [("Entfernung", "km"), ("Land", "Deutschland"), ("Sprache", "Deutsch")]) +
            grp("Datenschutz", [("Fotos zur Auswertung", "nicht gespeichert"), ("Konto", "keins nötig"), ("Daten löschen", "›")]) +
            '</div>' + tab_p1("user"))
    return frame(body)


def profil_ausweis():
    body = (sb() + '<div style="padding:4px 16px">' + lab("Profil") +
            f'<div style="margin-top:8px;{BOX};background:var(--fg);color:var(--bg);padding:14px">'
            f'<div style="font:600 12px var(--font);letter-spacing:.08em;opacity:.8">PRÜFHEFT · AUF DIESEM IPHONE</div>'
            f'<div style="display:flex;justify-content:space-between;margin-top:10px"><div><div style="{HEAD};font-size:40px;line-height:1">5</div><div style="font-size:12px">Berichte</div></div>'
            f'<div><div style="{HEAD};font-size:40px;line-height:1">84</div><div style="font-size:12px">Fotos</div></div><div><div style="{HEAD};font-size:40px;line-height:1;color:var(--ac)">0</div><div style="font-size:12px">auf Servern</div></div></div></div>'
            f'<div style="margin-top:12px">{row("Abo", "Gratis · 1 Besichtigung frei ›")}{row("Entfernung", seg(["km", "Meilen"], "km"))}{row("Land · Sprache", "DE · Deutsch ›")}'
            f'{row("Datenschutz-Datenblatt", "›")}{row("Alles löschen", "›")}</div></div>' + tab_p1("user"))
    return frame(body)


def profil_kompakt():
    items = [("Sprache", "Deutsch"), ("Land", "Deutschland"), ("Entfernung", "km"), ("Währung", "€"), ("Abo", "Gratis"), ("Datenschutz", "lokal"),
             ("Berichte sichern", "PDF"), ("Hilfe", "FAQ")]
    g = "".join(f'<div style="padding:10px 0;border-bottom:1px solid var(--line);display:flex;justify-content:space-between"><span style="color:var(--mute)">{a}</span><b>{b}</b></div>' for a, b in items)
    body = (sb() + '<div style="padding:4px 16px">' + title("Profil", 32) +
            f'<div style="margin-top:6px">{g}</div><div style="margin-top:16px">{btn("Auf Jahres-Abo wechseln (24,99 €)", None)}</div>'
            '<div style="font-size:12px;color:var(--mute);margin-top:6px;text-align:center">3 Tage gratis, dann jährlich. Jederzeit kündbar.</div></div>' + tab_p1("user"))
    return frame(body)


# ============================================================== Liste der Bildschirme
MF = "So macht es der Marktführer (carVertical)"
BILDSCHIRME = [
    ("1 Garage (Start)", "garage", [
        (MF, "marktfuehrer", garage_mf, "Nachzeichnung: großes FIN-Feld mit „Bericht holen“, darunter Liste, was ein gekaufter Bericht enthält; Leiste Start · Meine Berichte · Konto."),
        ("Prüfakte mit Draufsicht", "empfehlung", garage_p1, "Statt leerem Eingabefeld steht das aktuelle Auto im Mittelpunkt: FIN-Streifen mit entschlüsselten Feldern, Draufsicht-Schadenkarte, Befunde mit Sicherheit und Prüf-Zeitleiste."),
        ("Werkstattauftrag", "", garage_auftrag, "Das Auto als ausgefüllter Auftragszettel (Feldtabelle) mit FIN-Kasten oben, statt Werbe-Liste der Berichtsinhalte."),
        ("Prüf-Zeitleiste", "", garage_zeitleiste, "Eine senkrechte Zeitleiste der Besichtigung (FIN, Rundgang, Probefahrt, Papiere, Verhandeln) ist das Hauptelement."),
        ("Draufsicht groß", "", garage_karte, "Die Auto-Draufsicht füllt den halben Bildschirm; FIN-Streifen und zwei Kennzahlen darunter."),
    ]),
    ("2 Rundgang (Foto-Station)", "rundgang", [
        (MF, "marktfuehrer", rund_mf, "So sähe ein Assistent im Stil des Marktführers aus (dort gibt es keinen Foto-Rundgang): Fortschrittsbalken, runder Sucher, Tipp-Karte, großer Knopf."),
        ("Sucher mit Lagekarte", "empfehlung", rund_p1, "Großer Sucher mit Umriss-Schablone und Mini-Draufsicht, darunter 12-Felder-Streifen und Meister-Hinweise statt allgemeiner Foto-Tipps."),
        ("Prüfpunkte je Station", "", rund_liste, "Jede Station als Liste konkreter Prüfpunkte mit eigenem Foto statt eines einzigen Fotos."),
        ("Rundweg ums Auto", "", rund_weg, "Die Draufsicht mit Weg ist oben, der Sucher klein darunter."),
        ("Vollbild-Sucher", "", rund_voll, "Sucher über den ganzen Bildschirm, Hinweis als Satz im Bild, Bedienleiste unten."),
    ]),
    ("3 Prüfbericht", "bericht", [
        (MF, "marktfuehrer", bericht_mf, "Nachzeichnung: Auto-Kopf, Kilometer-Kurve, Abschnittskarten (Kilometer, Schäden, Diebstahl, Marktwert, Fotos) mit Symbol im Kreis, PDF-Knopf."),
        ("Urteil zuerst", "empfehlung", bericht_p1, "Beginnt mit einem Urteil in einem Satz und der Verhandlungsspanne; Befunde nach Gewicht mit Sicherheitsstufe, dazu Reifenprofil-Skala und Kilometer-Streifen statt Abschnittskarten."),
        ("Prüfprotokoll-Tabelle", "", bericht_tabelle, "Alle 12 Stationen in einer Protokolltabelle mit Sicherheitsspalte statt Karten."),
        ("Schadenkarte zuerst", "", bericht_karte, "Die Draufsicht mit nummerierten Befunden ist der Bericht; Liste verweist auf die Nummern."),
        ("Verhandlungszettel", "", bericht_zettel, "Der Bericht als Verhandlungszettel: realistischer Preis groß, drei Argumente mit Euro, fertiger Satz für den Verkäufer."),
    ]),
    ("4 Menüleiste (auf „Checklisten“)", "menue", [
        (MF, "marktfuehrer", menue_mf, "Nachzeichnung: drei Reiter Start · Meine Berichte · Konto mit Symbol über Wort, aktiver Reiter in Akzentfarbe, kein Knopf für eine Besichtigung (gezeigt auf der Hilfe-Seite; Checklisten gibt es dort nicht)."),
        ("Beschrifteter Knopf über der Leiste", "empfehlung", menue_p1, "Vier Ziele plus beschrifteter Knopf „Besichtigung starten“, der über die Leiste ragt und im Rundgang zu „fortsetzen 3/12“ wird; Strich über dem aktiven Reiter."),
        ("Startband", "", menue_band, "Breites Band „Besichtigung starten“ über vier gleichen Reitern statt drei Reitern."),
        ("Nur Wörter", "", menue_text, "Reiter nur als Wörter mit Unterstrich, Knopf als Etikett rechts."),
        ("Startblock mit Zahl", "", menue_block, "Quadratischer Block „12 Stationen starten“ in der Mitte statt Symbol-Reiter."),
    ]),
    ("5 Berichte / Vergleich", "berichte", [
        (MF, "marktfuehrer", berichte_mf, "Nachzeichnung: „Meine Berichte“ als Karten mit Name, FIN, Datum und „Bericht ansehen“; kein Vergleich."),
        ("Gegenüberstellung", "empfehlung", berichte_p1, "Drei Autos nebeneinander mit Mini-Schadenkarten und gleichen Zeilen bis zum realistischen Preis – der Marktführer kennt keinen Vergleich."),
        ("Ankreuzen und vergleichen", "", berichte_liste, "Liste mit Kästchen zum Auswählen, Vergleich erst nach Knopfdruck."),
        ("Rangliste nach Kosten", "", berichte_rang, "Autos nach erwarteten Kosten geordnet mit Spannen-Balken."),
        ("Karteireiter", "", berichte_kartei, "Ein Auto je Reiter mit Vergleichssatz zum nächstbesten."),
    ]),
    ("6 Fahrgestellnummer (Ergebnis)", "fin", [
        (MF, "marktfuehrer", fin_mf, "Nachzeichnung: FIN-Feld, „Wir haben Daten gefunden“, gesperrte Datenliste, Kauf-Knopf für den vollen Bericht."),
        ("Entschlüsselt mit Abgleich", "empfehlung", fin_p1, "Ergebnis als Satz, FIN-Streifen mit Feldern, ehrlicher Hinweis zum Prüfzeichen und Abgleich mit dem Inserat – gratis und offline statt Kaufaufforderung."),
        ("Stellen-Tabelle", "", fin_tabelle, "Jede Stelle der Nummer als Tabellenzeile."),
        ("Typenschild", "", fin_schild, "Ergebnis wie ein Typenschild mit Nieten, darunter Abgleich."),
        ("Ein Satz", "", fin_satz, "Nur ein großer Satz und zwei Knöpfe."),
    ]),
    ("7 Profil", "profil", [
        (MF, "marktfuehrer", profil_mf, "Nachzeichnung: „Mein Konto“ mit E-Mail, Anmeldung mit Apple, Guthaben, Transaktionen, Abmelden."),
        ("Kein Konto – alles auf dem iPhone", "empfehlung", profil_p1, "Beginnt mit dem Datenschutz-Versprechen statt einem Konto; Abo ehrlich mit Gratis-Umfang, Einheiten als Schalter, Daten sichern und löschen."),
        ("Gruppen", "", profil_gruppen, "Drei umrandete Gruppen Abo, Einstellungen, Datenschutz."),
        ("Prüfheft", "", profil_ausweis, "Dunkles Prüfheft-Feld mit Zahlen „0 auf Servern“ oben."),
        ("Kompakt", "", profil_kompakt, "Alle Einstellungen als eine dichte Liste mit Abo-Knopf."),
    ]),
]

# ============================================================== Bewertung (Bewerter 1: App-Chat)
W8 = dict(A=25, B=20, C=15, D=10, E=20, F=10)
CLAUDE = {  # A B C D E F je Variante in Reihenfolge
    "garage":   ["343514", "545454", "354443", "344433", "444344"],
    "rundgang": ["443514", "545454", "354443", "434443", "443433"],
    "bericht":  ["343414", "545454", "455443", "444444", "534343"],
    "menue":    ["344515", "545454", "445444", "333433", "434443"],
    "berichte": ["343514", "545454", "444443", "444444", "343343"],
    "fin":      ["342513", "545454", "354444", "344443", "434344"],
    "profil":   ["343513", "445454", "444433", "434444", "443333"],
}
ABSTAND = {
    "garage":   dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
    "rundgang": dict(a="anders", b="anders", c="anders", d="gleich", e="anders", f="gleich"),
    "bericht":  dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    "menue":    dict(a="anders", b="gleich", c="gleich", d="anders", e="anders", f="anders"),
    "berichte": dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
    "fin":      dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    "profil":   dict(a="anders", b="anders", c="gleich", d="anders", e="anders", f="gleich"),
}
SICHTBAR = {"Farbwelt": "anders (kühles Grau mit Zinnober nur für Befunde statt Weiß mit Blau)",
            "Schrift": "anders (Antonio/Bai Jamjuree/Fragment Mono statt Systemschrift)",
            "Formen": "anders (2-px-Ecken, Linien und Feldkästen statt runder Schattenkarten)",
            "Symbole": "anders (eigene Draufsicht, Stationsnummern, eckige Linien-Symbole statt Symbol im Kreis)",
            "Startanordnung": "anders (aktuelles Auto mit FIN-Streifen und Schadenkarte statt leerem FIN-Feld)",
            "Wortwahl": "anders (Garage, Besichtigung, Befund, Nachverhandeln statt Start, Bericht holen, Konto)"}
MARKENZEICHEN = [
    "Draufsicht-Schadenkarte: das Auto von oben mit 12 nummerierten Stationen; ausgefüllt = auffällig, gestrichelt = nachsehen, Linie = ohne Befund.",
    "Fahrgestellnummer-Streifen: die 17 Zeichen in Kästen, gruppiert, darunter die offline entschlüsselten Felder (Hersteller, Typ, Modelljahr, Werk); hervorgehoben, was zum Inserat passen muss.",
]
AUSSCHLUSS = {}
NACHTRAG = [
    "## Verlauf der Runden", "",
    "1. Runde 1 (Prüfer A, alle 35 Varianten): Platz 1 überall „Agentur“ und Gegenprobe „klar andere App“; aber bei Bildschirm 6 hatte „Ein Satz“ (Nr. 5) "
    "im Mittel mehr Punkte als Platz 1. Verbessert nach den Vorschlägen: FIN-Ergebnis Nr. 2 (Abgleich nach oben, Erklärung zum Prüfzeichen gekürzt, "
    "nur noch eine Hauptaktion „Rundgang starten“, „In die Garage“ als Textzeile; Claude-Punkte A 4 → 5), Profil Nr. 2 (Preis nach der Probezeit "
    "ausgeschrieben, „Alles löschen“ abgesetzt mit Rückfrage), dazu kleine Änderungen auf Platz 1 von Garage/Bericht/Berichte („geschätzt“ an allen "
    "Euro-Spannen) und Rundgang (Hinweise 16 px, „1 von 4 Fotos“, letzte Auswertung als Zeile).",
    "2. Runde 2 (Prüfer B, frisch, Bildschirme 4, 6, 7 neu gemischt): Platz 1 bleibt bei allen dreien vorn (Mittel), Prüfer B nennt jeweils dieselbe "
    "Variante als beste. Gegenprobe dreimal „klar andere App“, Gesamturteil „Agentur“.",
    "3. Stile: R1/R2 nannten zu jedem Stil den nächsten Farbton der Registerliste; R2 hielt „Technikzeichnung“ für generisch, R3 (Bildvergleich) "
    "„Kennzeichen“ für verwechselbar mit „Wegweiser“ (Wegbuch). Beide überarbeitet; R4 (frischer Prüfer, Endstand): alle fünf ohne Verwechslungsgefahr, "
    "„Nachtgarage“ einmal als generischer Dunkelmodus eingestuft (3 von 4 Prüfungen eigenständig – Mehrheit bestanden; nicht die Empfehlung).",
    "4. Offen gelegt: Die Claude-Punkte wurden vor Runde 1 vergeben; nur FIN Nr. 2 (A) wurde nach der Verbesserung angepasst. Die Graustufen-Bilder der "
    "Bildschirme 1, 2, 3, 5 zeigen den Stand von Runde 1 (danach nur Wortänderungen).",
    "5. Umsetzungshinweise der Prüfer für den Bau (ohne Einfluss auf die Wahl): Knopf „Besichtigung starten“ darf bei langen Sprachen/großer Schrift "
    "schrumpfen bzw. die Kurzform „Besichtigen“ zeigen; Vergleich auf kleinen iPhones mit großer Schrift als 2 Spalten + Wischen; Reifen-/Kilometer-"
    "Streifen im Bericht einklappbar; Nebentexte ≥ 13 pt.", ""]


def score(s6):
    d = dict(zip("ABCDEF", (int(c) for c in s6)))
    d["summe"] = round(sum(d[k] * W8[k] for k in W8) / 5, 1)
    return d


def build():
    out = []
    for titel, key, vs in BILDSCHIRME:
        vv = []
        for i, (name, marke, fn, text) in enumerate(vs, 1):
            vv.append({"name": name, "text": text, "html": strip(fn(), {"garage": "ga", "rundgang": "ru", "bericht": "br", "menue": "me", "berichte": "bl", "fin": "fi", "profil": "pr"}[key] + str(i)), "marke": marke})
        out.append({"titel": titel, "key": key, "varianten": vv})
    return out


def main():
    data = {"app": "Autolupe", "stand": "14.12.2026",
            "regel": "SOLL.md §8/§9; Nachträge 15:40–18:35; Gewichte A25 B20 C15 D10 E20 F10; Summe 100 = alles 5",
            "stile": STILE, "bildschirme": build()}
    for b in data["bildschirme"]:
        for i, v in enumerate(b["varianten"], 1):
            n = len(v["html"].encode())
            print(f'{b["key"]:9s} {i} {n:6d}{"  ZU GROSS" if n > 8400 else ""}')
    pf, zf = os.path.join(HERE, "pruefer.json"), os.path.join(HERE, "pruefer_zuordnung.json")
    pr = json.load(open(pf)) if os.path.exists(pf) else None
    mp = json.load(open(zf)) if os.path.exists(zf) else None
    md = []
    abstand = {}
    for b in data["bildschirme"]:
        k = b["key"]
        best = None
        rows_md = []
        for i, v in enumerate(b["varianten"], 1):
            c = score(CLAUDE[k][i - 1])
            bw = {"A": c["A"], "B": c["B"], "C": c["C"], "D": c["D"], "E": c["E"], "F": c["F"], "summe": c["summe"], "claude": c}
            p6 = None
            if pr and mp:
                code = mp["varianten"][f"{k}-{i}"]
                p6 = "".join(str(pr["bewertung"][code][x]) for x in "ABCDEF")
                p = score(p6)
                mit = {x: (c[x] + p[x]) / 2 for x in "ABCDEF"}
                bw.update(mit)
                bw["summe"] = round((c["summe"] + p["summe"]) / 2, 1)
                bw["pruefer"] = p
                bw["ki_look"] = pr["bewertung"][code].get("ki_look", "")
            v["bewertung"] = bw
            amit = bw["A"]
            sperre = ("Nachzeichnung, wird nie gebaut" if v["marke"] == "marktfuehrer" else
                      AUSSCHLUSS.get((k, i), "" if amit >= 4 else f"gesperrt: A im Mittel {amit} (< 4)"))
            if bw.get("ki_look") == "KI-Standard" and v["marke"] != "marktfuehrer" and not sperre:
                sperre = "gesperrt: KI-Look laut Prüfer"
            bw["sperre"] = sperre
            if v["marke"] != "marktfuehrer" and not sperre and (best is None or bw["summe"] > best[1]):
                best = (i, bw["summe"])
            rows_md.append(f"| {i} | {v['name']} | {v['marke'] or '–'} | {' '.join(CLAUDE[k][i - 1])} = {c['summe']} | "
                           f"{(' '.join(p6) + ' = ' + str(bw['pruefer']['summe'])) if p6 else 'ausstehend'} | **{bw['summe']}**"
                           f"{' (' + sperre + ')' if sperre else ''} | {bw.get('ki_look', '')} |")
        ab = ABSTAND[k]
        n_auf = sum(1 for x in ab.values() if x == "anders")
        n_sicht = sum(1 for x in SICHTBAR.values() if x.startswith("anders"))
        emp = next(i for i, v in enumerate(b["varianten"], 1) if v["marke"] == "empfehlung")
        a = {"sichtbar": SICHTBAR, "sichtbar_anders": f"{n_sicht}/6", "aufbau": ab, "aufbau_anders": f"{n_auf}/6",
             "markenzeichen": MARKENZEICHEN, "platz1": emp, "hoechstes_mittel": best[0] if best else None}
        if pr:
            g = pr["gegenprobe"][k]
            a["gegenprobe"] = {"urteil": g["urteil"], "begruendung": g["begruendung"],
                               "bild": f"Apps/Autolupe/entwuerfe/bilder/{k}-grau-platz1-vs-marktfuehrer.jpg"}
        b["abstand"] = a
        abstand[k] = a
        md += [f"## {b['titel']}", "",
               "| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel | KI-Look (Prüfer) |",
               "|---|---|---|---|---|---|---|"] + rows_md + [""]
        md.append(f"**Platz 1: Nr. {emp} „{b['varianten'][emp - 1]['name']}“.** Höchstes Mittel ohne Marktführer/gesperrte: Nr. {best[0]} ({best[1]})"
                  f"{' – stimmt überein' if best[0] == emp else ' – WEICHT AB'}.")
        md.append(f"Abstand zum Marktführer: sichtbar {n_sicht}/6 anders, Aufbau {n_auf}/6 anders (" + ", ".join(f"{x} {y}" for x, y in ab.items()) + ").")
        if pr:
            g = pr["gegenprobe"][k]
            md.append(f"Gegenprobe (Graustufen, ohne Namen, Runde {g['runde']}): **{g['urteil']}** – {g['begruendung']}")
            bb = pr["beste"][k]
            md.append(f"Beste laut Prüfer: Nr. {bb['nr']}{' (= Platz 1)' if bb['nr'] == emp else ''}. Vorschlag des Prüfers: {bb['vorschlag']}")
            if k in RUNDE2:
                md.append("Runde 1 (Prüfer A; bei FIN und Profil vor der Verbesserung) zum Vergleich: " + ", ".join(
                    f"Nr. {i} = {score(''.join(str(pr['runde1'][f'{k}-{i}'][x]) for x in 'ABCDEF'))['summe']}" for i in range(1, 6)) + ".")
        md.append("")
        b.pop("key")
    data["abstand"] = {**abstand, "markenzeichen": MARKENZEICHEN}
    if pr:
        data["pruefer"] = {"art": pr.get("art", ""), "ki_look_gesamt": pr.get("ki_look_gesamt", {}), "stile": pr.get("stile", {})}
        for i, st in enumerate(STILE, 1):
            L = pr.get("stile", {}).get(str(i), [])
            st["gegenprobe"] = L
            ok = sum(1 for r in L if not r.get("generisch"))
            last = L[-1] if L else {}
            st["text"] += (f" Gegenprobe (Unter-Agent ohne Vorwissen): {ok} von {len(L)} Prüfungen eigenständig; Endstand (R4): "
                           f"{'generisch' if last.get('generisch') else 'eigenständig'}, {'nah an ' + last['aehnelt'] if last.get('aehnelt') else 'keiner anderen App verwechselbar ähnlich'}"
                           f"{' – bestanden (Mehrheit).' if ok * 2 > len(L) else ' – nicht bestanden.'}")
    json.dump(data, open(os.path.join(HERE, "entwuerfe.json"), "w"), ensure_ascii=False, indent=1)
    kopf = ["# Autolupe – Bewertung der Entwürfe (14.12.2026)", "",
            "Regeln: SOLL.md §8/§9, Koordination Nachträge 15:40–18:35. Gewichte A25 B20 C15 D10 E20 F10; Summe auf 100 (alle Kriterien 5 = 100).",
            "Bewerter 1: App-Chat (Claude, kennt die Entwürfe). Bewerter 2: blinder Prüfer ohne Vorwissen – eigener `claude -p`-Lauf (frischer Kontext,",
            "nur Lese-Werkzeug), sah nur die 35 Bilder mit gemischten Buchstaben je Bildschirm (ohne Namen, ohne Marke „Marktführer“/„Empfehlung“),",
            "die 7 Graustufen-Gegenüberstellungen (A = Platz 1, B = Marktführer, ohne Namen) und die Stil-Übersicht ohne Stern.",
            "Zuordnung Buchstabe → Nr.: pruefer_zuordnung.json; Rohantwort: pruefer_runde*_roh.txt; Werte: pruefer.json. Gezählt wird der Mittelwert.",
            "Sperren vor der Punktwertung: Marktführer-Nachzeichnung nie Platz 1; A im Mittel < 4; KI-Look laut Prüfer; Gegenprobe ≠ „klar andere App“.", ""]
    if pr:
        kopf += [f"Prüfer-Art: {pr.get('art', '')}", ""]
    if pr:
        ub = ["## Übersicht Platz 1", "", "| Bildschirm | Platz 1 | Claude | Prüfer | Mittel | Abstand sichtbar / Aufbau | Gegenprobe (Graustufen) | KI-Look (Prüfer) |",
              "|---|---|---|---|---|---|---|---|"]
        for b in data["bildschirme"]:
            a = b["abstand"]; v = b["varianten"][a["platz1"] - 1]; bw = v["bewertung"]
            ub.append(f"| {b['titel']} | Nr. {a['platz1']} {v['name']} | {bw['claude']['summe']} | {bw['pruefer']['summe']} | **{bw['summe']}** | "
                      f"{a['sichtbar_anders']} / {a['aufbau_anders']} | {a['gegenprobe']['urteil']} | {bw.get('ki_look', '')} |")
        kopf += ub + [""]
    rest = []
    if pr:
        kg = pr.get("ki_look_gesamt", {})
        rest += ["## Kein KI-Look (Gesamturteil des Prüfers)", "", f"**{kg.get('urteil', '')}** – gesehene Muster: " + "; ".join(kg.get("muster", [])) + ".",
                 kg.get("begruendung", ""), "", "## Grundstile (Prüfer: generisch/KI-typisch? ähnelt einer anderen App?)", ""]
        rest.append("R1/R2: Frage „ähnelt er einem dieser Stile?“ mit Textliste (gab fast immer den nächsten Farbton an). R3/R4: frische Prüfer mit "
                    "Bild der Wegbuch-Stile und der Regel „verwechselbar = gleiche Farbfamilie UND ähnliche Schrift UND ähnliche Form“. "
                    "Nach R1–R3 geändert: Prüfbericht (fast weiß statt Hellgrau, roteres Zinnober), Technikzeichnung (Jost auf Raster statt Syncopate, R2: generisch), "
                    "Kennzeichen (Weiß, breite Tektur statt schmaler Pathway Gothic, R3: wie Wegweiser). R4 prüfte den Endstand.")
        for i, st in enumerate(STILE, 1):
            L = pr.get("stile", {}).get(str(i), [])
            rest.append(f"- **{st['name']}**{' (Empfehlung)' if st['marke'] else ''}: " +
                        " ".join(f"{r['runde']}: {'generisch' if r.get('generisch') else 'eigenständig'}"
                                 f"{' / nah an ' + r['aehnelt'] if r.get('aehnelt') else ''} – {r.get('satz', '')}" for r in L))
        rest.append("")
    rest += ["## Markenzeichen auf dem Start", ""] + [f"{i}. {m}" for i, m in enumerate(MARKENZEICHEN, 1)] + [""]
    open(os.path.join(HERE, "bewertung.md"), "w").write("\n".join(kopf + md + rest + NACHTRAG) + "\n")


# ============================================================== Prüfer-Rohdaten zusammenführen
KEYS = ["garage", "rundgang", "bericht", "menue", "berichte", "fin", "profil"]
RUNDE2 = ("menue", "fin", "profil")  # nach Verbesserung von einem frischen Prüfer neu bewertet


def _json(path):
    t = open(os.path.join(HERE, path)).read()
    return json.loads(t[t.index("{"):t.rindex("}") + 1])


def merge_pruefer():
    need = ["pruefer_runde1_roh.txt", "pruefer_runde2_roh.txt", "pruefer_zuordnung_runde1.json", "pruefer_zuordnung_runde2.json"]
    if not all(os.path.exists(os.path.join(HERE, f)) for f in need):
        return
    r1, r2 = _json(need[0]), _json(need[1])
    z1 = json.load(open(os.path.join(HERE, need[2])))["varianten"]
    z2 = json.load(open(os.path.join(HERE, need[3])))
    out = {"art": "blinder Unter-Agent ohne Vorwissen (eigener `claude -p`-Lauf, nur Lese-Werkzeug); Runde 1: alle 35 Varianten + 7 Graustufen + Stile; "
                  "Runde 2 (frischer Prüfer): Bildschirme 4, 6, 7 nach Verbesserung; Runde 3/4 (frische Prüfer): nur Grundstile mit Bildvergleich zu Wegbuch",
           "bewertung": {}, "gegenprobe": {}, "beste": {}, "runde1": {}}
    zu = {}
    for n, k in enumerate(KEYS, 1):
        rr, zz = (r2, z2) if k in RUNDE2 else (r1, z1)
        inv = {}
        for i in range(1, 6):
            code = zz[f"{k}-{i}"]
            zu[f"{k}-{i}"] = code
            inv[code[1:]] = i
            out["bewertung"][code] = rr["bewertung"][code]
            if k in RUNDE2:
                out["runde1"][f"{k}-{i}"] = r1["bewertung"][z1[f"{k}-{i}"]]
        g = rr["gegenprobe"][str(n)]
        out["gegenprobe"][k] = {**g, "runde": 2 if k in RUNDE2 else 1}
        b = rr["beste"][str(n)]
        out["beste"][k] = {"nr": inv[b["variante"]], "vorschlag": b["vorschlag"]}
    out["ki_look_gesamt"] = {"runde1": r1["ki_look_gesamt"], "runde2": r2["ki_look_gesamt"],
                             "urteil": "Agentur" if r1["ki_look_gesamt"]["urteil"] == r2["ki_look_gesamt"]["urteil"] == "Agentur" else "uneinig",
                             "muster": r1["ki_look_gesamt"]["muster"] + r2["ki_look_gesamt"]["muster"],
                             "begruendung": r1["ki_look_gesamt"]["begruendung"] + " / Runde 2: " + r2["ki_look_gesamt"]["begruendung"]}
    st = {}
    runs = [("R1", r1["stile"]), ("R2", r2["stile"]), ("R3", _json("pruefer_stile_runde3_roh.txt")), ("R4", _json("pruefer_stile_runde4_roh.txt"))]
    for i in range(1, 6):
        st[str(i)] = [{"runde": r, **v[str(i)]} for r, v in runs]
    out["stile"] = st
    json.dump(out, open(os.path.join(HERE, "pruefer.json"), "w"), ensure_ascii=False, indent=1)
    json.dump({"varianten": zu}, open(os.path.join(HERE, "pruefer_zuordnung.json"), "w"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    merge_pruefer()
    main()
