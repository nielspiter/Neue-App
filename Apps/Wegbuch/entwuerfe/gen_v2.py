# -*- coding: utf-8 -*-
"""Wegbuch – Entwürfe Fassung 2 (Regeln SOLL.md Nachträge 14.12.2026 15:40–18:15).

Erzeugt entwuerfe.json-Rohteile: 5 Grundstile und 7 Bildschirme × 5 Varianten.
Alle Farben, Schriften, Radien nur über CSS-Variablen. Kein Script im Bildschirm-HTML.
Aufruf: python3 gen_v2.py  → schreibt entwuerfe_roh.json (wird von bauen_v2 weiterverarbeitet).
"""
import json, os, re

HERE = os.path.dirname(os.path.abspath(__file__))

# ---------------------------------------------------------------- Grundstile
def fonts(q):
    return f'<link href="https://fonts.googleapis.com/css2?{q}&display=swap" rel="stylesheet">'

STILE = [
    {
        "name": "Wegweiser",
        "inspiration": "Blaue Autobahn-Wegweiser und gelbe Umleitungstafeln (Beschilderung nach StVO/RWBA)",
        "text": "Übernommen von der Autobahn: tiefes Schilderblau mit weißer Innenkante, Gelb nur für Fristen wie bei Umleitungen, "
                "Pfeile und Entfernungs-Spalten rechtsbündig wie auf Ausfahrt-Tafeln. Bewusst eigen: keine echte Schilderschrift "
                "(Sofia Sans statt DIN 1451), helle graublaue Grundfläche statt Weiß, Fristen-Tafel und Leitpfosten-Streifen als eigene Zeichen. "
                "Warum passend: Wer viel fährt, liest diese Tafeln jeden Tag in einer Sekunde; hoher Kontrast (Weiß auf Blau 8,6:1) "
                "hilft im Auto und bei Sonne. Anders als das helle Türkis-Blau des Marktführers (dunkler, eckiger, Schildrahmen statt Karten).",
        "vars": {"--bg": "#EEF1F4", "--fg": "#0D1B2A", "--mute": "#4C5B6B", "--ac": "#1450A0", "--ac2": "#F6C200",
                 "--card": "#FFFFFF", "--line": "#0D1B2A", "--radius": "5px", "--font": "'Sofia Sans', 'Arial Narrow', sans-serif",
                 "--font-head": "'Sofia Sans Extra Condensed', 'Arial Narrow', sans-serif", "--onac": "#FFFFFF", "--onac2": "#0D1B2A",
                 "--bw": "2px", "--hw": "800", "--tt": "uppercase", "--pv": "#8A97A6", "--aw": "#0D1B2A", "--ls": ".02em",
                 "--frame": "#FFFFFF"},
        "fonts": fonts("family=Sofia+Sans:wght@400;600;700;800&family=Sofia+Sans+Extra+Condensed:wght@700;800"),
        "marke": "empfehlung",
    },
    {
        "name": "Kassenbuch",
        "inspiration": "Gebundenes Kassen- und Fahrtenbuch aus dem Bürobedarf (rote Doppellinien, Spaltenköpfe, Tinte)",
        "text": "Übernommen vom Kassenbuch: rote doppelte Summenlinie, enge Spaltenköpfe, Tintenblau-Schwarz für Einträge, keine Rundungen. "
                "Bewusst eigen: kühles Weiß statt vergilbtem Papier, Titel in Zilla Slab (Serifen-Block wie Formulardruck), Grundschrift "
                "Libre Franklin; keine Karo-Linien, kein Schreibschrift-Kitsch. Warum passend: Das Fahrtenbuch ist für das Finanzamt ein Buch "
                "mit Spalten und Summen – genau dieses Gefühl von Ordnung soll die App geben. Rot nur als Linie und Warnung.",
        "vars": {"--bg": "#F5F7F8", "--fg": "#141B2D", "--mute": "#596173", "--ac": "#B5121B", "--ac2": "#141B2D",
                 "--card": "#FFFFFF", "--line": "#141B2D", "--radius": "0px", "--font": "'Libre Franklin', sans-serif",
                 "--font-head": "'Zilla Slab', serif", "--onac": "#FFFFFF", "--onac2": "#FFFFFF", "--bw": "1px", "--hw": "700",
                 "--tt": "none", "--pv": "#9AA0AB", "--aw": "#141B2D", "--ls": "0", "--frame": "#FFFFFF"},
        "fonts": fonts("family=Libre+Franklin:wght@400;600;700&family=Zilla+Slab:wght@600;700"),
        "marke": "",
    },
    {
        "name": "Fahrzeugschein",
        "inspiration": "Zulassungsbescheinigung Teil I (blassgrünes Sicherheitspapier, Feldnummern, rotbrauner Dienststempel)",
        "text": "Übernommen vom Fahrzeugschein: blassgrünes Sicherheitspapier als Grundfläche, dünne Feldrahmen, Tintenschwarz für Flächen und Werte, "
                "rotbrauner Stempel nur für Fristen und Lücken. Bewusst eigen: keine Guilloche-Muster, keine Wappen, Titel in Red Hat Display (fett, breit wie "
                "Amtsdruck), Grundschrift Red Hat Text; Grün nur als heller Papiergrund, nie als Akzent. Warum passend: Jeder Dienstwagen-Fahrer hat "
                "dieses Papier im Handschuhfach; es steht für „amtlich und vollständig“. (Ersetzt „Diagrammscheibe“, die in der Gegenprobe als generisch galt.)",
        "vars": {"--bg": "#E5EEE8", "--fg": "#1E2622", "--mute": "#4F5B55", "--ac": "#1E2622", "--ac2": "#B4432F",
                 "--card": "#F4F8F5", "--line": "#1E2622", "--radius": "1px", "--font": "'Red Hat Text', sans-serif",
                 "--font-head": "'Red Hat Display', sans-serif", "--onac": "#FFFFFF", "--onac2": "#FFFFFF", "--bw": "1px", "--hw": "800",
                 "--tt": "none", "--pv": "#A3B0A9", "--aw": "#1E2622", "--ls": "-.01em", "--frame": "#E5EEE8"},
        "fonts": fonts("family=Red+Hat+Text:wght@400;500;700&family=Red+Hat+Display:wght@700;800"),
        "marke": "",
    },
    {
        "name": "Leitplanke",
        "inspiration": "Verzinkte Leitplanke mit orangen Rückstrahlern und Baken an der Landstraße",
        "text": "Übernommen von der Leitplanke: Stahlgrau als Grundfläche, Rückstrahler-Orange als einzige Signalfarbe, lange waagerechte "
                "Bänder mit harten Kanten. Bewusst eigen: Titel in League Gothic (hoch und schmal wie Bakenbeschriftung), Grundschrift Mulish, "
                "keine Warnschraffur, Orange nur als kleine Rückstrahler-Marken und Knöpfe. Warum passend: Landstraße ist der Alltag der "
                "Zielgruppe; Grau-Orange bleibt bei Sonne lesbar und wirkt robust statt verspielt.",
        "vars": {"--bg": "#D9DEE2", "--fg": "#1C2126", "--mute": "#4B535B", "--ac": "#F28C00", "--ac2": "#1C2126",
                 "--card": "#EEF1F3", "--line": "#1C2126", "--radius": "0px", "--font": "'Mulish', sans-serif",
                 "--font-head": "'League Gothic', sans-serif", "--onac": "#1C2126", "--onac2": "#FFFFFF", "--bw": "2px", "--hw": "400",
                 "--tt": "uppercase", "--pv": "#9AA3AB", "--aw": "#1C2126", "--ls": ".03em", "--frame": "#1C2126"},
        "fonts": fonts("family=Mulish:wght@400;600;700;800&family=League+Gothic"),
        "marke": "",
    },
    {
        "name": "Straßenatlas",
        "inspiration": "Klappbarer Straßenatlas aus dem Handschuhfach (gelbe Bundesstraßen, rote Autobahnen, Planquadrate)",
        "text": "Übernommen vom Atlas: Bundesstraßen-Gelb mit schwarzer Randlinie, Autobahn-Rot für Warnungen, Planquadrat-Kennungen "
                "(A3, B4) als Sprungmarken, schmale Kartentitel in Großbuchstaben (Fjalla One). Bewusst eigen: reines Weiß statt "
                "Papier-Creme, Grundschrift Commissioner, keine Landschaftsfarben. Warum passend: Jede Fahrt ist eine Strecke von A nach B; "
                "der Atlas ist vertraut für alle, die länger fahren. Gelb nur als Straße/Fläche, nicht wie ein Zollstock mit Teilstrichen.",
        "vars": {"--bg": "#FFFFFF", "--fg": "#1B1B1B", "--mute": "#5C5C5C", "--ac": "#FFC72C", "--ac2": "#C8102E",
                 "--card": "#F3F4F5", "--line": "#2B2B2B", "--radius": "3px", "--font": "'Commissioner', sans-serif",
                 "--font-head": "'Fjalla One', sans-serif", "--onac": "#1B1B1B", "--onac2": "#FFFFFF", "--bw": "1.5px",
                 "--hw": "400", "--tt": "uppercase", "--pv": "#9B9B9B", "--aw": "#2B2B2B", "--ls": ".03em", "--frame": "#2B2B2B"},
        "fonts": fonts("family=Commissioner:wght@400;600;700&family=Fjalla+One"),
        "marke": "",
    },
]

# ---------------------------------------------------------------- Bausteine
P = {
    "in": "M3 13h5l1.5 3h5l1.5-3h5M5 5h14l2 8v6H3v-6z",
    "road": "M8 3 4 21M16 3l4 18M12 5v3M12 11v3M12 17v3",
    "doc": "M6 3h9l4 4v14H6zM14 3v5h5M9 13h6M9 17h6",
    "more": "M4 7h16M4 12h16M4 17h9",
    "plus": "M12 5v14M5 12h14",
    "odo": "M4 18a8 8 0 1 1 16 0M12 18l4-5",
    "pen": "M4 20h4L19 9l-4-4L4 16z",
    "play": "M8 5v14l11-7z",
    "arrow": "M5 12h13M13 6l6 6-6 6",
    "left": "M19 12H6M11 6l-6 6 6 6",
    "up": "M12 19V5M6 11l6-6 6 6",
    "check": "M5 12l5 5 9-10",
    "lock": "M6 11h12v9H6zM9 11V8a3 3 0 0 1 6 0v3",
    "pin": "M12 21s-6-6-6-11a6 6 0 0 1 12 0c0 5-6 11-6 11zM12 8v4",
    "share": "M12 3v12M7 8l5-5 5 5M5 13v7h14v-7",
    "chev": "M9 6l6 6-6 6",
    "x": "M6 6l12 12M18 6 6 18",
    "gear": "M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2",
    "cal": "M4 6h16v14H4zM4 10h16M8 3v5M16 3v5",
    "search": "M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM20 20l-4-4",
    "home": "M4 11l8-7 8 7v9H4z",
    "case": "M3 8h18v12H3zM9 8V5h6v3M3 13h18",
    "stop": "M7 7h10v10H7z",
}

def ic(n, s=20, w=2, extra=""):
    return (f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" stroke-width="{w}"'
            f'{(" style=" + chr(34) + extra + chr(34)) if extra else ""}><path d="{P[n]}"/></svg>')

HEAD = "font-family:var(--font-head);font-weight:var(--hw);text-transform:var(--tt);letter-spacing:var(--ls)"
BOX = "border:var(--bw) solid var(--line);border-radius:var(--radius)"
ROW = "display:flex;align-items:center"

def frame(inner):
    return ('<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);'
            f'font:15px/1.35 var(--font);box-sizing:border-box">{inner}</div>')

def sb():
    return ('<div style="display:flex;justify-content:space-between;padding:13px 28px 6px;font:600 14px var(--font)">'
            '<span>9:41</span><span style="letter-spacing:2px">▮▮▮ 86%</span></div>')

def tab_mf(act):
    names = [("in", "Posteingang"), ("road", "Fahrten"), None, ("doc", "Berichte"), ("gear", "Einstellungen")]
    out = ""
    for i, n in enumerate(names):
        if n is None:
            out += ('<div style="width:52px;height:52px;border-radius:50%;background:var(--ac);color:var(--onac);display:flex;'
                    f'align-items:center;justify-content:center;margin-top:-18px">{ic("plus", 28, 2.6)}</div>')
            continue
        c = "var(--ac)" if n[0] == act else "var(--mute)"
        out += (f'<div style="flex:1;text-align:center;color:{c};font-size:10px">{ic(n[0], 22, 1.8)}<br>{n[1]}</div>')
    return ('<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);border-top:1px solid var(--line);'
            f'display:flex;align-items:flex-start;padding:8px 6px 0">{out}</div>')

def tab_own(act, count=4):
    names = [("in", "Eingang"), ("road", "Fahrten"), None, ("doc", "Bericht"), ("more", "Mehr")]
    out = ""
    for n in names:
        if n is None:
            out += (f'<div style="flex:1.25;margin:6px 4px 0;height:40px;{BOX};background:var(--fg);color:var(--bg);display:flex;'
                    f'align-items:center;justify-content:center;gap:4px;{HEAD};font-size:15px">{ic("plus", 18, 3)}Neu</div>')
            continue
        on = n[0] == act
        bar = "border-top:4px solid var(--ac)" if on else "border-top:4px solid transparent"
        badge = (f'<span style="position:absolute;top:6px;left:50%;margin-left:6px;background:var(--ac2);color:var(--onac2);'
                 f'font:700 11px/16px var(--font);padding:0 5px;border-radius:3px">{count}</span>') if n[0] == "in" and count else ""
        out += (f'<div style="flex:1;position:relative;text-align:center;{bar};padding-top:8px;color:{"var(--fg)" if on else "var(--mute)"};'
                f'{HEAD};font-size:12px">{ic(n[0], 21, 2.2)}<br>{n[1]}{badge}</div>')
    return ('<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:var(--bw) solid var(--line);'
            f'display:flex;padding:0 6px">{out}</div>')

def sign(inner, pad="12px 14px", extra=""):
    """Schild: Fläche in Akzentfarbe mit Innenkante."""
    return (f'<div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:3px;{extra}">'
            f'<div style="border:2px solid var(--frame);border-radius:var(--radius);padding:{pad}">{inner}</div></div>')

def roll(num, size=18):
    """Kilometer-Rolle: jede Ziffer in eigenem Kästchen, letzte Stelle in Akzentfarbe."""
    out = ""
    for j, ch in enumerate(num):
        if ch == ".":
            continue
        last = j == len(num) - 1
        out += (f'<span style="display:inline-block;width:{int(size*.72)}px;text-align:center;background:{"var(--ac2)" if last else "var(--fg)"};'
                f'color:{"var(--onac2)" if last else "var(--bg)"};font:700 {size}px/{int(size*1.45)}px var(--font-head);margin-left:1px">{ch}</span>')
    return f'<span style="display:inline-flex;border:var(--bw) solid var(--line);padding:1px">{out}</span>'

def posts(data, h=46, w=9, gap=3, label=True):
    """Leitpfosten-Streifen: jede Fahrt ein Pfosten, Höhe = km, Kopf = Zweck (D voll, P hell, A schraffiert)."""
    m = max(k for k, _ in data)
    out = ""
    for k, z in data:
        hh = max(8, int(h * k / m))
        col = {"D": "var(--ac)", "P": "var(--pv)", "A": "repeating-linear-gradient(135deg,var(--aw) 0 2px,transparent 2px 5px)", "O": "var(--ac2)"}[z]
        top = "var(--ac2)" if z == "O" else "var(--fg)"
        out += (f'<div style="height:{hh}px;display:flex"><div style="width:{w}px;background:{col};border-top:5px solid {top};'
                f'{"outline:1px solid var(--line);" if z=="P" else ""}"></div></div>')
    lab = ('<div style="display:flex;gap:12px;font-size:11px;color:var(--mute);margin-top:5px">'
           '<span>■ dienstlich</span><span>□ privat</span><span>▨ Arbeitsweg</span><span>▮ offen</span><span style="margin-left:auto">je Strich 1 Fahrt</span></div>') if label else ""
    return (f'<div style="display:flex;align-items:flex-end;gap:{gap}px;height:{h+5}px;border-bottom:var(--bw) solid var(--line)">{out}</div>{lab}')

MONTH = [(62, "D"), (14, "A"), (9, "P"), (81, "D"), (14, "A"), (33, "P"), (120, "D"), (14, "A"), (46, "D"), (7, "P"),
         (14, "A"), (205, "D"), (12, "P"), (14, "A"), (58, "D"), (14, "O"), (81, "O"), (9, "O"), (62, "O")]

TRIPS = [  # Tag, Zeit, von, nach, km, Frist, Vorschlag, Grund
    ("Mo 8.12.", "18:20–18:41", "Büro Pasing", "Zuhause Gauting", 14, "morgen", "Arbeitsweg", "Arbeitszeit-Ende"),
    ("Mi 10.12.", "08:10–09:12", "Gauting", "Ingolstadt, Brandl Metallbau", 81, "3 Tage", "dienstlich", "gespeicherter Kunde"),
    ("Mi 10.12.", "17:05–17:22", "Ingolstadt", "Baumarkt Manching", 9, "3 Tage", "privat", "nach 17 Uhr"),
    ("Fr 12.12.", "07:42–08:31", "Gauting", "Augsburg, Messe", 62, "5 Tage", "dienstlich", "Termin im Kalender"),
]

def chip(t, kind="ac2"):
    return (f'<span style="background:var(--{kind});color:var(--on{kind});font:700 12px/1 var(--font);padding:4px 6px;'
            f'border-radius:3px;white-space:nowrap">{t}</span>')

def title(t, size=34, extra=""):
    return f'<div style="{HEAD};font-size:{size}px;line-height:1.02;{extra}">{t}</div>'

def strip(s, prefix="w"):
    """Entfernt Leerraum und fasst mehrfach genutzte Inline-Stile zu Klassen zusammen (Präfix je Variante, damit sich
    Varianten auf der Übersichtsseite nicht stören). Farben bleiben CSS-Variablen."""
    s = re.sub(r">\s+<", "><", s.strip())
    def headcls(m):
        st = m.group(1)
        if HEAD not in st:
            return m.group(0)
        rest = st.replace(HEAD, "").strip(";").replace(";;", ";")
        return f' class="{prefix}h"' + (f' style="{rest}"' if rest else "")
    s = re.sub(r' style="([^"]*)"', headcls, s)
    from collections import Counter
    cnt = Counter(re.findall(r' style="([^"]*)"', s))
    css, n = [], 0
    for st, c in cnt.most_common():
        if c < 2 or len(st) * (c - 1) < 40:
            continue
        n += 1
        cl = f"{prefix}{n}"
        s = s.replace(f' style="{st}"', f' class="{cl}"')
        s = s.replace(f' class="{prefix}h" class="{cl}"', f' class="{prefix}h {cl}"')
        css.append(f".{cl}{{{st}}}")
    css = [f".{prefix} svg{{fill:none;stroke:currentColor;stroke-linecap:square;flex:none}}", f".{prefix}h{{{HEAD}}}"] + css
    s = s.replace("<div ", f'<div class="{prefix}" ', 1)
    i = s.index(">") + 1
    s = s[:i] + "<style>" + "".join(css) + "</style>" + s[i:]
    return s

# ================================================================ EINGANG
def eingang_mf():
    cards = ""
    for d, t, a, b, km, f, v, g in TRIPS[:3]:
        cards += (f'<div style="background:var(--card);border-radius:12px;margin:0 16px 12px;box-shadow:0 1px 3px var(--line);overflow:hidden">'
                  f'<div style="height:64px;background:var(--line);opacity:.18"></div>'
                  f'<div style="padding:10px 14px"><div style="display:flex;justify-content:space-between;font-size:13px;color:var(--mute)"><span>{d} · {t}</span><b style="color:var(--fg)">{km} km</b></div>'
                  f'<div style="font-weight:600;margin:3px 0 10px">{a} → {b}</div>'
                  f'<div style="display:flex;gap:8px"><span style="flex:1;text-align:center;padding:8px;border-radius:8px;border:1px solid var(--line)">Privat</span>'
                  f'<span style="flex:1;text-align:center;padding:8px;border-radius:8px;background:var(--ac);color:var(--onac)">Geschäftlich</span></div></div></div>')
    body = (sb() + '<div style="display:flex;justify-content:space-between;align-items:center;padding:6px 16px">'
            '<span style="display:flex;align-items:center;gap:8px;font-size:13px"><span style="width:38px;height:22px;border-radius:11px;background:var(--ac);position:relative"><span style="position:absolute;right:2px;top:2px;width:18px;height:18px;border-radius:50%;background:var(--card)"></span></span>Auto-Erfassung</span>'
            '<span style="color:var(--ac);font-weight:600">Alle prüfen</span></div>'
            '<div style="font:700 32px var(--font);padding:4px 16px 12px">Posteingang</div>' + cards + tab_mf("in"))
    return frame(body)

def eingang_p1():
    rows = ""
    for i, (d, t, a, b, km, f, v, g) in enumerate(TRIPS):
        urgent = i == 0
        vc = {"dienstlich": "var(--ac)", "privat": "var(--pv)", "Arbeitsweg": "var(--aw)"}[v]
        rows += (f'<div style="display:flex;border-bottom:1px solid var(--line);background:var(--card)">'
                 f'<div style="width:76px;flex:none;padding:10px 0 10px 10px;{HEAD};font-size:{18 if urgent else 17}px;line-height:1;overflow:hidden;'
                 f'{"background:var(--ac2);color:var(--onac2);" if urgent else "color:var(--mute);"}">{("bis" if urgent else "noch") + "<br>" + f}</div>'
                 f'<div style="flex:1;padding:9px 12px;min-width:0"><div style="font-size:13px;color:var(--mute)">{d} · {t}</div>'
                 f'<div style="font-weight:700;font-size:17px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{b}</div>'
                 f'<div style="font-size:13px;margin-top:2px"><span style="display:inline-block;width:9px;height:9px;background:{vc};margin-right:5px;outline:1px solid var(--line)"></span>{v} <span style="color:var(--mute)">· {g}</span></div></div>'
                 f'<div style="padding:10px 12px 0 0;text-align:right;{HEAD};font-size:22px">{km}<div style="font:600 11px var(--font);color:var(--mute)">km</div></div></div>')
    head = sign(f'<div style="display:flex;justify-content:space-between;align-items:flex-start"><div>{title("Eingang", 30)}'
                f'<div style="font-size:14px;margin-top:2px">4 Fahrten offen · 166 km</div></div>'
                f'<div style="text-align:right;{HEAD};font-size:13px">7-Tage-Frist{ic("arrow", 30, 2.6, "display:block;margin:2px 0 0 auto")}</div></div>',
                extra="margin:4px 12px 10px")
    month = (f'<div style="margin:0 16px 10px"><div style="display:flex;justify-content:space-between;{HEAD};font-size:14px;margin-bottom:4px">'
             f'<span>Dezember · 19 Fahrten</span><span>869 km</span></div>{posts(MONTH, 40, 11, 6)}</div>')
    btn = (f'<div style="position:absolute;left:12px;right:12px;bottom:96px">'
           f'<div style="font-size:13px;color:var(--mute);margin-bottom:6px;display:flex;justify-content:space-between"><span>{ic("arrow",14,2)} wischen = dienstlich</span><span>{ic("left",14,2)} = privat / Arbeitsweg</span></div>'
           f'<div style="{BOX};background:var(--fg);color:var(--bg);padding:14px;display:flex;justify-content:center;gap:8px;{HEAD};font-size:20px">{ic("check",22,3)}Alle 4 wie vorgeschlagen bestätigen</div></div>')
    return frame(sb() + head + month + f'<div style="margin:0 12px;border-top:var(--bw) solid var(--line)">{rows}</div>' + btn + tab_own("in"))

def eingang_tage():
    days = [("Mo", "8", 1), ("Di", "9", 0), ("Mi", "10", 2), ("Do", "11", 0), ("Fr", "12", 1), ("Sa", "13", 0), ("So", "14", 0)]
    strip_ = ""
    for wd, n, c in days:
        on = n == "8"
        strip_ += (f'<div style="flex:1;text-align:center;padding:8px 0;{"background:var(--ac2);color:var(--onac2);" if on else ""}'
                   f'border-right:1px solid var(--line)"><div style="font-size:11px">{wd}</div><div style="{HEAD};font-size:22px">{n}</div>'
                   f'<div style="font-size:11px">{"●"*c or "–"}</div></div>')
    rows = ""
    for d, t, a, b, km, f, v, g in TRIPS[:2]:
        rows += (f'<div style="padding:12px 16px;border-bottom:1px solid var(--line)"><div style="{ROW};justify-content:space-between">'
                 f'<b>{a} → {b}</b><span style="{HEAD};font-size:18px">{km} km</span></div><div style="font-size:12px;color:var(--mute)">{d} {t} · Frist {f}</div></div>')
    return frame(sb() + f'<div style="padding:8px 16px">{title("Diese Woche")}</div>'
                 f'<div style="display:flex;margin:0 16px;{BOX};overflow:hidden">{strip_}</div>'
                 f'<div style="padding:14px 16px 6px;{HEAD};font-size:15px">Montag, 8.12. · läuft morgen ab</div>{rows}'
                 f'<div style="margin:14px 16px;{BOX};padding:12px;text-align:center;font-weight:700">Woche bestätigen (4)</div>' + tab_own("in"))

def eingang_stapel():
    d, t, a, b, km, f, v, g = TRIPS[1]
    btns = ""
    for n, k in [("dienstlich", "ac"), ("Arbeitsweg", "fg"), ("privat", "card")]:
        btns += (f'<div style="{BOX};padding:16px;margin-bottom:10px;{HEAD};font-size:22px;'
                 f'background:var(--{k});color:{"var(--onac)" if k=="ac" else ("var(--bg)" if k=="fg" else "var(--fg)")}">{n}</div>')
    return frame(sb() + f'<div style="padding:8px 16px;{ROW};justify-content:space-between">{title("1 von 4")}'
                 f'<span style="font-size:13px;color:var(--mute)">überspringen {ic("chev",14)}</span></div>'
                 f'<div style="margin:6px 16px 18px;{BOX};background:var(--card);padding:18px;position:relative">'
                 f'<div style="position:absolute;right:-1px;top:-1px">{chip("Frist "+f)}</div>'
                 f'<div style="font-size:13px;color:var(--mute)">{d} · {t}</div><div style="{HEAD};font-size:60px;line-height:1">{km}<span style="font-size:22px"> km</span></div>'
                 f'<div style="font-weight:700;margin-top:6px">{a}</div><div style="border-left:3px dotted var(--line);height:18px;margin:3px 7px"></div><div style="font-weight:700">{b}</div>'
                 f'<div style="font-size:13px;color:var(--mute);margin-top:10px">Vorschlag: {v} ({g})</div></div>'
                 f'<div style="margin:0 16px">{btns}</div>' + tab_own("in"))

def eingang_zeilen():
    head = ('<div style="display:grid;grid-template-columns:60px 1fr 46px 30px;font-size:11px;color:var(--mute);padding:6px 16px;'
            'border-bottom:var(--bw) solid var(--line)"><span>Frist</span><span>Fahrt</span><span>km</span><span>✓</span></div>')
    rows = ""
    for d, t, a, b, km, f, v, g in TRIPS:
        rows += (f'<div style="display:grid;grid-template-columns:60px 1fr 46px 30px;padding:9px 16px;border-bottom:1px solid var(--line);font-size:14px">'
                 f'<span style="font-weight:700">{f}</span><span>{b}<br><small style="color:var(--mute)">{d} · {v}</small></span>'
                 f'<span style="{HEAD}">{km}</span><span style="width:20px;height:20px;border:var(--bw) solid var(--line)"></span></div>')
    return frame(sb() + f'<div style="padding:8px 16px 10px">{title("Offene Zeilen")}<div style="font-size:13px;color:var(--mute)">wie im Papierbuch, Häkchen setzen</div></div>'
                 + head + rows + f'<div style="margin:16px;{BOX};padding:12px;text-align:center;font-weight:700">Markierte bestätigen</div>' + tab_own("in"))

# ================================================================ EINORDNEN
def einordnen_mf():
    d, t, a, b, km, f, v, g = TRIPS[1]
    fld = lambda k, val: (f'<div style="display:flex;justify-content:space-between;padding:13px 16px;border-bottom:1px solid var(--line)">'
                         f'<span style="color:var(--mute)">{k}</span><span>{val}</span></div>')
    return frame(sb() + f'<div style="display:flex;justify-content:space-between;padding:6px 16px;color:var(--ac)"><span>Abbrechen</span><b>Fahrt</b><span>Speichern</span></div>'
                 f'<div style="height:200px;background:var(--line);opacity:.2"></div>'
                 f'<div style="padding:12px 16px"><div style="font-size:13px;color:var(--mute)">{d} · {t}</div><div style="font-weight:700;font-size:18px">{a} → {b}</div><div>{km} km</div></div>'
                 f'<div style="display:flex;margin:4px 16px 12px;border-radius:9px;border:1px solid var(--line);overflow:hidden">'
                 f'<span style="flex:1;text-align:center;padding:9px;background:var(--ac);color:var(--onac)">Geschäftlich</span><span style="flex:1;text-align:center;padding:9px">Privat</span></div>'
                 + fld("Zweck", "Kundentermin") + fld("Notiz", "") + fld("Fahrzeug", "VW Passat") + fld("Arbeitsplatz", "Büro Pasing")
                 + f'<div style="margin:18px 16px;border-radius:10px;background:var(--ac);color:var(--onac);text-align:center;padding:14px;font-weight:700">Bestätigen</div>')

def einordnen_p1():
    d, t, a, b, km, f, v, g = TRIPS[1]
    lane = lambda ico, txt, sub, st: (f'<div style="{ROW};gap:10px;padding:12px;{st}">{ico}<div><div style="{HEAD};font-size:19px">{txt}</div>'
                                      f'<div style="font-size:12px;opacity:.8">{sub}</div></div></div>')
    req = ""
    for k, val, ok in [("Ziel", "Ingolstadt, Brandl Metallbau", 1), ("Zweck", "Abnahme Hallentor", 1), ("Partner", "Hr. Brandl", 1), ("Umweg", "keiner", 1)]:
        req += (f'<div style="display:flex;gap:8px;padding:7px 0;border-bottom:1px dashed var(--line);font-size:14px">'
                f'{ic("check",16,3)}<span style="width:62px;color:var(--mute)">{k}</span><b style="flex:1">{val}</b>{ic("pen",14,2)}</div>')
    card = (f'<div style="margin:4px 12px;{BOX};background:var(--card);padding:14px;position:relative">'
            f'<div style="{ROW};justify-content:space-between"><span style="font-size:13px;color:var(--mute)">{d} · {t}</span>{chip("Frist "+f)}</div>'
            f'<div style="{ROW};gap:10px;margin-top:8px"><div style="{HEAD};font-size:54px;line-height:.9">{km}</div><div style="font-size:14px">km<br>Tacho 48.134 → 48.215</div></div>'
            f'<div style="font-weight:700;margin-top:8px">{a} {ic("arrow",14,2,"vertical-align:-2px")} {b}</div>'
            f'<div style="margin-top:8px;padding:6px 8px;border-left:4px solid var(--ac);background:var(--bg);font-size:13px">Vorschlag <b>dienstlich</b>, weil: gespeicherter Kunde „Brandl“, Werktag 8 Uhr</div>'
            f'<div style="margin-top:10px;{HEAD};font-size:13px">Pflichtangaben fürs Finanzamt</div>{req}</div>')
    swipe = (f'<div style="display:flex;margin:12px 12px 0;gap:8px">'
             f'<div style="flex:1;{BOX};background:var(--card)">{lane(ic("left",22,2.6),"privat","nach links wischen","")}</div>'
             f'<div style="flex:1.2">{sign(lane(ic("arrow",22,2.6),"dienstlich","nach rechts · Vorschlag",""),"0")}</div></div>'
             f'<div style="margin:8px 12px;{BOX};{ROW};justify-content:center;gap:8px;padding:11px;'
             f'background:repeating-linear-gradient(135deg,var(--bg) 0 6px,var(--card) 6px 12px);font-weight:700">{ic("home",18,2.4)}Arbeitsweg (Entfernungspauschale)</div>')
    hist = (f'<div style="margin:10px 12px;font-size:12px;color:var(--mute);{ROW};gap:6px">{ic("lock",14,2)}Nach dem Bestätigen wird jede Änderung mit Datum und Grund im Verlauf gezeigt.</div>')
    return frame(sb() + f'<div style="padding:4px 16px 6px;{ROW};justify-content:space-between">{title("Einordnen", 30)}<span style="font-size:13px;color:var(--mute)">2 von 4 · {ic("x",16,2.4,"vertical-align:-3px")}</span></div>'
                 + card + hist + f'<div style="position:absolute;left:0;right:0;bottom:34px"><div style="text-align:center;font-size:12px;color:var(--mute)">Ein Wisch ordnet ein und öffnet die nächste Fahrt</div>' + swipe + '</div>')

def einordnen_spuren():
    d, t, a, b, km, f, v, g = TRIPS[1]
    lanes = ""
    for n, s, on in [("Dienstlich", "Kunde, Zweck, Partner", 1), ("Arbeitsweg", "Wohnung ↔ erste Tätigkeitsstätte", 0), ("Privat", "nur Kilometer", 0)]:
        lanes += (f'<div style="{BOX};margin:0 16px 10px;padding:16px;{ROW};justify-content:space-between;'
                  f'{"background:var(--ac);color:var(--onac);" if on else "background:var(--card);"}'
                  f'"><div><div style="{HEAD};font-size:24px">{n}</div><div style="font-size:13px">{s}</div></div>{ic("arrow",26,2.6)}</div>')
    return frame(sb() + f'<div style="padding:8px 16px">{title("Wohin gehört die Fahrt?",28)}</div>'
                 f'<div style="padding:4px 16px 14px;font-size:15px">{d} · {a} → {b} · <b>{km} km</b></div>' + lanes
                 + '<div style="padding:6px 16px;font-size:13px;color:var(--mute)">Ein Tipp ordnet ein und springt zur nächsten Fahrt.</div>')

def einordnen_formular():
    d, t, a, b, km, f, v, g = TRIPS[1]
    fl = ""
    for k, val in [("Datum", "Mi 10.12.2026"), ("Abfahrt", "08:10 · Tacho 48.134"), ("Ankunft", "09:12 · Tacho 48.215"), ("Reiseziel", b),
                   ("Reisezweck", "Abnahme Hallentor"), ("Geschäftspartner", "Hr. Brandl"), ("Umweg", "–")]:
        fl += (f'<div style="border-bottom:1px solid var(--line);padding:7px 0"><div style="font-size:11px;color:var(--mute);{HEAD}">{k}</div>'
               f'<div style="font-size:16px">{val}</div></div>')
    return frame(sb() + f'<div style="padding:8px 16px">{title("Fahrtbeleg Nr. 214",28)}</div>'
                 f'<div style="margin:4px 16px;{BOX};background:var(--card);padding:8px 14px">{fl}</div>'
                 f'<div style="display:flex;gap:8px;margin:14px 16px"><span style="flex:1;{BOX};padding:12px;text-align:center">privat</span>'
                 f'<span style="flex:2;{BOX};padding:12px;text-align:center;background:var(--fg);color:var(--bg);font-weight:700">dienstlich speichern</span></div>')

def einordnen_grund():
    d, t, a, b, km, f, v, g = TRIPS[3]
    req = "".join(f'<div style="display:flex;gap:8px;padding:6px 0;border-bottom:1px dashed var(--line);font-size:14px">'
                  f'<span style="width:62px;color:var(--mute)">{k}</span><b style="flex:1">{val}</b>{ic("pen",14,2)}</div>'
                  for k, val in [("Ziel", "Augsburg, Messe Halle 5"), ("Zweck", "Messebesuch, Kundengespräche"), ("Partner", "Fa. Kessler")])
    return frame(sb() + f'<div style="padding:4px 16px 6px;{ROW};justify-content:space-between">{title("Vorschlag prüfen",28)}<span style="font-size:13px;color:var(--mute)">4 von 4 · {ic("x",16,2.4,"vertical-align:-3px")}</span></div>'
                 f'<div style="margin:6px 12px;padding:14px;{BOX};background:var(--card)"><div style="{ROW};justify-content:space-between"><span style="font-size:13px;color:var(--mute)">{d} · {t}</span>{chip("Frist "+f)}</div>'
                 f'<div style="font-weight:700;font-size:18px;margin-top:4px">{a} → {b} · {km} km</div>'
                 f'<div style="margin:12px 0 4px;{HEAD};font-size:34px;line-height:1">dienstlich</div><div style="font-size:14px;padding-left:8px;border-left:4px solid var(--ac)">weil: Termin „Messe Augsburg“ im Kalender, Werktag 7–19 Uhr</div>'
                 f'<div style="margin-top:12px;{HEAD};font-size:13px">Angaben fürs Finanzamt</div>{req}</div>'
                 f'<div style="position:absolute;left:12px;right:12px;bottom:34px">'
                 f'<div style="{BOX};background:var(--ac);color:var(--onac);padding:16px;text-align:center;{HEAD};font-size:22px">Stimmt so</div>'
                 f'<div style="margin-top:8px;{ROW};gap:8px"><span style="flex:1;{BOX};padding:12px;text-align:center;background:var(--card)">privat</span><span style="flex:1;{BOX};padding:12px;text-align:center;background:var(--card)">Arbeitsweg</span></div>'
                 f'<div style="text-align:center;font-size:12px;color:var(--mute);margin-top:6px">oder wischen: rechts dienstlich · links privat</div></div>')

# ================================================================ PLUS
def dim_inbox():
    return ('<div style="position:absolute;inset:0;background:var(--fg);opacity:.45"></div>')

def plus_mf():
    sheet = (f'<div style="position:absolute;left:8px;right:8px;bottom:100px;background:var(--card);border-radius:14px;overflow:hidden">'
             f'<div style="padding:14px;border-bottom:1px solid var(--line);text-align:center;color:var(--ac);font-size:17px">Fahrt hinzufügen</div>'
             f'<div style="padding:14px;border-bottom:1px solid var(--line);text-align:center;color:var(--ac);font-size:17px">Kilometerstand hinzufügen</div>'
             f'<div style="padding:14px;text-align:center;color:var(--ac);font-size:17px">Fahrt manuell starten</div></div>'
             f'<div style="position:absolute;left:8px;right:8px;bottom:40px;background:var(--card);border-radius:14px;padding:14px;text-align:center;font-weight:700;color:var(--ac)">Abbrechen</div>')
    return frame(sb() + '<div style="font:700 32px var(--font);padding:40px 16px">Posteingang</div>' + dim_inbox() + sheet)

def plus_p1():
    def panel(ico, t, sub, hint, main=False):
        inner = (f'<div style="{ROW};gap:12px">{ic(ico,34,2.4)}<div style="flex:1"><div style="{HEAD};font-size:{26 if main else 22}px;line-height:1">{t}</div>'
                 f'<div style="font-size:13px;margin-top:3px">{sub}</div></div>{ic("arrow",26,2.6)}</div>'
                 f'<div style="margin-top:8px;padding-top:7px;border-top:1px solid currentColor;font-size:12px;opacity:.9">{hint}</div>')
        if main:
            return sign(inner, "14px", "margin-bottom:10px")
        return f'<div style="{BOX};background:var(--card);padding:14px;margin-bottom:10px">{inner}</div>'
    recent = "".join(f'<span style="border:1px solid var(--line);border-radius:var(--radius);padding:2px 6px;white-space:nowrap">{x}</span>' for x in ["Brandl", "Messe Augsburg", "Büro"])
    recent = f'<span style="display:inline-flex;gap:5px;vertical-align:middle">{recent}</span>' 
    return frame(sb() + f'<div style="padding:4px 12px">'
                 f'<div style="{ROW};justify-content:space-between">{title("Neu eintragen",30)}{ic("x",22,2.4)}</div>'
                 f'<div style="{ROW};justify-content:space-between;margin:10px 0 14px;padding:10px 0;border-top:var(--bw) solid var(--line);border-bottom:var(--bw) solid var(--line)">'
                 f'<div style="font-size:13px">Tacho laut Buch<br><b>VW Passat · M-WB 2741</b></div>{roll("48.215",24)}</div>'
                 + panel("play", "Fahrt starten", "ab jetzt mit Uhr und Tacho", "Startstand oben wird übernommen", True)
                 + panel("pen", "Fahrt von Hand", "auch nachträglich", "Zuletzt: " + recent)
                 + panel("odo", "Kilometerstand", "ablesen oder Foto", "Zuletzt abgelesen am 12.12. · nächstes Mal bis 31.12.")
                 + '</div>' + tab_own("plus"))

def plus_faecher():
    items = [("Von Hand", "pen", -110, -40), ("Tacho", "odo", 0, -130), ("Start", "play", 110, -40)]
    out = ""
    for n, i, x, y in items:
        out += (f'<div style="position:absolute;left:{195+x-42}px;bottom:{150-y}px;width:84px;text-align:center">'
                f'<div style="width:62px;height:62px;margin:0 auto;{BOX};border-radius:50%;background:var(--card);display:flex;align-items:center;justify-content:center">{ic(i,28,2.2)}</div>'
                f'<div style="{HEAD};font-size:14px;margin-top:4px;color:var(--bg)">{n}</div></div>')
    return frame(sb() + '<div style="padding:40px 16px">' + title("Eingang") + '</div>' + dim_inbox() + out
                 + f'<div style="position:absolute;left:163px;bottom:110px;width:64px;height:64px;border-radius:50%;background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center">{ic("x",28,3)}</div>')

def plus_start():
    return frame(sb() + f'<div style="padding:8px 16px">{title("Neu")}</div>'
                 f'<div style="margin:30px auto 10px;width:230px;height:230px;border-radius:50%;border:6px solid var(--fg);background:var(--ac);color:var(--onac);display:flex;flex-direction:column;align-items:center;justify-content:center">'
                 f'{ic("play",54,2.4)}<div style="{HEAD};font-size:28px">Fahrt starten</div><div style="font-size:13px">Tacho 48.215</div></div>'
                 f'<div style="display:flex;gap:10px;margin:30px 16px">'
                 f'<div style="flex:1;{BOX};padding:16px;text-align:center;background:var(--card)">{ic("pen",26)}<br><b>Von Hand</b></div>'
                 f'<div style="flex:1;{BOX};padding:16px;text-align:center;background:var(--card)">{ic("odo",26)}<br><b>Tachostand</b></div></div>' + tab_own("plus"))

def plus_ziele():
    chips = ""
    for n, k in [("Brandl Metallbau, Ingolstadt", "81 km"), ("Messe Augsburg", "62 km"), ("Büro Pasing", "14 km"), ("Steuerkanzlei Starnberg", "11 km")]:
        chips += (f'<div style="{ROW};justify-content:space-between;padding:13px 16px;border-bottom:1px solid var(--line)">'
                  f'<span>{ic("pin",18,2,"vertical-align:-3px")} {n}</span><b>{k}</b></div>')
    return frame(sb() + f'<div style="padding:8px 16px">{title("Wohin ging es?",28)}</div>'
                 f'<div style="margin:6px 16px 10px;{BOX};padding:11px;background:var(--card);color:var(--mute)">{ic("search",18,2,"vertical-align:-4px")} Ziel eingeben</div>'
                 f'<div style="padding:4px 16px;font-size:12px;color:var(--mute);{HEAD}">Häufige Ziele – ein Tipp legt die Fahrt an</div>{chips}'
                 f'<div style="display:flex;gap:8px;margin:16px"><span style="flex:1;{BOX};padding:11px;text-align:center">Tachostand</span><span style="flex:1;{BOX};padding:11px;text-align:center">Fahrt starten</span></div>' + tab_own("plus"))

# ================================================================ FAHRTEN
def fahrten_mf():
    out = ""
    for day, items in [("Freitag, 12. Dez.", [("Gauting → Augsburg, Messe", "62 km", "Geschäftlich")]),
                       ("Mittwoch, 10. Dez.", [("Gauting → Ingolstadt", "81 km", "Geschäftlich"), ("Ingolstadt → Manching", "9 km", "Privat")]),
                       ("Montag, 8. Dez.", [("Büro → Zuhause", "14 km", "Privat")])]:
        out += f'<div style="padding:12px 16px 4px;font-size:13px;color:var(--mute)">{day}</div>'
        for r, k, z in items:
            out += (f'<div style="background:var(--card);margin:0 16px 8px;border-radius:12px;padding:12px 14px;box-shadow:0 1px 3px var(--line);display:flex;justify-content:space-between">'
                    f'<div><div style="font-weight:600">{r}</div><div style="font-size:13px;color:var(--ac)">{z}</div></div><b>{k}</b></div>')
    return frame(sb() + '<div style="font:700 32px var(--font);padding:6px 16px">Fahrten</div>'
                 '<div style="display:flex;margin:4px 16px;border-radius:9px;border:1px solid var(--line);overflow:hidden;font-size:14px">'
                 '<span style="flex:1;text-align:center;padding:7px;background:var(--ac);color:var(--onac)">Alle</span><span style="flex:1;text-align:center;padding:7px">Geschäftlich</span><span style="flex:1;text-align:center;padding:7px">Privat</span></div>'
                 + out + tab_mf("road"))

def fahrten_p1():
    rows = [("12.12.", "48.215", "Gauting → Augsburg, Messe", "62", "D", ""),
            ("10.12.", "48.153", "Ingolstadt → Baumarkt Manching", "9", "P", ""),
            ("10.12.", "48.144", "Gauting → Ingolstadt, Brandl", "81", "D", "geändert +3 Tage · Zweck ergänzt"),
            ("GAP", "", "48.012 → 48.063", "51", "", ""),
            ("8.12.", "48.012", "Büro Pasing → Gauting", "14", "A", ""),
            ("5.12.", "47.998", "Gauting → Starnberg, Kanzlei", "11", "D", "")]
    out = ""
    for dt, odo, r, km, z, ch in rows:
        if dt == "GAP":
            out += (f'<div style="display:flex;background:var(--ac2);color:var(--onac2);border:var(--bw) solid var(--line);margin:2px 0">'
                    f'<div style="width:86px;padding:8px 10px;{HEAD};font-size:15px">LÜCKE<br>{km} km</div><div style="flex:1;padding:8px 10px;font-weight:700;font-size:14px">Tacho {r}<br>'
                    f'<span style="font-weight:400;font-size:12px">nachtragen oder als privat erfassen</span></div></div>')
            continue
        mk = {"D": "var(--ac)", "P": "var(--pv)", "A": "repeating-linear-gradient(135deg,var(--aw) 0 2px,transparent 2px 5px)"}[z]
        out += (f'<div style="display:flex;border-bottom:1px solid var(--line)">'
                f'<div style="width:86px;padding:8px 10px;border-right:var(--bw) solid var(--line);{HEAD};font-size:16px">{odo}<div style="font:12px var(--font);color:var(--mute)">{dt}</div></div>'
                f'<div style="width:6px;background:{mk}"></div>'
                f'<div style="flex:1;padding:8px 10px;min-width:0"><div style="font-weight:600;font-size:14px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{r}</div>'
                + (f'<div style="font-size:12px;margin-top:2px">{ic("pen",12,2,"vertical-align:-1px")} {ch}</div>' if ch else "")
                + f'</div><div style="padding:8px 12px 0 0;{HEAD};font-size:18px">{km}</div></div>')
    head = (f'<div style="margin:6px 12px 10px;display:flex;justify-content:space-between;align-items:flex-end"><div>{title("Dezember",34)}'
            f'<div style="font-size:13px;color:var(--mute)">VW Passat · M-WB 2741</div></div><div style="text-align:right;font-size:11px;color:var(--mute)">'
            f'Tacho 1.12. {roll("47.346",14)}<br><span style="display:inline-block;margin-top:4px">heute {roll("48.215",14)}</span></div></div>')
    mon = "".join(f'<span style="padding:6px 10px;{HEAD};font-size:14px;{"border-bottom:4px solid var(--ac)" if m=="Dez" else "color:var(--mute)"}">{m}</span>' for m in ["Sep", "Okt", "Nov", "Dez"])
    return frame(sb() + f'<div style="display:flex;justify-content:space-between;align-items:center;padding:0 12px"><div style="display:flex">{mon}</div>'
                 f'<span style="font-size:12px;{ROW};gap:4px">{ic("lock",14,2)} Kette geprüft</span></div>' + head
                 + f'<div style="margin:0 12px;border-top:var(--bw) solid var(--line);background:var(--card)">{out}</div>'
                 + f'<div style="margin:10px 12px;font-size:12px;color:var(--mute)">869 km · 19 Fahrten · 1 Lücke · 1 Änderung. Antippen zeigt den ganzen Verlauf einer Fahrt.</div>' + tab_own("road"))

def fahrten_zeit():
    out = ""
    for t, r, k in [("Fr 12.12. 07:42", "Gauting → Augsburg, Messe", "62 km dienstlich"), ("Mi 10.12. 17:05", "Ingolstadt → Manching", "9 km privat"),
                    ("Mi 10.12. 08:10", "Gauting → Ingolstadt", "81 km dienstlich"), ("Mo 8.12. 18:20", "Büro → Zuhause", "14 km Arbeitsweg")]:
        out += (f'<div style="display:flex;gap:12px;padding:0 16px"><div style="width:14px;display:flex;flex-direction:column;align-items:center">'
                f'<span style="width:12px;height:12px;border:var(--bw) solid var(--line);border-radius:50%;background:var(--ac)"></span><span style="flex:1;width:2px;background:var(--line)"></span></div>'
                f'<div style="padding-bottom:18px"><div style="font-size:12px;color:var(--mute)">{t}</div><b>{r}</b><div style="font-size:13px">{k}</div></div></div>')
    return frame(sb() + f'<div style="padding:8px 16px 14px">{title("Dezember")}</div>{out}' + tab_own("road"))

def fahrten_kalender():
    cells = ""
    kms = {1: 46, 2: 14, 3: 120, 4: 14, 5: 11, 8: 14, 10: 90, 12: 62}
    for d in range(1, 32):
        k = kms.get(d)
        cells += (f'<div style="height:52px;border:1px solid var(--line);padding:3px;font-size:11px;{"background:var(--card);" if k else ""}">{d}'
                  f'{f"<div style=\"{HEAD};font-size:15px;text-align:right\">{k}</div>" if k else ""}</div>')
    return frame(sb() + f'<div style="padding:8px 16px 10px">{title("Dezember")}</div>'
                 f'<div style="display:grid;grid-template-columns:repeat(7,1fr);margin:0 16px">{cells}</div>'
                 f'<div style="padding:12px 16px;font-size:13px">Tag antippen für Fahrten · Lücke am 6.–7.12.</div>' + tab_own("road"))

def fahrten_tabelle():
    hd = '<div style="display:grid;grid-template-columns:48px 70px 1fr 36px 20px;gap:4px;padding:6px 12px;font-size:10px;color:var(--mute);border-bottom:var(--bw) solid var(--line)"><span>Datum</span><span>Tacho</span><span>Ziel, Zweck</span><span>km</span><span>Art</span></div>'
    rows = ""
    for r in [("12.12.", "48.215", "Augsburg, Messe", "62", "D"), ("10.12.", "48.153", "Manching", "9", "P"), ("10.12.", "48.144", "Ingolstadt, Brandl", "81", "D"),
              ("8.12.", "47.998", "Gauting", "14", "A"), ("5.12.", "47.984", "Starnberg, Kanzlei", "11", "D"), ("4.12.", "47.973", "Gauting", "14", "A")]:
        rows += ('<div style="display:grid;grid-template-columns:48px 70px 1fr 36px 20px;gap:4px;padding:9px 12px;font-size:13px;border-bottom:1px solid var(--line)">'
                 + "".join(f"<span>{x}</span>" for x in r) + '</div>')
    return frame(sb() + f'<div style="padding:8px 12px">{title("Buch Dezember",28)}</div>{hd}{rows}' + tab_own("road"))

# ================================================================ BERICHT
def bericht_mf():
    return frame(sb() + '<div style="display:flex;justify-content:space-between;align-items:center;padding:6px 16px"><span style="font:700 32px var(--font)">Berichte</span>'
                 f'<span style="color:var(--ac)">{ic("plus",26,2.4)}</span></div>'
                 + "".join(f'<div style="background:var(--card);margin:8px 16px;border-radius:12px;padding:14px;box-shadow:0 1px 3px var(--line)">'
                           f'<div style="display:flex;justify-content:space-between"><b>{m}</b><span style="color:var(--ac)">{ic("share",20,2)}</span></div>'
                           f'<div style="font-size:13px;color:var(--mute)">VW Passat · {n} Fahrten · {k} km</div></div>'
                           for m, n, k in [("November 2026", 31, "1.904"), ("Oktober 2026", 27, "1.611"), ("September 2026", 29, "1.744")])
                 + '<div style="margin:16px;font-size:13px;color:var(--mute)">Tippen Sie auf +, um einen neuen Bericht zu erstellen: Fahrzeug, Zeitraum, Fahrtart, Kilometerstände, dann Vorschau.</div>'
                 + tab_mf("doc"))

def bericht_p1():
    seg = (f'<div style="display:flex;height:30px;{BOX};overflow:hidden">'
           f'<div style="flex:572;background:var(--ac)"></div><div style="flex:70;background:repeating-linear-gradient(135deg,var(--aw) 0 2px,var(--card) 2px 5px);border-left:var(--bw) solid var(--line)"></div>'
           f'<div style="flex:61;background:var(--pv);border-left:var(--bw) solid var(--line)"></div></div>')
    leg = (f'<div style="display:flex;justify-content:space-between;margin-top:6px"><div><div style="{HEAD};font-size:30px;line-height:1">572</div><div style="font-size:12px">km dienstlich · 81 %</div></div>'
           f'<div><div style="{HEAD};font-size:20px;line-height:1.4">70</div><div style="font-size:12px">Arbeitsweg</div></div><div style="text-align:right"><div style="{HEAD};font-size:20px;line-height:1.4">61</div><div style="font-size:12px">privat</div></div></div>')
    seal = (f'<div style="{ROW};gap:10px;margin:12px 12px 0;padding:10px 12px;border:var(--bw) dashed var(--line);border-radius:var(--radius)">'
            f'{ic("lock",26,2.2)}<div style="font-size:13px"><b>Buch unverändert · 214 Einträge</b><br>Prüfsumme 7F3A 91C0 · 1 Änderung mit Grund</div></div>')
    months = "".join(f'<span style="flex:1;text-align:center;padding:8px 0;{HEAD};font-size:15px;{"background:var(--fg);color:var(--bg)" if m=="Dez" else ""}">{m}</span>'
                     for m in ["Sep", "Okt", "Nov", "Dez", "Jahr"])
    return frame(sb() + f'<div style="padding:4px 12px 8px">{title("Bericht",30)}</div>'
                 f'<div style="display:flex;margin:0 12px;{BOX};overflow:hidden">{months}</div>'
                 f'<div style="margin:12px 12px 0;{BOX};background:var(--card);padding:12px"><div style="{ROW};justify-content:space-between;font-size:13px;margin-bottom:6px">'
                 f'<span>Dezember bis heute · 15 eingeordnet</span><b>703 km</b></div>{seg}{leg}</div>' + seal
                 + f'<div style="margin:10px 12px 0;font-size:13px">' + "".join(f'<div style="{ROW};gap:8px;padding:5px 0;border-bottom:1px solid var(--line)"><span style="width:16px;height:16px;border:var(--bw) solid var(--line);{"background:var(--fg);color:var(--bg)" if ok else "background:var(--ac2)"};display:flex;align-items:center;justify-content:center">{ic("check",12,3) if ok else ""}</span>{t}</div>' for t, ok in [("Kilometerstand Dezember eingetragen", 1), ("4 Fahrten noch offen – fehlen in den Summen", 0)]) + '</div>'
                 f'<div style="position:absolute;left:12px;right:12px;bottom:96px">'
                 f'<div style="font-size:12px;color:var(--mute);margin-bottom:6px">Schätzung, keine Steuerberatung: Fahrtenbuch statt 1-%-Regel spart Ihnen hier rund 2.140 € zu versteuernden Vorteil im Jahr.</div>'
                 + sign(f'<div style="{ROW};justify-content:center;gap:8px;{HEAD};font-size:20px">{ic("share",22,2.6)}PDF fürs Finanzamt teilen</div>', "12px", "margin-bottom:8px")
                 + f'<div style="{BOX};padding:11px;text-align:center;font-weight:700;background:var(--card)">Tabelle (CSV) für die Steuerberatung</div></div>' + tab_own("doc"))

def bericht_pdf():
    lines = "".join(f'<div style="display:flex;gap:6px;font-size:8px;border-bottom:1px solid var(--line);padding:3px 0"><span>{d}</span><span style="flex:1">{r}</span><span>{k}</span></div>'
                    for d, r, k in [("12.12.", "Gauting–Augsburg Messe, Kundentermin", "62"), ("10.12.", "Manching privat", "9"), ("10.12.", "Ingolstadt Brandl, Abnahme", "81"), ("8.12.", "Arbeitsweg", "14")] * 3)
    return frame(sb() + f'<div style="padding:8px 16px">{title("Vorschau Dezember",26)}</div>'
                 f'<div style="margin:6px 28px;background:var(--card);border:1px solid var(--line);padding:16px;height:430px;overflow:hidden">'
                 f'<div style="{HEAD};font-size:16px">Fahrtenbuch VW Passat M-WB 2741</div><div style="font-size:9px;margin-bottom:8px">1.–31.12.2026 · Prüfsumme 7F3A 91C0</div>{lines}'
                 f'<div style="font-size:9px;margin-top:8px;font-weight:700">Änderungsprotokoll: 10.12. Zweck ergänzt (+3 Tage)</div></div>'
                 f'<div style="display:flex;gap:8px;margin:12px 16px"><span style="flex:1;{BOX};padding:11px;text-align:center;background:var(--ac);color:var(--onac);font-weight:700">PDF teilen</span><span style="flex:1;{BOX};padding:11px;text-align:center">CSV</span></div>' + tab_own("doc"))

def bericht_jahr():
    bars = ""
    for m, d, p in [("J", 60, 20), ("F", 70, 18), ("M", 80, 22), ("A", 66, 30), ("M", 74, 25), ("J", 58, 40), ("J", 40, 55), ("A", 30, 60), ("S", 78, 20), ("O", 72, 22), ("N", 84, 18), ("D", 70, 16)]:
        bars += (f'<div style="flex:1;display:flex;flex-direction:column;justify-content:flex-end;align-items:center;font-size:10px">'
                 f'<div style="width:14px;height:{p}px;background:var(--pv)"></div><div style="width:14px;height:{d}px;background:var(--ac)"></div>{m}</div>')
    return frame(sb() + f'<div style="padding:8px 16px">{title("Jahr 2026")}</div>'
                 f'<div style="display:flex;height:150px;margin:10px 16px;gap:4px;align-items:flex-end">{bars}</div>'
                 f'<div style="margin:10px 16px;{BOX};padding:14px;background:var(--card)"><div style="font-size:13px">Fahrtenbuch gegen 1-%-Regel</div>'
                 f'<div style="{HEAD};font-size:34px">2.140 € weniger</div><div style="font-size:12px;color:var(--mute)">zu versteuernder Vorteil (Schätzung, Listenpreis 48.900 €)</div></div>'
                 f'<div style="margin:10px 16px;{BOX};padding:12px;text-align:center;font-weight:700">Jahresbericht als PDF</div>' + tab_own("doc"))

def bericht_check():
    it = ""
    for t, ok in [("Alle Fahrten eingeordnet", 0), ("Keine Lücke im Tachostand", 0), ("Kilometerstand diesen Monat eingetragen", 1), ("Kette geprüft, Prüfsumme 7F3A 91C0", 1)]:
        it += (f'<div style="{ROW};gap:10px;padding:13px 16px;border-bottom:1px solid var(--line)"><span style="width:22px;height:22px;border:var(--bw) solid var(--line);'
               f'display:flex;align-items:center;justify-content:center;{"background:var(--ac);color:var(--onac)" if ok else ""}">{ic("check",16,3) if ok else ""}</span>{t}</div>')
    return frame(sb() + f'<div style="padding:8px 16px 12px">{title("Abgabe Dezember",28)}<div style="font-size:13px;color:var(--mute)">2 von 4 Punkten erledigt</div></div>{it}'
                 f'<div style="margin:18px 16px;{BOX};padding:13px;text-align:center;font-weight:700;background:var(--card)">Trotzdem PDF erstellen</div>' + tab_own("doc"))

# ================================================================ MEHR
def mehr_mf():
    def grp(t, rows):
        r = "".join(f'<div style="display:flex;justify-content:space-between;padding:12px 14px;border-bottom:1px solid var(--line)"><span>{x}</span><span style="color:var(--mute)">{y} ›</span></div>' for x, y in rows)
        return f'<div style="padding:14px 16px 4px;font-size:12px;color:var(--mute)">{t}</div><div style="background:var(--card);margin:0 16px;border-radius:12px;overflow:hidden">{r}</div>'
    return frame(sb() + '<div style="font:700 32px var(--font);padding:6px 16px">Einstellungen</div>'
                 + grp("KONTO", [("Konto", "name@firma.de"), ("Abonnement", "Pro")])
                 + grp("FAHRTEN", [("Fahrzeuge", "1"), ("Orte", "5"), ("Arbeitszeiten", "Mo–Fr"), ("Auto-Erfassung", "An")])
                 + grp("BERICHTE", [("Berichtsdetails", ""), ("Berichtszeiträume", "Monatlich")]) + tab_mf("gear"))

def mehr_p1():
    plate = (f'<div style="display:inline-flex;align-items:stretch;border:2px solid var(--line);border-radius:4px;background:var(--card);color:var(--fg);font:700 22px/1 var(--font-head)">'
             f'<span style="background:var(--ac);color:var(--onac);font:700 9px var(--font);padding:12px 4px 2px">D</span><span style="padding:5px 10px">M·WB 2741</span></div>')
    car = (f'<div style="margin:4px 12px 10px;{BOX};background:var(--card);padding:12px"><div style="{ROW};justify-content:space-between">'
           f'<div>{title("VW Passat Variant",22)}<div style="font-size:12px;color:var(--mute)">Dienstwagen · seit 1.1.2026 im Buch</div></div>'
           f'<span style="font-size:13px;text-decoration:underline">wechseln</span></div>'
           f'<div style="{ROW};justify-content:space-between;margin-top:10px">{plate}{roll("48.215",17)}</div></div>')
    def regel(t, v, on=True):
        return (f'<div style="{ROW};gap:10px;padding:9px 0;border-bottom:1px solid var(--line);font-size:15px"><span style="flex:1">{t} <b style="text-decoration:underline">{v}</b></span>'
                f'<span style="width:40px;height:22px;border:var(--bw) solid var(--line);background:{"var(--ac)" if on else "var(--card)"};position:relative;flex:none">'
                f'<span style="position:absolute;top:2px;{"right" if on else "left"}:2px;width:14px;height:14px;background:var(--fg)"></span></span></div>')
    rules = (f'<div style="margin:0 12px"><div style="{HEAD};font-size:16px;border-bottom:var(--bw) solid var(--line);padding-bottom:4px">So ordnet Wegbuch vor</div>'
             + regel("Fahrten werktags zwischen", "7 und 18 Uhr", True) + regel("Fahrten zu", "5 gespeicherten Orten", True)
             + regel("Erinnern, wenn eine Fahrt", "5 Tage offen ist", True) + regel("Fahrten erkennen", "automatisch", True) + '</div>')
    links = "".join(f'<span style="{BOX};padding:7px 9px;background:var(--card);white-space:nowrap">{t}</span>' for t in ["Sprache: Deutsch", "Sicherung", "Abo 44,99 €/Jahr", "Hilfe"])
    stamp = (f'<div style="margin:12px 12px 0;padding:10px 12px;border:var(--bw) dashed var(--line);border-radius:var(--radius);{ROW};gap:10px;font-size:13px">'
             f'{ic("lock",24,2.2)}<div><b>Bleibt auf diesem iPhone.</b> Kein Konto, keine Cloud. Sicherung nur, wenn Sie sie selbst exportieren.</div></div>')
    return frame(sb() + f'<div style="padding:4px 12px 8px">{title("Mehr",30)}</div>' + car + rules
                 + f'<div style="margin:12px 12px 0;display:flex;flex-wrap:wrap;gap:6px;font-size:13px">{links}</div>'
                 + stamp + tab_own("more"))

def mehr_schalter():
    sw = lambda on: (f'<span style="width:46px;height:26px;{BOX};position:relative;background:{"var(--ac)" if on else "var(--card)"}">'
                     f'<span style="position:absolute;top:2px;{"right" if on else "left"}:2px;width:18px;height:18px;background:var(--fg)"></span></span>')
    rows = "".join(f'<div style="{ROW};justify-content:space-between;padding:14px 16px;border-bottom:1px solid var(--line)"><span>{t}</span>{sw(o)}</div>'
                   for t, o in [("Automatisch erfassen", 1), ("Arbeitszeit ordnet ein", 1), ("Orte ordnen ein", 1), ("Frist-Erinnerung", 1), ("Tacho-Foto speichern", 0)])
    return frame(sb() + f'<div style="padding:8px 16px">{title("Schalter")}</div>{rows}'
                 f'<div style="padding:14px 16px;font-size:13px;color:var(--mute)">Fahrzeuge, Orte, Sprache und Abo: unten im Bereich „Verwalten“.</div>' + tab_own("more"))

def mehr_spalten():
    tiles = ""
    for t, v in [("Fahrzeug", "VW Passat"), ("Orte", "5"), ("Arbeitszeit", "7–18"), ("Sprache", "Deutsch"), ("Sicherung", "12.12."), ("Abo", "Jahr")]:
        tiles += f'<div style="{BOX};padding:12px;background:var(--card)"><div style="font-size:12px;color:var(--mute)">{t}</div><div style="{HEAD};font-size:20px">{v}</div></div>'
    return frame(sb() + f'<div style="padding:8px 16px 10px">{title("Mehr")}</div>'
                 f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin:0 16px">{tiles}</div>' + tab_own("more"))

def mehr_suche():
    rows = "".join(f'<div style="padding:12px 16px;border-bottom:1px solid var(--line)">{t}<div style="font-size:12px;color:var(--mute)">{s}</div></div>'
                   for t, s in [("Fahrzeuge", "VW Passat · M-WB 2741"), ("Orte", "Büro Pasing, Brandl, Messe Augsburg …"), ("Arbeitszeiten", "Mo–Fr 7–18 Uhr"),
                                ("Sprache", "Deutsch"), ("Datensicherung", "zuletzt 12.12.2026"), ("Datenschutz", "alles auf diesem iPhone")])
    return frame(sb() + f'<div style="padding:8px 16px">{title("Mehr")}</div>'
                 f'<div style="margin:6px 16px 10px;{BOX};padding:11px;background:var(--card);color:var(--mute)">{ic("search",18,2,"vertical-align:-4px")} Einstellung suchen</div>{rows}' + tab_own("more"))

# ================================================================ GESAMTBILD
def gesamt_mf():
    return frame(sb() + '<div style="display:flex;justify-content:space-between;padding:6px 16px;font-size:13px"><span>Auto-Erfassung an</span><span style="color:var(--ac)">Alle prüfen</span></div>'
                 '<div style="font:700 32px var(--font);padding:4px 16px 8px">Posteingang</div>'
                 + "".join(f'<div style="background:var(--card);margin:0 16px 10px;border-radius:12px;padding:12px 14px;box-shadow:0 1px 3px var(--line)">'
                           f'<div style="font-size:13px;color:var(--mute)">{d}</div><b>{a} → {b}</b><div style="display:flex;justify-content:space-between;font-size:14px"><span>{km} km</span><span style="color:var(--ac)">Prüfen ›</span></div></div>'
                           for d, t, a, b, km, *_ in TRIPS)
                 + tab_mf("in"))

def gesamt_p1():
    # Gesamtbild: Schild-Kopf, Leitpfosten, Buchzeilen, Dock mit eckigem „Neu“ – die ganze App auf einen Blick.
    h = eingang_p1().replace("Alle 4 wie vorgeschlagen bestätigen", "Alle 4 bestätigen")
    band = (f'<div style="margin:0 12px 6px;{ROW};justify-content:space-between;padding:6px 10px;background:var(--fg);color:var(--bg);font-size:13px">'
            f'<span>{ic("stop",14,3,"vertical-align:-2px")} Fahrt läuft seit 17:48 · 23 km</span><b>beenden</b></div>')
    j = h.index('<div style="font-size:13px;color:var(--mute);margin-bottom:6px;display:flex')
    h = h[:j] + h[h.index("</span></div>", j) + 13:]
    i = h.index('<div style="background:var(--ac);color:var(--onac)')
    return h[:i] + band + h[i:]

def gesamt_dunkel():
    rows = "".join(f'<div style="{ROW};justify-content:space-between;padding:12px 16px;border-bottom:1px solid var(--line)"><span><b>{b}</b><br><small style="color:var(--mute)">{d} · Frist {f}</small></span><span style="{HEAD};font-size:20px">{km}</span></div>'
                   for d, t, a, b, km, f, *_ in TRIPS)
    return frame(f'<div style="background:var(--fg);color:var(--bg);padding-bottom:18px">{sb()}<div style="padding:6px 16px">'
                 f'<div style="font-size:13px">offen</div><div style="{HEAD};font-size:72px;line-height:1">4</div><div style="font-size:14px">älteste Frist: morgen</div></div></div>{rows}' + tab_own("in"))

def gesamt_reiter():
    tabs = "".join(f'<div style="writing-mode:vertical-rl;transform:rotate(180deg);padding:14px 6px;{HEAD};font-size:14px;border-bottom:1px solid var(--line);{"background:var(--ac);color:var(--onac)" if i==0 else ""}">{t}</div>'
                   for i, t in enumerate(["Eingang", "Fahrten", "Bericht", "Mehr"]))
    rows = "".join(f'<div style="padding:12px 14px;border-bottom:1px solid var(--line)"><b>{b}</b><div style="font-size:12px;color:var(--mute)">{d} · {km} km · Frist {f}</div></div>'
                   for d, t, a, b, km, f, *_ in TRIPS)
    return frame(sb() + f'<div style="display:flex;height:780px"><div style="width:34px;border-right:var(--bw) solid var(--line)">{tabs}</div>'
                 f'<div style="flex:1"><div style="padding:6px 14px 10px">{title("Eingang")}</div>{rows}</div></div>')

def gesamt_kompakt():
    rows = "".join(f'<div style="display:grid;grid-template-columns:70px 1fr 40px;padding:7px 16px;border-bottom:1px solid var(--line);font-size:13px"><span>{d}</span><span>{b}</span><b>{km}</b></div>'
                   for d, t, a, b, km, *_ in TRIPS * 3)
    return frame(sb() + f'<div style="padding:4px 16px;{ROW};justify-content:space-between">{title("Wegbuch",24)}<span style="font-size:12px">4 offen</span></div>{rows}' + tab_own("in"))

# ---------------------------------------------------------------- Zusammenstellung
BILDSCHIRME = [
    ("Eingang (Start)", "eingang", [
        ("So macht es der Marktführer (Driversnote)", "marktfuehrer", eingang_mf,
         "Nachzeichnung: Schalter Auto-Erfassung oben links, „Alle prüfen“ oben rechts, große Karten mit Kartenausschnitt und zwei Knöpfen je Fahrt."),
        ("Fristen-Tafel mit Leitpfosten", "empfehlung", eingang_p1,
         "Statt Karten mit Knöpfen: ein Wegweiser-Kopf, der Monatsstreifen und eine dichte Liste, die nach Frist sortiert ist und deren Frist links groß steht; bestätigt wird mit einem breiten Knopf unten."),
        ("Wochenleiste", "", eingang_tage,
         "Statt einer langen Liste eine Sieben-Tage-Leiste; man tippt einen Tag an und sieht nur dessen Fahrten."),
        ("Eine Fahrt nach der anderen", "", eingang_stapel,
         "Statt aller Fahrten auf einmal: eine große Fahrt mit drei großen Zweck-Knöpfen, die nächste folgt automatisch."),
        ("Offene Zeilen wie im Papierbuch", "", eingang_zeilen,
         "Statt Karten eine Tabelle mit Frist, Ziel, km und Häkchen-Spalte zum Abhaken."),
    ]),
    ("Einordnen", "einordnen", [
        ("So macht es der Marktführer (Driversnote)", "marktfuehrer", einordnen_mf,
         "Nachzeichnung: großer Kartenausschnitt, darunter Umschalter Geschäftlich/Privat, Felder als Liste, Knopf „Bestätigen“ unten."),
        ("Wisch-Feld mit Pflichtangaben", "", einordnen_p1,
         "Statt Karte und Umschalter: große km-Zahl mit Tachoständen, Pflichtangaben als abgehakte Liste und drei Wisch-Felder (privat, dienstlich, Arbeitsweg) direkt am Daumen."),
        ("Drei Spuren", "", einordnen_spuren, "Statt Umschalter drei große Spuren übereinander; ein Tipp ordnet ein und springt weiter."),
        ("Fahrtbeleg-Formular", "", einordnen_formular, "Statt Karte ein nummerierter Beleg mit allen Feldern, die das Finanzamt verlangt."),
        ("Vorschlag mit Begründung", "empfehlung", einordnen_grund, "Statt leerer Auswahl ein fertiger Vorschlag samt Grund, bestätigt mit „Stimmt so“."),
    ]),
    ("Plus-Menü", "plus", [
        ("So macht es der Marktführer (Driversnote)", "marktfuehrer", plus_mf,
         "Nachzeichnung: rundes Plus in der Mitte öffnet ein schlichtes Aktionsblatt mit Textzeilen und „Abbrechen“."),
        ("Drei Tafeln mit Vorwissen", "empfehlung", plus_p1,
         "Statt nackter Textzeilen drei große Tafeln, die schon zeigen, was übernommen wird (Tachostand, letzte Ziele, nächste Fälligkeit)."),
        ("Fächer", "", plus_faecher, "Statt Liste drei runde Knöpfe im Bogen über dem Plus."),
        ("Großer Startknopf", "", plus_start, "„Fahrt starten“ als großer runder Knopf, die anderen beiden Wege klein darunter."),
        ("Häufige Ziele zuerst", "", plus_ziele, "Statt Auswahl der Art direkt die häufigsten Ziele; ein Tipp legt die Fahrt an."),
    ]),
    ("Fahrten", "fahrten", [
        ("So macht es der Marktführer (Driversnote)", "marktfuehrer", fahrten_mf,
         "Nachzeichnung: Titel, Umschalter Alle/Geschäftlich/Privat, Karten nach Tagen gruppiert mit km rechts."),
        ("Tacho-Kette mit Lücke", "empfehlung", fahrten_p1,
         "Statt Tageskarten eine lückenlose Kette nach Tachostand: Lücken und Änderungen stehen gelb und mit Verzug direkt in der Zeile."),
        ("Zeitstrahl", "", fahrten_zeit, "Statt Karten ein senkrechter Zeitstrahl mit Punkten je Fahrt."),
        ("Monatskalender", "", fahrten_kalender, "Statt Liste ein Kalender mit Kilometern je Tag."),
        ("Buchtabelle", "", fahrten_tabelle, "Statt Karten eine enge Tabelle wie im Papier-Fahrtenbuch."),
    ]),
    ("Bericht", "bericht", [
        ("So macht es der Marktführer (Driversnote)", "marktfuehrer", bericht_mf,
         "Nachzeichnung: Liste fertiger Berichte, Plus oben rechts öffnet ein Formular (Fahrzeug, Zeitraum, Fahrtart), dann Vorschau."),
        ("Monatsbogen mit Siegel", "empfehlung", bericht_p1,
         "Statt Formular mit Plus: Monat antippen, Aufteilung als Streckenband, Prüfsiegel und ein breiter Teilen-Knopf unten – 3 Tipps bis zum PDF."),
        ("Große PDF-Vorschau", "", bericht_pdf, "Die Seite selbst steht im Mittelpunkt, Teilen darunter."),
        ("Jahr und 1-%-Regel", "", bericht_jahr, "Jahresbalken und Ersparnis gegenüber der 1-%-Regel zuerst."),
        ("Abgabe-Checkliste", "", bericht_check, "Vor dem PDF eine Liste, was noch fehlt."),
    ]),
    ("Mehr", "mehr", [
        ("So macht es der Marktführer (Driversnote)", "marktfuehrer", mehr_mf,
         "Nachzeichnung: Einstellungsliste in Gruppen (Konto, Fahrten, Berichte), oben Konto mit E-Mail."),
        ("Fahrzeugschein oben", "empfehlung", mehr_p1,
         "Statt Einstellungsliste mit Konto: oben das Fahrzeug mit Kennzeichen und Kilometer-Rolle, darunter die Regeln als lesbare Sätze mit Schalter, Nebensachen als kleine Knöpfe und der Stempel „bleibt auf diesem iPhone“."),
        ("Schalterbrett", "", mehr_schalter, "Nur Schalter, Verwaltung weiter unten."),
        ("Zwei Spalten", "", mehr_spalten, "Einstellungen als Raster mit aktuellem Wert."),
        ("Mit Suche", "", mehr_suche, "Liste mit Suchfeld oben und Erklärzeile je Eintrag."),
    ]),
    ("Gesamtbild", "gesamt", [
        ("So macht es der Marktführer (Driversnote)", "marktfuehrer", gesamt_mf,
         "Nachzeichnung: helle Fläche, große Titel, Karten mit Schatten, rundes Plus in der Menüleiste."),
        ("Schilderwald – ruhig", "empfehlung", gesamt_p1,
         "Statt weißer Karten: Schilder-Kopf, Pfosten-Streifen, dichte Buchzeilen und eine kantige Menüleiste mit „Neu“ in der Mitte."),
        ("Dunkler Zählerkopf", "", gesamt_dunkel, "Große Zahl offener Fahrten im dunklen Kopf, darunter Liste."),
        ("Buchreiter seitlich", "", gesamt_reiter, "Reiter links wie bei einem Ordner statt Menüleiste unten."),
        ("Kompakt", "", gesamt_kompakt, "Sehr dicht, viele Fahrten auf einen Blick, kaum Schmuck."),
    ]),
]

def build():
    out = []
    for titel, key, vs in BILDSCHIRME:
        vv = []
        for i, (name, marke, fn, text) in enumerate(vs, 1):
            vv.append({"name": name, "text": text, "html": strip(fn(), {"eingang": "eg", "einordnen": "eo", "plus": "pl", "fahrten": "fa", "bericht": "be", "mehr": "me", "gesamt": "ge"}[key] + str(i)), "marke": marke, "key": f"{key}-{i}"})
        out.append({"titel": titel, "key": key, "varianten": vv})
    return out

if __name__ == "__main__":
    data = {"stile": STILE, "bildschirme": build()}
    for b in data["bildschirme"]:
        for v in b["varianten"]:
            n = len(v["html"].encode())
            print(f'{v["key"]:12s} {n:6d}{"  ZU GROSS" if n > 8300 else ""}')
    with open(os.path.join(HERE, "entwuerfe_roh.json"), "w") as f:
        json.dump(data, f, ensure_ascii=False, indent=1)


# ================================================================ Stufe 2: Bewertung, Dateien
W8 = dict(A=25, B=20, C=15, D=10, E=20, F=10)

CLAUDE = {  # eigene Bewertung (App-Chat), Reihenfolge der Varianten wie oben; A B C D E F
    "eingang":   ["343514", "545454", "344343", "354444", "334334"],
    "einordnen": ["343514", "545454", "553435", "245443", "555444"],
    "plus":      ["443515", "545444", "433332", "453333", "443344"],  # Nr. 2 nach Umbau (eigener Bildschirm mit Kilometer-Rolle)
    "fahrten":   ["342514", "445454", "343424", "223342", "434333"],
    "bericht":   ["243514", "545454", "435434", "243343", "355345"],
    "mehr":      ["443514", "445353", "343334", "433223", "444435"],
    "gesamt":    ["343514", "545454", "453434", "333142", "323334"],
}

ABSTAND = {  # Aufbau a–f je Bildschirm (Platz 1 gegen Marktführer)
    "eingang":   dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    "einordnen": dict(a="anders", b="anders", c="gleich", d="anders", e="anders", f="gleich"),
    "plus":      dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
    "fahrten":   dict(a="anders", b="anders", c="anders", d="gleich", e="anders", f="gleich"),
    "bericht":   dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
    "mehr":      dict(a="anders", b="anders", c="gleich", d="anders", e="anders", f="gleich"),
    "gesamt":    dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
}
SICHTBAR = {"Farbwelt": "anders (Vorbehalt: beide in der Blau-Familie; hier Autobahn-Dunkelblau mit Signalgelb und Schildrahmen statt hellem Blau auf Weiß)",
            "Schrift": "anders (schmale Versal-Titel Sofia Sans Extra Condensed statt Systemschrift)",
            "Formen": "anders (eckige Schildflächen mit Innenkante, Linien statt Schattenkarten)",
            "Symbole": "gleich (Menüleisten-Symbole bedeuten dasselbe und sehen ähnlich aus – vom Prüfer bemerkt)",
            "Startanordnung": "anders (Fristen-Tafel, Leitpfosten-Streifen, dichte Fristliste, breiter Knopf unten)",
            "Wortwahl": "anders (Eingang, Neu, Mehr, „Alle 4 bestätigen“, Frist statt Posteingang, Plus, Einstellungen, „Alle prüfen“)"}
MARKENZEICHEN = [
    "Fristen-Tafel: Der Eingang beginnt mit einem Wegweiser-Schild; offene Fahrten stehen darunter wie Ausfahrten, die verbleibende Frist groß links („morgen“, „3 Tage“), die dringendste gelb.",
    "Leitpfosten-Streifen: Jede Fahrt des Monats ist ein Leitpfosten (Höhe = km; voll = dienstlich, hell = privat, schraffiert = Arbeitsweg, Signalfarbe = noch offen) – das Monatsbild auf einen Blick.",
]

AUSSCHLUSS = {  # Sperrregeln vor der Punktwertung (SOLL 17:15/17:30/18:15)
    ("eingang", 4): "gesperrt: A im Mittel 3,5 (< 4), und „Alle bestätigen“ fehlt (Pflichtfunktion)",
    ("mehr", 5): "gesperrt: Aufbau nur 2/6 anders (Liste mit Pfeilen wie beim Marktführer, nur Suchfeld neu)",
    ("mehr", 4): "gesperrt: 2×2-Kachelraster mit Zahl und grauem Untertitel (verbotenes KI-Muster)",
}

def score(s6):
    d = dict(zip("ABCDEF", (int(c) for c in s6)))
    d["summe"] = round(sum(d[k] * W8[k] for k in W8) / 5, 1)  # 100 = alles 5
    return d

def stufe2(pruefer_path, mapping_path):
    raw = json.load(open(os.path.join(HERE, "entwuerfe_roh.json")))
    pr = json.load(open(pruefer_path)); mp = json.load(open(mapping_path))
    md = ["# Wegbuch – Bewertung der Entwürfe (Fassung 2, 14.12.2026)", "",
          "Regeln: SOLL.md Nachträge 15:40–18:15. Gewichte A25 B20 C15 D10 E20 F10; Summe auf 100 (alle Kriterien 5 = 100).",
          "Bewerter 1: App-Chat (Claude). Bewerter 2: unabhängiger Unter-Agent ohne Vorwissen (eigener `claude -p`-Lauf, sah nur Bilder mit",
          "gemischter Reihenfolge V1–V5, die Marktführer-Nachzeichnung beschriftet, nicht unsere Wahl). Gezählt wird der Mittelwert.",
          "Runde 1 des Prüfers: Stile „Zählwerk“, „Diagrammscheibe (Kapseln, Monospace)“ und „Prüfplakette“ als generisch/KI-typisch",
          "eingestuft → ersetzt durch „Kassenbuch“, „Diagrammscheibe“ (neu, einfarbig) und „Leitplanke“; außerdem Schild-Kopf nicht mehr auf",
          "jeder Seite (Schablonen-Gefahr), Fahrt-läuft-Band, Abgabe-Stand im Bericht, Grund des Vorschlags im Einordnen.",
          "Runde 2 (frischer Prüfer, alle 35 Varianten + 5 Stile). Danach geändert und in Runde 3/4 von je einem frischen Prüfer neu bewertet:",
          "Eingang 2 (größere Zeilenschrift), Plus 2 (eigener Bildschirm mit Kilometer-Rolle), Einordnen 5 (Pflichtangaben + Wischen ergänzt,",
          "neuer Platz 1 nach Mittelwert), Gesamtbild 2, Mehr 2 (Regeln als Sätze, weil Gegenprobe Runde 2 nur „eher klar andere App“).",
          "Offen gelegt: Die Claude-Punkte wurden nach Kenntnis der Prüfer-Runde 1 vergeben; einzelne Werte stimmen deshalb überein.",
          "Rohdaten: pruefer_runde1_roh.txt, pruefer_runde2.json, pruefer_runde3.json, pruefer_runde4.json, pruefer_gesamt.json (Zuordnung V→Nr.: pruefer_zuordnung.json).", ""]
    abstand = {}
    for b in raw["bildschirme"]:
        k = b["key"]; inv = {n: v for v, n in mp[k].items()}
        md += [f"## {b['titel']}", "", "| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel |", "|---|---|---|---|---|---|"]
        best = None
        for i, v in enumerate(b["varianten"], 1):
            c = score(CLAUDE[k][i - 1])
            p6 = "".join(str(pr["bewertung"][k][inv[i]][x]) for x in "ABCDEF")
            p = score(p6)
            mit = round((c["summe"] + p["summe"]) / 2, 1)
            v["bewertung"] = {"claude": c, "pruefer": p, "mittel": mit}
            v["bild_repo"] = f"Apps/Wegbuch/entwuerfe/bilder/{k}-{i}.jpg"
            amit = (c["A"] + p["A"]) / 2
            v["bewertung"]["sperre"] = ("Nachzeichnung, wird nie gebaut" if v["marke"] == "marktfuehrer" else
                                        AUSSCHLUSS.get((k, i), "" if amit >= 4 else f"gesperrt: A im Mittel {amit} (< 4)"))
            if v["marke"] != "marktfuehrer" and not v["bewertung"]["sperre"] and (best is None or mit > best[1]):
                best = (i, mit)
            md.append(f"| {i} | {v['name']} | {v['marke'] or '–'} | {' '.join(CLAUDE[k][i-1])} = {c['summe']} | {' '.join(p6)} = {p['summe']} | **{mit}**{' (' + v['bewertung']['sperre'] + ')' if v['bewertung']['sperre'] else ''} |")
        g = dict(pr["gegenprobe"][k])
        if isinstance(g.get("aufbau"), dict):  # Runde 3: Prüfer listet a–f
            g["aufbau_anders"] = f'{sum(1 for x in g["aufbau"].values() if x == "anders")}/6 ({", ".join(f"{p} {q}" for p, q in g["aufbau"].items())})'
            g["sichtbar_anders"] = f'{g["sichtbar_anders"]}/5 ohne Farbwelt'
        else:
            g["aufbau_anders"] = f'{g["aufbau_anders"]}/6'; g["sichtbar_anders"] = f'{g["sichtbar_anders"]}/6'
        ab = ABSTAND[k]; n_auf = sum(1 for x in ab.values() if x == "anders")
        n_sicht = sum(1 for x in SICHTBAR.values() if x.startswith("anders"))
        emp = next(i for i, v in enumerate(b["varianten"], 1) if v["marke"] == "empfehlung")
        abstand[k] = {"sichtbar": SICHTBAR, "sichtbar_anders": f"{n_sicht}/6", "aufbau": ab, "aufbau_anders": f"{n_auf}/6",
                      "gegenprobe": {"urteil": g["urteil"], "pruefer_sichtbar_anders": g["sichtbar_anders"],
                                     "pruefer_aufbau_anders": g["aufbau_anders"], "begruendung": g["begruendung"],
                                     "bild": f"Apps/Wegbuch/entwuerfe/bilder/{k}-grau-platz1-vs-marktfuehrer.jpg"},
                      "ki_look": pr["ki_look"]["urteil"],
                      "platz1": emp, "hoechstes_mittel": best[0],
                      "pruefer_beste": mp[k][pr["beste"][k]["variante"]], "pruefer_vorschlag": pr["beste"][k]["vorschlag"]}
        b["abstand"] = abstand[k]
        md += ["", f"Platz 1 (Empfehlung): Nr. {emp}. Höchstes Mittel ohne Marktführer und ohne gesperrte Varianten: Nr. {best[0]} ({best[1]}){' – stimmt überein' if best[0] == emp else ' – WEICHT AB'}. "
                   f"Beste laut Prüfer: Nr. {mp[k][pr['beste'][k]['variante']]}.",
               f"Abstand: sichtbar {n_sicht}/6 anders, Aufbau {n_auf}/6 anders (" + ", ".join(f"{x} {y}" for x, y in ab.items()) + ").",
               f"Gegenprobe (Graustufen, ohne Namen, Runde {g.get('runde', 2)}): **{g['urteil']}** (Prüfer zählt sichtbar {g['sichtbar_anders']}, Aufbau {g['aufbau_anders']}). {g['begruendung']}",
               f"Vorschlag des Prüfers: {pr['beste'][k]['vorschlag']}", ""]
        b.pop("key")
        for v in b["varianten"]:
            v.pop("key")
    md += ["## Kein KI-Look", "", f"Prüfer: **{pr['ki_look']['urteil']}**. Gesehene Muster: " + "; ".join(pr["ki_look"]["muster"]) + ".",
           pr["ki_look"]["begruendung"], "", "## Grundstile (Prüfer: generisch/KI-typisch?)", ""]
    ps = json.load(open(os.path.join(HERE, "pruefer_stile.json")))
    md.append(ps["hinweis"]); md.append("")
    for i, st in enumerate(raw["stile"], 1):
        L = ps[f"S{i}"]
        ok = sum(1 for r in L if not r["generisch"])
        urteil = f"{ok} von {len(L)} unabhängigen Prüfungen: eigenständig"
        md.append(f"- **{st['name']}**{' (Empfehlung)' if st['marke'] else ''}: {urteil}. " + " ".join(f"R{r['runde']}: {'generisch' if r['generisch'] else 'eigenständig'} – {r['satz']}" for r in L))
        st["text"] += f" Gegenprobe (Unter-Agent ohne Vorwissen): {urteil}" + ("; bestanden (Mehrheit)." if ok * 2 > len(L) else "; nicht eindeutig.")
        st["gegenprobe"] = L
    md += ["", "## Markenzeichen auf dem Start", ""] + [f"{i}. {m}" for i, m in enumerate(MARKENZEICHEN, 1)]
    raw["abstand"] = {**abstand, "markenzeichen": MARKENZEICHEN}
    raw["regel"] = "SOLL.md Nachträge 14.12.2026 15:40–18:15; Gewichte A25 B20 C15 D10 E20 F10; Summe 100 = alles 5"
    json.dump(raw, open(os.path.join(HERE, "entwuerfe.json"), "w"), ensure_ascii=False, indent=1)
    open(os.path.join(HERE, "bewertung.md"), "w").write("\n".join(md) + "\n")
    index(raw)

def index(d):
    css = "".join(f".s{i}{{" + ";".join(f"{k}:{v}" for k, v in st["vars"].items()) + "}" for i, st in enumerate(d["stile"]))
    fonts_ = "".join(st["fonts"] for st in d["stile"])
    emp = next(i for i, st in enumerate(d["stile"]) if st["marke"])
    knoepfe = "".join(f'<button onclick="setz({i})" id="k{i}">{st["name"]}{" ★" if st["marke"] else ""}</button>' for i, st in enumerate(d["stile"]))
    texte = "".join(f'<p class="st" id="t{i}"><b>{st["name"]}</b> – <i>{st["inspiration"]}</i><br>{st["text"]}</p>' for i, st in enumerate(d["stile"]))
    secs = ""
    for b in d["bildschirme"]:
        cards = ""
        for v in b["varianten"]:
            m = {"marktfuehrer": '<span class="m mf">So macht es der Marktführer (Driversnote)</span>',
                 "empfehlung": '<span class="m em">Platz 1 · Empfehlung</span>'}.get(v["marke"], "")
            bw = v["bewertung"]
            cards += (f'<figure><div class="mk">{m}</div><div class="ph"><div class="sc">{v["html"]}</div></div><figcaption><b>{v["name"]}</b><br>{v["text"]}'
                      f'<br><small>Claude {bw["claude"]["summe"]} · Prüfer {bw["pruefer"]["summe"]} · <b>Mittel {bw["mittel"]}</b></small></figcaption></figure>')
        a = b["abstand"]
        secs += (f'<section><h2>{b["titel"]}</h2><p class="ab">Abstand Platz 1 zum Marktführer: sichtbar {a["sichtbar_anders"]}, Aufbau {a["aufbau_anders"]} · '
                 f'Gegenprobe: {a["gegenprobe"]["urteil"]}</p><div class="row">{cards}</div></section>')
    mz = "".join(f"<li>{m}</li>" for m in d["abstand"]["markenzeichen"])
    html = f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Wegbuch Entwürfe</title>{fonts_}<style>{css}
body{{margin:0;font:15px/1.45 system-ui,sans-serif;background:#e9e9e9;color:#111}}header{{position:sticky;top:0;z-index:5;background:#111;color:#fff;padding:10px 16px}}
header button{{margin:4px 6px 0 0;padding:6px 10px;border:1px solid #fff;background:none;color:#fff;cursor:pointer}}header button.on{{background:#fff;color:#111}}
main{{padding:0 16px 40px}}.st{{display:none;max-width:900px}}.st.on{{display:block}}.row{{display:flex;gap:16px;overflow-x:auto;padding-bottom:10px}}
figure{{margin:0;width:200px;flex:none}}.ph{{width:195px;height:422px;overflow:hidden;border:1px solid #999;background:#fff}}.sc{{transform:scale(.5);transform-origin:0 0;width:390px}}
figcaption{{font-size:12px;margin-top:6px}}.m{{display:inline-block;font-size:11px;font-weight:700;padding:2px 6px;margin-bottom:4px}}.mf{{background:#555;color:#fff}}.em{{background:#111;color:#ff0}}
.ab{{font-size:13px;color:#444}}.mk{{height:40px}}</style></head><body class="s{emp}"><header><b>Wegbuch – Entwürfe Fassung 2</b> · Grundstil wählen:<br>{knoepfe}</header>
<main>{texte}<h3>Markenzeichen auf dem Start</h3><ol>{mz}</ol>{secs}<p>Bewertung: bewertung.md · Daten: entwuerfe.json · Bilder: bilder/</p></main>
<script>function setz(i){{document.body.className="s"+i;document.querySelectorAll("header button").forEach((b,j)=>b.classList.toggle("on",j==i));
document.querySelectorAll(".st").forEach((t,j)=>t.classList.toggle("on",j==i))}}setz({emp})</script></body></html>'''
    open(os.path.join(HERE, "index.html"), "w").write(html)

if __name__ == "__main__" and len(__import__("sys").argv) > 2:
    stufe2(__import__("sys").argv[1], __import__("sys").argv[2])
