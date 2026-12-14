# -*- coding: utf-8 -*-
"""Monatsrest – Bildschirm-Entwürfe (Regeln koordination/SOLL.md, Nachträge 14.12.2026 15:40–18:35).

Erzeugt: entwuerfe.json (5 Grundstile, 7 Bildschirme × 5 Varianten, Bewertung, Abstand) und index.html (Stilwahl).
Alle Farben, Schriften, Radien und Linien nur über CSS-Variablen; kein Script im Bildschirm-HTML.
Aufruf: python3 gen.py   danach: node render.js   (Bilder nach bilder/)
"""
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))

# =================================================================== Beispieldaten (eine Geschichte für alle Bildschirme)
EINKOMMEN = 2340.00
FIX = [  # Name, Betrag/Monat, Tag, Rhythmus, Hinweis
    ("Miete", 780.00, 1, "monatlich", "Wohnung Lindenstraße"),
    ("Deutschlandticket", 58.00, 1, "monatlich", "kündbar zum Monatsende"),
    ("Internet", 34.99, 3, "monatlich", "Laufzeit bis 06/2027"),
    ("Strom", 64.00, 15, "monatlich", "Abschlag, Jahresabrechnung im Mai"),
    ("Streaming", 12.99, 18, "monatlich", "monatlich kündbar"),
    ("Handyvertrag", 15.00, 20, "monatlich", "kündigen bis 20.01.2027"),
    ("Haftpflicht", 6.20, 1, "jährlich 74,40 € am 1. März", "monatlich zurückgelegt"),
]
FIXSUM = round(sum(f[1] for f in FIX), 2)            # 971,18
FREI = round(EINKOMMEN - FIXSUM, 2)                  # 1.368,82 für den Alltag
TAGE = 31
HEUTE = 14
TAG_AUSG = [12.40, 61.80, 0, 23.15, 88.60, 41.20, 9.90, 0, 54.30, 18.75, 142.45, 33.10, 27.85, 18.40]
AUSG = round(sum(TAG_AUSG), 2)                       # 531,90
REST = round(FREI - AUSG, 2)                         # 836,92
RESTTAGE = TAGE - HEUTE + 1                          # 18
PROTAG = round(REST / RESTTAGE, 2)                   # 46,50
PLAN = round(FREI / TAGE, 2)                         # 44,16
WT = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]
def wtag(d):  # 1.12.2026 ist ein Dienstag
    return WT[(d) % 7]
TOEPFE = [  # Name, Topf, ausgegeben, November
    ("Lebensmittel", 420, 268.35, 402.10),
    ("Ausgehen", 120, 96.50, 131.00),
    ("Haushalt", 150, 112.80, 64.30),
    ("Drogerie", 50, 31.20, 47.85),
    ("Kleidung", 80, 0.00, 59.90),
]
TOPFSUM = sum(t[1] for t in TOEPFE)
BUCH = [  # Tag, Geschäft, Topf, Betrag, Quelle
    (14, "Bäckerei Kranz", "Lebensmittel", 4.60, "getippt"),
    (14, "Markt am Eck", "Lebensmittel", 13.80, "Bon"),
    (13, "Drogerie Lindner", "Drogerie", 11.35, "Bon"),
    (13, "Markt am Eck", "Lebensmittel", 16.50, "Bon"),
    (12, "Apotheke am Markt", "ohne Topf", 8.95, "getippt"),
    (12, "Wochenmarkt", "Lebensmittel", 24.15, "getippt"),
    (11, "Möbelhaus Brandt", "Haushalt", 89.00, "Bon"),
    (11, "Markt am Eck", "Lebensmittel", 53.45, "Bon"),
    (10, "Café Ufer", "Ausgehen", 18.75, "getippt"),
]
BON = [("Vollmilch 1,5 %", 1.19, "L"), ("Bio-Eier 10 St.", 3.49, "L"), ("Bananen 1,24 kg", 2.10, "L"),
       ("Spülmittel", 1.95, "H"), ("Roggenbrot", 2.79, "L"), ("Kaffee gemahlen", 2.28, "L")]
BONSUM = round(sum(b[1] for b in BON), 2)            # 13,80


def eur(v, cur=True, sign=False):
    s = f"{abs(v):,.2f}".replace(",", "X").replace(".", ",").replace("X", ".")
    if sign:
        s = ("−" if v < 0 else "+") + s
    return s + (" €" if cur else "")


# =================================================================== Grundstile
def fonts(q):
    return f'<link href="https://fonts.googleapis.com/css2?{q}&display=swap" rel="stylesheet">'

def V(bg, card, ink, sub, line, hair, ac, onac, ac2, warn, ok, tint, radius, rule, font, head, num, hw, tt, ls, sep, big):
    return {"--bg": bg, "--card": card, "--ink": ink, "--sub": sub, "--line": line, "--hair": hair, "--ac": ac,
            "--onac": onac, "--ac2": ac2, "--warn": warn, "--ok": ok, "--tint": tint, "--radius": radius, "--rule": rule,
            "--font": font, "--font-head": head, "--font-num": num, "--hw": hw, "--tt": tt, "--ls": ls, "--sep": sep, "--font-big": big}

STILE = [
    {
        "name": "Überweisungsträger",
        "inspiration": "Der rot-orange gedruckte SEPA-Überweisungsträger aus der Bankfiliale: Kästchen je Ziffer, feine Formularlinien, "
                       "kleine Feldbeschriftungen in Großbuchstaben, schwarze Kugelschreiber-Einträge.",
        "text": "Übernommen vom Formular: Formular-Rotorange nur als Linie und Kästchen, Beträge Ziffer für Ziffer in Kästchen, winzige "
                "Feldnamen über jedem Wert, reines Weiß als Papier. Bewusst eigen: keine Bank-Logos, keine IBAN-Felder, Geologica "
                "(breit, kräftig) für Titel, Reddit Sans als Grundschrift, Reddit Mono für alle Beträge; 0-px-Ecken, keine Schatten. "
                "Warum passend: Geld eintragen ohne Bank – das Formular ist das bekannteste Zeichen für „ich trage selbst ein“. "
                "Hoher Kontrast (Schwarz auf Weiß, Orange nur als Rahmen) bleibt im Supermarkt-Licht lesbar. Gegenteil des "
                "Marktführers (Petrol/Dunkelblau, runde weiße Karten, Logos im Kreis).",
        "vars": V("#FFFFFF", "#FFF3EC", "#161514", "#6A625D", "#E0521F", "#F3C2AC", "#E0521F", "#FFFFFF", "#161514",
                  "#161514", "#1F7A4D", "#FFF3EC", "0px", "1.5px", "'Reddit Sans', sans-serif", "'Geologica', sans-serif",
                  "'Reddit Mono', monospace", "800", "none", "-.01em", "solid", "'Geologica', sans-serif"),
        "fonts": fonts("family=Geologica:wght@500;700;800&family=Reddit+Sans:wght@400;500;600;700&family=Reddit+Mono:wght@500;600;700"),
        "marke": "empfehlung",
    },
    {
        "name": "Thermobon",
        "inspiration": "Kassenbon auf Thermopapier an der Supermarktkasse, abgehakt mit blauem Kugelschreiber.",
        "text": "Übernommen vom Bon: weiße Papierstreifen auf grauer Ladentheke, gestrichelte Trennlinien, alles in Festbreitenschrift, "
                "Summen in Großbuchstaben. Bewusst eigen: Kuli-Blauviolett als einzige Farbe (Haken, Markierungen, Knöpfe), "
                "Geist Mono für Titel und Fragment Mono für Text – keine Kassen-Pixelschrift. Warum passend: Der Bon ist der "
                "Rohstoff der App; wer Bons sammelt, erkennt sein Material sofort. Unterschied zu „Kassenbon“ (Zutatenklar) und "
                "„Bonschiene“ (Rezeptheft): andere Farbe (Kuli-Blau statt Magenta/Bonrot), andere Schriften, graue Theke statt Edelstahl.",
        "vars": V("#D9DCE1", "#FFFFFF", "#1C1C1E", "#66666C", "#1C1C1E", "#B9BDC4", "#3B30D9", "#FFFFFF", "#1C1C1E",
                  "#D21F3C", "#2A7D4F", "#EEF0F3", "0px", "1px", "'Fragment Mono', monospace", "'Geist Mono', monospace",
                  "'Geist Mono', monospace", "700", "uppercase", ".02em", "dashed", "'Geist Mono', monospace"),
        "fonts": fonts("family=Geist+Mono:wght@500;700;800&family=Fragment+Mono"),
        "marke": "",
    },
    {
        "name": "Einmachglas",
        "inspiration": "Vorratsregal mit Einmachgläsern: jeder Topf ein Glas mit Deckel und handbeschriftetem Etikett, Pflaumenmus und Aprikose.",
        "text": "Übernommen vom Vorratsregal: Gläser mit Füllstand als Bild für Töpfe, kräftiger Deckelrand, runde Glasböden, "
                "Etiketten. Bewusst eigen: Fliederweiß statt Creme, Pflaume und Aprikose statt Grün/Rost, Shrikhand (fette, "
                "schwungvolle Plakatschrift) nur für Titel, Plus Jakarta Sans für Text und Zahlen; 2-px-Umrisse, keine Schatten. "
                "Warum passend: „Töpfe“ werden wörtlich – man sieht, wie viel noch im Glas ist. Freundlich für Paare und Familien.",
        "vars": V("#EDEBF2", "#FFFFFF", "#2A1630", "#76657B", "#2A1630", "#D3C9D9", "#8E1F5C", "#FFFFFF", "#F2A33A",
                  "#D2432A", "#4F7A2B", "#F6E3EC", "18px", "2px", "'Plus Jakarta Sans', sans-serif", "'Shrikhand', serif",
                  "'Plus Jakarta Sans', sans-serif", "400", "none", "0", "solid", "'Plus Jakarta Sans', sans-serif"),
        "fonts": fonts("family=Shrikhand&family=Plus+Jakarta+Sans:wght@400;500;600;700;800"),
        "marke": "",
    },
    {
        "name": "Endlospapier",
        "inspiration": "Kontoauszug vom Nadeldrucker auf grün gestreiftem Endlospapier mit Lochrand (Büro der 80er).",
        "text": "Übernommen vom Endlospapier: abwechselnd grün hinterlegte Zeilen, Spalten mit rechtsbündigen Beträgen, gepunktete "
                "Linien, schmale Großbuchstaben-Titel. Bewusst eigen: Lochrand nur als feine Punktreihe, Oswald für Titel, Roboto "
                "Condensed für Text, Inconsolata für Beträge; Grün nur als Zeilenfläche und für „im Plan“. Warum passend: "
                "Ein Haushaltsbuch ist eine Liste von Zeilen – dichter Überblick für Menschen, die gern genau nachrechnen.",
        "vars": V("#FFFFFF", "#E4F1E6", "#17241C", "#55665B", "#17241C", "#BCD8C3", "#157347", "#FFFFFF", "#17241C",
                  "#C0392B", "#157347", "#E4F1E6", "0px", "1px", "'Roboto Condensed', sans-serif", "'Oswald', sans-serif",
                  "'Inconsolata', monospace", "600", "uppercase", ".04em", "dotted", "'Oswald', sans-serif"),
        "fonts": fonts("family=Oswald:wght@500;600&family=Roboto+Condensed:wght@400;500;600;700&family=Inconsolata:wght@500;600;700"),
        "marke": "",
    },
    {
        "name": "Wechselgeld",
        "inspiration": "Geöffnete Kassenschublade am Abend: dunkle Fächer, goldene 10-/20-/50-Cent-Münzen, kupferne Cent-Stücke.",
        "text": "Übernommen von der Kasse: dunkle Fächer mit hellen Kanten, Münzgold als Signal, Kupfer als zweite Farbe, "
                "runde Münzformen nur für Beträge. Bewusst eigen: Bebas Neue für große Zahlen und Titel, DM Sans für Text, "
                "Fächer statt Karten (1,5-px-Kanten, kein Leuchten). Warum passend: Dunkel für den Kassensturz am Abend, "
                "große goldene Zahlen bleiben auch bei wenig Licht lesbar.",
        "vars": V("#15171B", "#20232A", "#F2EFE6", "#A4A39B", "#F2EFE6", "#3A3E47", "#E8B84A", "#15171B", "#C9774A",
                  "#FF6B5B", "#8FD19E", "#2A2820", "14px", "1.5px", "'DM Sans', sans-serif", "'Bebas Neue', sans-serif",
                  "'Bebas Neue', sans-serif", "400", "uppercase", ".03em", "solid", "'Bebas Neue', sans-serif"),
        "fonts": fonts("family=Bebas+Neue&family=DM+Sans:opsz,wght@9..40,400;9..40,500;9..40,700;9..40,800"),
        "marke": "",
    },
]

# =================================================================== Bausteine
P = {
    "monat": "M4 20V11M8 20V6M12 20V14M16 20V9M20 20V16",
    "buch": "M4 6h2M9 6h11M4 12h2M9 12h11M4 18h2M9 18h11",
    "topf": "M7 3h10M8 3v3L6 9v11h12V9l-2-3V3M6 14h12",
    "fix": "M4 5h16v15H4zM4 9h16M8 2v4M16 2v4M8.5 14.5l2.5 2.5 4.5-5",
    "plus": "M12 4v16M4 12h16",
    "pers": "M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21c1-4 4-6 8-6s7 2 8 6",
    "cam": "M3 8h4l2-3h6l2 3h4v12H3zM12 17a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7z",
    "search": "M10.5 17a6.5 6.5 0 1 0 0-13 6.5 6.5 0 0 0 0 13zM20 20l-4.8-4.8",
    "chev": "M9 6l6 6-6 6",
    "left": "M15 6l-6 6 6 6",
    "x": "M6 6l12 12M18 6 6 18",
    "check": "M5 12.5l4.5 4.5L19 7",
    "back": "M21 6H9l-6 6 6 6h12zM12 9l6 6M18 9l-6 6",
    "home": "M4 11l8-7 8 7v9H4z",
    "doc": "M6 3h9l4 4v14H6zM14 3v5h5M9 13h6M9 17h6",
    "pie": "M12 3v9h9A9 9 0 1 1 12 3zM15 3.5A8 8 0 0 1 20.5 9H15z",
    "shield": "M12 3l8 3v6c0 5-4 8-8 9-4-1-8-4-8-9V6z",
    "dots": "M5 12h.01M12 12h.01M19 12h.01",
    "bell": "M6 16V11a6 6 0 0 1 12 0v5l2 2H4zM10 21h4",
    "filter": "M4 6h16M7 12h10M10 18h4",
    "pen": "M4 20h4L19 9l-4-4L4 16z",
    "up": "M12 19V5M6 11l6-6 6 6",
    "lock": "M6 11h12v9H6zM9 11V8a3 3 0 0 1 6 0v3",
    "share": "M12 3v12M7 8l5-5 5 5M5 13v7h14v-7",
    "card": "M3 6h18v12H3zM3 10h18",
    "bon": "M6 3h12v18l-2-1.5L14 21l-2-1.5L10 21l-2-1.5L6 21zM9 8h6M9 12h6M9 16h3",
}

def ic(n, s=20, w=1.8, st=""):
    return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" stroke-width="{w}"{(" style=" + chr(34) + st + chr(34)) if st else ""}><path d="{P[n]}"/></svg>'

BASE = (".§{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);"
        "font:15px/1.35 var(--font);box-sizing:border-box;text-align:left}"
        ".§ *{box-sizing:border-box;margin:0}"
        ".§ svg{fill:none;stroke:currentColor;stroke-linecap:square;flex:none;display:block}"
        ".§ .h{font-family:var(--font-head);font-weight:var(--hw);text-transform:var(--tt);letter-spacing:var(--ls);line-height:1.05}"
        ".§ .n{font-family:var(--font-num);font-variant-numeric:tabular-nums;white-space:nowrap}"
        ".§ .s{color:var(--sub)}"
        ".§ .l{font-size:10.5px;font-weight:600;text-transform:uppercase;letter-spacing:.1em;color:var(--sub)}"
        ".§ .r{display:flex;align-items:center}"
        ".§ .sp{justify-content:space-between}"
        ".§ .bx{border:var(--rule) var(--sep) var(--line);border-radius:var(--radius)}"
        ".§ .hr{border-bottom:1px var(--sep) var(--hair)}"
        ".§ .ac{background:var(--ac);color:var(--onac)}"
        ".§ .sb{display:flex;justify-content:space-between;align-items:center;padding:14px 26px 6px;font:600 14px var(--font)}"
        ".§ .tb{position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:var(--rule) solid var(--line);"
        "display:flex;padding:0 6px}"
        ".§ .tb>div{flex:1;font-size:10.5px;color:var(--sub);display:flex;flex-direction:column;align-items:center;gap:4px;padding-top:9px}"
        ".§ .tb .on{color:var(--ink);font-weight:700;box-shadow:inset 0 3px 0 var(--ac)}"
        ".§ .pd{padding-left:16px;padding-right:16px}"
        ".§ .big{font-family:var(--font-big);font-variant-numeric:tabular-nums;white-space:nowrap;letter-spacing:-.03em;line-height:1}"
        ".§ .g7{display:grid;grid-template-columns:repeat(7,1fr)}")


def sb():
    return ('<div class="sb"><span>9:41</span><svg width="46" height="12" viewBox="0 0 46 12" stroke-width="2"><path d="M2 11V8M6 11V6M10 11V4M14 11V1"/>'
            '<path d="M21 1.5h19v9H21zM42.5 4.5v3" stroke-width="1"/><path d="M23 6h12" stroke-width="5"/></svg></div>')

def tab(act):
    items = [("monat", "Monat"), ("buch", "Buchungen"), None, ("topf", "Töpfe"), ("fix", "Fix")]
    o = ""
    for it in items:
        if it is None:
            o += ('<div style="padding-top:7px"><span class="ac" style="width:54px;height:40px;border-radius:var(--radius);display:flex;'
                  f'align-items:center;justify-content:center">{ic("plus", 24, 2.4)}</span></div>')
            continue
        o += f'<div class="{"on" if it[0] == act else ""}">{ic(it[0], 23)}<span>{it[1]}</span></div>'
    return f'<div class="tb">{o}</div>'

def tab_mf(act="home"):
    items = [("home", "Übersicht"), ("doc", "Verträge"), ("pie", "Analysen"), ("shield", "Versicherungen"), ("dots", "Mehr")]
    o = ""
    for k, t in items:
        c = "var(--ac)" if k == act else "var(--sub)"
        o += f'<div style="color:{c}">{ic(k, 23)}<span>{t}</span></div>'
    return f'<div class="tb" style="border-top:1px solid var(--hair);background:var(--card)">{o}</div>'

MFCSS = (".§{background:color-mix(in srgb,var(--ink) 5%,var(--bg))}.§ .k{background:var(--bg);border-radius:calc(var(--radius) + 14px);box-shadow:0 2px 12px color-mix(in srgb,var(--ink) 9%,transparent);"
         "padding:14px 16px;margin:0 16px 12px}"
         ".§ .o{width:36px;height:36px;border-radius:50%;background:var(--tint);color:var(--ac);display:flex;align-items:center;"
         "justify-content:center;font-weight:700;font-size:13px;flex:none}"
         ".§ .t{font-size:13px;color:var(--sub)}")

def logo(txt):
    return f'<span class="o">{txt}</span>'

def digits(s, w=30, h=40, fs=24):
    """Betrag in Kästchen: jede Ziffer eigenes Feld (Formular). '_' = leeres Feld."""
    o = "".join("<i>,</i>" if ch in ",." else ("<b class=o></b>" if ch == "_" else f"<b>{ch}</b>") for ch in s)
    return f'<span class="dg" style="--w:{w}px;--hh:{h}px;--fs:{fs}px">{o}</span>'

def strip(h=64, w=10, gap=1.5, labels=True):
    """Tagesstreifen: eine Säule je Tag; Fläche = ausgegeben im Verhältnis zum Tagesplan (gestrichelt).
    Über dem Plan: Warnfarbe. Zukunft schraffiert, Strich = was pro Tag noch geht."""
    mid = h / 2
    o = ""
    for d in range(1, TAGE + 1):
        if d <= HEUTE:
            v = TAG_AUSG[d - 1]
            hh = min(v / PLAN * mid, h - 2)
            o += f'<span class="d{" t" if d == HEUTE else ""}"><i{" class=w" if v > PLAN else ""} style="height:{hh:.0f}px"></i></span>'
        else:
            o += '<span class="d z"><i></i></span>'
    plan = f'<i style="position:absolute;left:-4px;right:-4px;bottom:{mid:.0f}px;border-top:1px dashed var(--ink)"></i>'
    lab = ""
    if labels:
        step = w + gap
        for d in (1, 7, 14, 21, 28, 31):
            fw = "700" if d == HEUTE else "400"
            lab += f'<b style="left:{(d - 1) * step - 3:.0f}px;font-weight:{fw}">{d}</b>'
        lab = f'<div class="sl">{lab}</div>'
    return f'<div style="position:relative;display:flex;gap:{gap}px;--w:{w}px;--hh:{h}px;--fz:{PROTAG / PLAN * mid:.0f}px">{o}{plan}</div>{lab}'

STRIPCSS = (
        ".§ .d{position:relative;flex:none;width:var(--w);height:var(--hh);background:var(--tint)}"
        ".§ .d i{position:absolute;left:0;right:0;bottom:0;background:var(--ac)}"
        ".§ .d i.w{background:var(--warn)}"
        ".§ .d.z{background:repeating-linear-gradient(135deg,var(--hair) 0 1px,transparent 1px 4px)}"
        ".§ .d.z i{background:none;border-top:2px solid var(--ink);opacity:.3;height:var(--fz)}"
        ".§ .d.t{outline:2px solid var(--ink);outline-offset:1px}"
        ".§ .sl{position:relative;height:14px;margin-top:5px}.§ .sl b{position:absolute;font:10.5px var(--font-num)}")
DGCSS = (
        ".§ .dg{display:flex;gap:3px;align-items:center}.§ .dg>b{display:flex;align-items:center;justify-content:center;font-family:var(--font-num);font-weight:600;"
        "background:var(--bg);width:var(--w);height:var(--hh);font-size:var(--fs);border:var(--rule) var(--sep) var(--line);border-radius:var(--radius)}"
        ".§ .dg>b.o{border-color:var(--hair)}.§ .dg>i{font:600 var(--fs) var(--font-num);font-style:normal;width:9px;text-align:center;align-self:flex-end}")

def screen(uid, inner, css=""):
    if '<span class="d"' in inner or '<span class="d ' in inner:
        css += STRIPCSS
    if 'class="dg"' in inner:
        css += DGCSS
    st = (BASE + css).replace("§", uid)
    return f'<div class="{uid}"><style>{st}</style>{inner}</div>'


# =================================================================== Bildschirm 1: Monat (Start)
def monat_mf(u):
    bars = ""
    for t in TOEPFE[:3]:
        p = t[2] / t[1] * 100
        bars += (f'<div style="margin-top:10px"><div class="r sp" style="font-size:14px"><span>{t[0]}</span>'
                 f'<span class="t">{eur(t[2], False)} / {t[1]} €</span></div><div style="height:6px;border-radius:3px;background:var(--tint);margin-top:5px">'
                 f'<div style="width:{p:.0f}%;height:6px;border-radius:3px;background:var(--ac)"></div></div></div>')
    ums = ""
    for b in BUCH[:3]:
        ums += (f'<div class="r" style="gap:10px;padding:7px 0">{logo(b[1][0])}<div style="flex:1"><div style="font-size:14px">{b[1]}</div>'
                f'<div class="t">{b[2]}</div></div><span class="n" style="font-size:14px">{eur(-b[3], sign=True)}</span></div>')
    i = (sb() + '<div class="r sp pd" style="padding-top:6px;padding-bottom:12px"><span style="font-size:30px;font-weight:700">Übersicht</span>'
         f'{ic("bell", 22)}</div>'
         f'<div class="k"><div class="t">Gesamtsaldo</div><div class="n" style="font-size:32px;font-weight:700">{eur(1784.12)}</div>'
         f'<div class="r" style="gap:10px;margin-top:10px">{logo("G")}<span style="flex:1">Girokonto</span><span class="n">{eur(1712.40)}</span></div>'
         f'<div class="r" style="gap:10px;margin-top:8px">{logo("B")}<span style="flex:1">Bargeld</span><span class="n">{eur(71.72)}</span></div></div>'
         '<div class="k"><div class="r sp"><b>Prognose Monatsende</b><span class="t">Plus</span></div>'
         '<svg width="326" height="70" viewBox="0 0 326 70" stroke-width="2.5" style="color:var(--ac);margin-top:8px">'
         '<path d="M0 12 L60 18 L110 22 L150 40 L200 44 L250 52 L326 58"/><path d="M150 40 L326 58" stroke-dasharray="4 4" style="opacity:.4"/></svg>'
         f'<div class="r sp"><span class="t">Voraussichtlich am 31.12.</span><b class="n">{eur(836.92)}</b></div></div>'
         f'<div class="k"><b>Budgets</b>{bars}</div>'
         f'<div class="k"><b>Letzte Umsätze</b>{ums}</div>' + tab_mf())
    return screen(u, i, MFCSS)

def monat_p1(u):
    fx = ""
    for f in [x for x in FIX if x[2] > HEUTE]:
        fx += f'<div class="fx"><b class="n">{f[2]}.</b><b>{f[0]}</b><span class="n s">{eur(f[1])}</span></div>'
    heute = ""
    for b in BUCH[:2]:
        heute += f'<div class="r hr hu"><b>{b[1]}</b><span class="s">{b[2]} · {b[4]}</span><span class="n">{eur(-b[3], sign=True)}</span></div>'
    pt = f"{PROTAG:.2f}".replace(".", ",")
    i = (sb() + '<div class="r sp pd" style="padding-top:4px"><div><div class="h" style="font-size:24px">Dezember</div>'
         f'<div class="s" style="font-size:13px">Tag {HEUTE} von {TAGE} · Monat ab 1.</div></div>'
         f'<span class="bx r" style="width:40px;height:40px;justify-content:center">{ic("pers", 22)}</span></div>'
         '<div class="pd" style="margin-top:18px"><div class="l">Monatsrest</div>'
         f'<div class="big" style="font-size:70px;font-weight:800;margin-top:2px">{eur(REST, False)}<span style="font-size:32px;margin-left:8px">€</span></div>'
         f'<div class="r" style="gap:12px;margin-top:10px"><span style="font-size:15px;font-weight:600;line-height:1.15">pro Tag<br>noch</span>{digits(pt, 30, 42, 25)}'
         f'<span class="n" style="font-size:22px;font-weight:600">€</span><span class="s" style="font-size:12.5px;line-height:1.2">für {RESTTAGE}<br>Tage</span></div>'
         f'<div class="n s" style="font-size:12px;margin-top:10px">{eur(EINKOMMEN)} rein − {eur(FIXSUM)} fix − {eur(AUSG)} ausgegeben</div></div>'
         '<div class="pd" style="margin-top:20px"><div class="r sp" style="margin-bottom:8px"><span class="l">Tagesstreifen</span>'
         f'<span class="s" style="font-size:11.5px">- - Plan {eur(PLAN)} am Tag</span></div>{strip(76, 10, 1.5)}</div>'
         f'<div class="pd" style="margin-top:16px"><div class="l" style="margin-bottom:6px">Fix kommt noch</div><div class="r" style="gap:6px;align-items:stretch">{fx}</div></div>'
         f'<div class="pd" style="margin-top:14px"><div class="l">Heute</div>{heute}'
         f'<div class="r" style="gap:8px;margin-top:12px;font-size:13.5px"><b class="l" style="color:var(--bg);background:var(--warn);padding:2px 6px">knapp</b>'
         f'<span>Topf Ausgehen: noch <b class="n">{eur(TOPF_REST["Ausgehen"])}</b> bis 31.12.</span></div></div>'
         '<div class="r pd" style="position:absolute;left:0;right:0;bottom:96px;gap:8px">'
         f'<span class="ac r" style="flex:1;height:50px;justify-content:center;gap:10px;font-weight:700;border-radius:var(--radius)">{ic("cam", 21)}Bon fotografieren</span>'
         f'<span class="bx r" style="width:124px;height:50px;justify-content:center;gap:8px;font-weight:600">{ic("pen", 18)}Tippen</span></div>'
         + tab("monat"))
    return screen(u, i, ".§ .fx{flex:1;border-left:var(--rule) solid var(--line);padding:2px 0 2px 8px;display:flex;flex-direction:column;font-size:13px}"
                  ".§ .fx b.n{font-size:20px}.§ .fx .s{font-size:12.5px}.§ .hu{padding:8px 0;gap:10px}.§ .hu b{flex:1;font-weight:600}.§ .hu .s{font-size:12.5px}"
                  ".§ .hu .n{width:74px;text-align:right}")

def monat_kassenbuch(u):
    rows = ""
    run = FREI
    for d in range(HEUTE, HEUTE - 7, -1):
        pass
    vals = []
    run = FREI
    for d in range(1, HEUTE + 1):
        run -= TAG_AUSG[d - 1]
        vals.append((d, TAG_AUSG[d - 1], run))
    for d, v, r in reversed(vals[-8:]):
        over = v > PLAN
        rows += (f'<div class="r hr" style="padding:7px 0;font-size:14px"><span class="n" style="width:54px">{d:02d}.12.</span>'
                 f'<span style="width:28px" class="s">{wtag(d)}</span><span class="n" style="flex:1;text-align:right;color:{"var(--warn)" if over else "var(--ink)"}">'
                 f'{eur(-v, False, True) if v else "–"}</span><span class="n" style="width:110px;text-align:right;font-weight:600">{eur(r, False)}</span></div>')
    # Treppenlinie des Rests
    pts = []
    x = 0
    run = FREI
    for d in range(0, TAGE + 1):
        if d >= 1 and d <= HEUTE:
            run -= TAG_AUSG[d - 1]
        y = 8 + (1 - run / FREI) * 70
        pts.append(f"{d * 11.5:.1f},{y:.1f}")
    path = "M" + " L".join(pts[:HEUTE + 1])
    fut = f"M{pts[HEUTE]} L{TAGE * 11.5:.1f},78"
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:22px">Kassenbuch Dezember</span>'
         f'{ic("pers", 22)}</div><div class="r sp" style="margin-top:18px;align-items:flex-end"><div><div class="l">pro Tag noch</div>'
         f'<div class="big" style="font-size:58px;font-weight:800">{eur(PROTAG, False)}</div></div>'
         f'<div style="text-align:right"><div class="l">Monatsrest</div><div class="n" style="font-size:24px;font-weight:600">{eur(REST)}</div>'
         f'<div class="s" style="font-size:12px">noch {RESTTAGE} Tage</div></div></div>'
         f'<svg width="358" height="86" viewBox="0 0 358 86" stroke-width="2" style="margin-top:16px;color:var(--ac)"><path d="M0 8H358" stroke-dasharray="2 4" style="color:var(--hair)"/>'
         f'<path d="{path}"/><path d="{fut}" stroke-dasharray="5 4" style="opacity:.5"/><path d="M0 78H358" style="color:var(--line)" stroke-width="1"/></svg>'
         '<div class="r sp s" style="font-size:11px"><span>1.</span><span>Rest-Treppe</span><span>31.</span></div>'
         '<div class="r l" style="margin-top:16px;padding-bottom:6px;border-bottom:var(--rule) solid var(--line)"><span style="width:82px">Datum</span>'
         '<span style="flex:1;text-align:right">Ausgaben</span><span style="width:110px;text-align:right">Rest</span></div>'
         f'{rows}</div>' + tab("monat"))
    return screen(u, i)

def monat_kalender(u):
    cells = '<span></span>'  # 1.12. = Dienstag → eine Leerzelle
    for d in range(1, TAGE + 1):
        fill = amt = ""
        if d <= HEUTE:
            v = TAG_AUSG[d - 1]
            fill = f'<i class="{"w" if v > PLAN else ""}" style="height:{min(v / (PLAN * 2), 1) * 100:.0f}%"></i>'
            amt = f'<em>{int(round(v))}</em>' if v else ""
        fx = '<b></b>' if d in (15, 18, 20) else ""
        cells += f'<span class="c{" t" if d == HEUTE else ""}">{fill}<span class="n">{d}</span>{amt}{fx}</span>'
    head = "".join(f'<span class="l" style="text-align:center">{w}</span>' for w in WT)
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:22px">Dezember</span>'
         f'{ic("pers", 22)}</div><div class="r" style="gap:16px;margin-top:14px;align-items:flex-end">'
         f'<div class="big" style="font-size:46px;font-weight:800">{eur(REST)}</div><div class="s" style="font-size:13px;padding-bottom:4px">Monatsrest</div></div>'
         f'<div class="r" style="margin-top:12px;gap:10px"><span class="ac n" style="padding:6px 10px;border-radius:var(--radius);font-weight:700">{eur(PROTAG)}</span>'
         f'<span>pro Tag noch · {RESTTAGE} Tage</span></div>'
         f'<div class="g7" style="gap:4px;margin-top:18px">{head}{cells}</div>'
         '<div class="r s" style="gap:14px;font-size:11.5px;margin-top:10px"><span>Füllung = Tagesausgabe (voll = 2 × Plan)</span>'
         '<span class="r" style="gap:4px"><b style="width:6px;height:6px;background:var(--ink)"></b>Fix fällig</span></div>'
         f'<div class="r sp hr" style="margin-top:14px;padding:9px 0"><span>Nächste Fixkosten: Strom</span><span class="n">15. · {eur(64)}</span></div></div>' + tab("monat"))
    return screen(u, i, ".§ .c{position:relative;height:50px;border:1px var(--sep) var(--hair);border-radius:var(--radius);overflow:hidden;padding:3px 4px;"
                  "display:flex;flex-direction:column;justify-content:space-between}.§ .c>*{position:relative;font-size:12px;font-weight:600}"
                  ".§ .c>.n{background:var(--bg);padding:0 2px;align-self:flex-start}"
                  ".§ .c i{position:absolute;left:0;right:0;bottom:0;background:var(--ac);opacity:.9}.§ .c i.w{background:var(--warn)}"
                  ".§ .c em{font:500 10px var(--font-num);background:var(--bg);padding:0 2px;align-self:flex-start}.§ .c b{position:absolute;right:3px;top:3px;width:6px;height:6px;background:var(--ink)}"
                  ".§ .c.t{outline:2px solid var(--ink);outline-offset:-2px}")

def monat_lineal(u):
    W = 358
    a = AUSG / EINKOMMEN * W
    f = FIXSUM / EINKOMMEN * W
    r = W - a - f
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="l">Dezember · Tag 14</span>' + ic("pers", 22) + '</div>'
         f'<div style="margin-top:20px;font-size:17px;font-weight:600">Pro Tag kannst du noch</div>'
         f'<div class="big" style="font-size:88px;font-weight:800">{eur(PROTAG, False)}<span style="font-size:34px;margin-left:8px">€</span></div>'
         f'<div style="font-size:15px;margin-top:6px">ausgeben. Das sind <b class="n">{eur(REST)}</b> bis 31.12.</div>'
         '<div class="l" style="margin-top:26px">Geld-Lineal Dezember</div>'
         f'<div class="r" style="margin-top:8px;height:34px;border:var(--rule) solid var(--line);border-radius:var(--radius);overflow:hidden">'
         f'<span style="width:{f:.0f}px;height:100%;background:repeating-linear-gradient(135deg,var(--ink) 0 2px,transparent 2px 6px)"></span>'
         f'<span style="width:{a:.0f}px;height:100%;background:var(--ac)"></span><span style="flex:1"></span></div>'
         f'<div class="r sp" style="font-size:12.5px;margin-top:6px"><span>Fix {eur(FIXSUM)}</span><span>Ausgegeben {eur(AUSG)}</span><span><b>Rest</b></span></div>'
         '<div class="l" style="margin-top:22px">Tagesstreifen</div><div style="margin-top:8px">' + strip(44, 10, 1.5) + '</div>'
         '<div class="l" style="margin-top:18px">Diese Woche</div>')
    for d in (14, 13, 12):
        v = TAG_AUSG[d - 1]
        i += (f'<div class="r hr" style="padding:8px 0;gap:8px"><span class="n" style="width:56px">{wtag(d)} {d}.</span>'
              f'<span style="flex:1;height:8px;background:var(--tint)"><i style="display:block;height:8px;width:{min(v / PLAN, 1.6) / 1.6 * 100:.0f}%;background:var(--ac)"></i></span>'
              f'<span class="n" style="width:80px;text-align:right">{eur(v)}</span></div>')
    i += '</div>' + tab("monat")
    return screen(u, i)


# =================================================================== Bildschirm 2: Ausgabe tippen
def keypad(h=54, bg="var(--bg)"):
    keys = ["1", "2", "3", "4", "5", "6", "7", "8", "9", ",", "0", "⌫"]
    o = ""
    for k in keys:
        cont = ic("back", 24) if k == "⌫" else k
        o += (f'<span class="n r" style="justify-content:center;height:{h}px;font-size:24px;font-weight:500;'
              f'border-top:1px var(--sep) var(--hair)">{cont}</span>')
    return f'<div style="display:grid;grid-template-columns:repeat(3,1fr);background:{bg}">{o}</div>'

def tippen_mf(u):
    rows = ""
    for k, v in [("Datum", "Mo., 14.12.2026"), ("Konto", "Bargeld"), ("Kategorie", "Lebensmittel"), ("Betrag", "6,40"), ("Notiz", "")]:
        rows += (f'<div class="r" style="padding:13px 0;border-bottom:1px solid var(--hair)"><span class="t" style="width:92px">{k}</span>'
                 f'<span style="flex:1;font-size:16px">{v}</span></div>')
    seg = "".join(f'<span style="flex:1;text-align:center;padding:8px 0;border-radius:calc(var(--radius) + 8px);{s}">{t}</span>'
                  for t, s in [("Einnahme", ""), ("Ausgabe", "background:var(--card);box-shadow:0 1px 4px color-mix(in srgb,var(--ink) 15%,transparent);font-weight:700;color:var(--warn)"), ("Umbuchung", "")])
    i = (sb() + f'<div class="r sp pd" style="padding-top:6px">{ic("left", 24)}<b style="font-size:17px">Ausgabe</b><span style="width:24px"></span></div>'
         f'<div class="pd" style="margin-top:12px"><div class="r" style="background:var(--tint);border-radius:calc(var(--radius) + 10px);padding:3px">{seg}</div></div>'
         f'<div class="pd" style="margin-top:10px">{rows}</div>'
         '<div class="r pd" style="gap:10px;margin-top:22px"><span class="ac" style="flex:2;text-align:center;padding:15px;border-radius:calc(var(--radius) + 10px);font-weight:700">Speichern</span>'
         '<span style="flex:1;text-align:center;padding:15px;border-radius:calc(var(--radius) + 10px);border:1px solid var(--hair)">Weiter</span></div>'
         '<div style="position:absolute;left:0;right:0;bottom:0;background:var(--tint)"><div class="r sp pd t" style="padding-top:8px;padding-bottom:4px"><span>Betrag</span><span>Fertig</span></div>'
         + keypad(60, "var(--tint)") + '<div style="height:24px"></div></div>')
    return screen(u, i, MFCSS)

TOPF_REST = {t[0]: t[1] - t[2] for t in TOEPFE}

def tippen_p1(u):
    order = ["Ausgehen", "Lebensmittel", "Drogerie", "Haushalt", "Kleidung"]
    rows = ""
    for n, name in enumerate(order):
        r = TOPF_REST[name]
        first = n == 0
        rows += (f'<div class="r" style="gap:10px;padding:0 12px;height:44px;border-bottom:1px var(--sep) var(--hair);'
                 f'{"background:var(--tint);" if first else ""}"><span style="flex:1;font-weight:{700 if first else 500}">{name}</span>'
                 f'{"<span class=l>passt zu Café Ufer</span>" if first else ""}<span class="n s" style="font-size:12.5px">noch {eur(r)}</span>{ic("chev", 16)}</div>')
    after = (REST - 6.40) / RESTTAGE
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("x", 24)}<div class="r" style="gap:18px;font-weight:600">'
         '<span style="box-shadow:inset 0 -3px 0 var(--ac);padding-bottom:4px">Ausgabe</span><span class="s" style="padding-bottom:4px">Einnahme</span></div>'
         '<span class="s" style="font-size:13px">heute ▾</span></div>'
         '<div class="pd" style="margin-top:18px"><div class="l">Betrag in Euro</div>'
         f'<div class="r" style="gap:8px;margin-top:6px">{digits("__6,40", 40, 54, 32)}<span class="n" style="font-size:30px;font-weight:600">€</span></div>'
         f'<div class="r sp" style="margin-top:12px;font-size:13px"><span class="s">Wofür? <span style="color:var(--ink);border-bottom:1px solid var(--ink)">Café Ufer</span></span>'
         f'<span>danach pro Tag <b class="n">{eur(after)}</b></span></div></div>'
         '<div class="pd" style="margin-top:16px"><div class="r sp" style="margin-bottom:6px"><span class="l">Topf antippen = gespeichert</span><span class="s" style="font-size:11.5px">zuletzt oben</span></div>'
         f'<div class="bx" style="overflow:hidden">{rows}</div></div>'
         f'<div style="position:absolute;left:0;right:0;bottom:0;border-top:var(--rule) solid var(--line)">{keypad(54)}<div style="height:22px"></div></div>')
    return screen(u, i)

def tippen_streifen(u):
    tape = ""
    for t, v in [("Bäckerei", 4.60), ("Kaffee", 3.20), ("Zeitung", 2.90)]:
        tape += (f'<div class="r sp" style="padding:4px 0"><span>{t}</span><span class="n">{eur(v, False)}</span></div>')
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("x", 24)}<span class="h" style="font-size:18px">Rechenstreifen</span><span class="s" style="font-size:13px">heute</span></div>'
         '<div style="margin:16px 40px 0;background:var(--card);border:1px var(--sep) var(--hair);border-bottom:0;padding:14px 18px 10px;font-size:15px">'
         f'<div class="l" style="margin-bottom:6px">Mehrere Beträge, eine Buchung</div>{tape}'
         '<div class="r sp" style="padding:4px 0;color:var(--ac)"><span>+ tippen …</span><span class="n">_</span></div>'
         f'<div class="r sp" style="border-top:2px solid var(--ink);margin-top:8px;padding-top:8px;font-weight:700"><span>SUMME</span><span class="n" style="font-size:26px">{eur(10.70)}</span></div></div>'
         '<div style="margin:0 40px;height:10px;background:linear-gradient(135deg,var(--card) 50%,transparent 50%) 0 0/10px 10px,linear-gradient(225deg,var(--card) 50%,transparent 50%) 0 0/10px 10px"></div>'
         '<div class="pd" style="margin-top:14px"><div class="l">Topf</div><div class="r" style="gap:6px;margin-top:6px;flex-wrap:wrap">'
         + "".join(f'<span class="bx" style="padding:7px 11px;font-size:14px;{"background:var(--ink);color:var(--bg);" if n == 0 else ""}">{t}</span>' for n, t in enumerate(["Ausgehen", "Lebensmittel", "Drogerie", "Haushalt"]))
         + '</div></div>'
         f'<div style="position:absolute;left:0;right:0;bottom:0">'
         '<div class="r pd" style="gap:8px;padding-bottom:10px"><span class="bx r" style="flex:1;height:48px;justify-content:center;font-size:22px">+</span>'
         f'<span class="ac r" style="flex:2;height:48px;justify-content:center;font-weight:700;border-radius:var(--radius)">{eur(10.70)} buchen</span></div>'
         f'{keypad(50)}<div style="height:22px"></div></div>')
    return screen(u, i)

def tippen_satz(u):
    sug = ""
    for t, s in [("Café Ufer", "Ausgehen · zuletzt 18,75 €"), ("Bäckerei Kranz", "Lebensmittel · 4,60 €"), ("Markt am Eck", "Lebensmittel · Bon meist besser")]:
        sug += (f'<div class="r hr" style="padding:11px 0;gap:10px"><span style="flex:1"><b>{t}</b><br><span class="s" style="font-size:12.5px">{s}</span></span>{ic("up", 18, 1.8, "transform:rotate(45deg)")}</div>')
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("x", 24)}<span class="s" style="font-size:13px">Mo., 14.12.</span></div>'
         '<div class="pd" style="margin-top:22px"><div class="l">Schreib einfach, wie du es sagen würdest</div>'
         '<div style="margin-top:10px;font-size:30px;line-height:1.25;font-weight:600"><span class="n">6,40</span> Café <span style="border-right:2px solid var(--ac)">Uf</span></div>'
         '<div class="r" style="gap:6px;margin-top:14px;flex-wrap:wrap">'
         '<span class="bx" style="padding:5px 9px;font-size:13px"><span class="l">Betrag</span> <span class="n">6,40 €</span></span>'
         '<span class="bx" style="padding:5px 9px;font-size:13px"><span class="l">Topf</span> Ausgehen</span>'
         '<span class="bx" style="padding:5px 9px;font-size:13px"><span class="l">Tag</span> heute</span></div>'
         f'<div class="l" style="margin-top:22px">Vorschläge</div>{sug}</div>'
         '<div style="position:absolute;left:0;right:0;bottom:0;height:300px;background:var(--tint);border-top:1px var(--sep) var(--hair)">'
         '<div class="r pd" style="gap:8px;padding-top:10px"><span class="ac r" style="flex:1;height:48px;justify-content:center;font-weight:700;border-radius:var(--radius)">Speichern</span></div>'
         + "".join('<div class="r" style="gap:5px;justify-content:center;margin-top:9px">' + "".join(f'<span class="bx r" style="width:31px;height:40px;justify-content:center;background:var(--bg);font-size:15px">{k}</span>' for k in row) + '</div>'
                   for row in ["qwertzuiop", "asdfghjkl", "yxcvbnm"])
         + '<div class="r" style="gap:5px;justify-content:center;margin-top:9px"><span class="bx r" style="width:72px;height:40px;justify-content:center;background:var(--bg);font-size:13px">123</span>'
         '<span class="bx r" style="width:200px;height:40px;justify-content:center;background:var(--bg);font-size:13px">Leerzeichen</span>'
         '<span class="bx r" style="width:72px;height:40px;justify-content:center;background:var(--bg);font-size:13px">fertig</span></div></div>')
    return screen(u, i)

def tippen_topfzuerst(u):
    rows = ""
    for n, t in enumerate(TOEPFE):
        r = t[1] - t[2]
        sel = n == 1
        rows += (f'<div class="r" style="gap:12px;padding:12px 14px;border-bottom:1px var(--sep) var(--hair);{"background:var(--ac);color:var(--onac);" if sel else ""}">'
                 f'<span style="flex:1;font-size:17px;font-weight:600">{t[0]}</span><span class="n" style="font-size:14px">{eur(r)} frei</span></div>')
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("x", 24)}<span class="h" style="font-size:18px">Wohin geht es?</span><span style="width:24px"></span></div>'
         f'<div class="bx" style="margin:16px 16px 0;overflow:hidden">{rows}</div>'
         '<div class="pd" style="margin-top:16px"><div class="r sp"><span class="l">Ausgehen · Betrag</span><span class="s" style="font-size:12.5px">heute</span></div>'
         f'<div class="r sp" style="margin-top:6px;align-items:flex-end"><span class="n" style="font-size:52px;font-weight:700;line-height:1">6,40 €</span>'
         f'<span class="s" style="font-size:12.5px;text-align:right">Topf danach<br><b class="n" style="color:var(--ink)">{eur(TOPF_REST["Ausgehen"] - 6.40)}</b></span></div></div>'
         f'<div style="position:absolute;left:0;right:0;bottom:0"><div class="pd" style="padding-bottom:10px"><span class="ac r" style="height:50px;justify-content:center;font-weight:700;border-radius:var(--radius)">In „Ausgehen“ buchen</span></div>'
         f'{keypad(52)}<div style="height:22px"></div></div>')
    return screen(u, i)


# =================================================================== Bildschirm 3: Bon gelesen
def bonpaper(w=150, fs=10.5, mark=True):
    lines = ""
    for t, v, c in BON:
        lines += f'<div class="r sp"><span>{t}</span><span>{eur(v, False)}</span></div>'
    hl = "outline:2px solid var(--ac);outline-offset:2px;" if mark else ""
    return (f'<div style="width:{w}px;background:var(--card);border:1px solid var(--hair);padding:12px 10px 16px;font:{fs}px/1.5 var(--font-num);'
            'clip-path:polygon(0 0,100% 0,100% 100%,92% 98.5%,84% 100%,76% 98.5%,68% 100%,60% 98.5%,52% 100%,44% 98.5%,36% 100%,28% 98.5%,20% 100%,12% 98.5%,4% 100%,0 98.5%)">'
            f'<div style="text-align:center;font-weight:700;font-size:{fs + 2}px;{hl}">MARKT AM ECK</div><div style="text-align:center">Eckstr. 4 · Kasse 2</div>'
            f'<div style="border-top:1px dashed var(--sub);margin:6px 0"></div>{lines}<div style="border-top:1px dashed var(--sub);margin:6px 0"></div>'
            f'<div class="r sp" style="font-weight:700;font-size:{fs + 2}px;{hl}"><span>SUMME</span><span>{eur(BONSUM, False)}</span></div>'
            f'<div style="margin-top:6px">14.12.2026 18:42</div><div>EC-Karte</div></div>')

def bon_mf(u):
    i = (sb() + f'<div class="r sp pd" style="padding-top:6px">{ic("left", 24)}<b style="font-size:17px">Umsatz</b>{ic("dots", 24, 3)}</div>'
         '<div style="text-align:center;margin-top:18px"><span class="o" style="width:64px;height:64px;font-size:24px;margin:0 auto">M</span>'
         '<div style="font-size:19px;font-weight:700;margin-top:10px">Markt am Eck</div>'
         f'<div class="n" style="font-size:34px;font-weight:700;margin-top:4px">{eur(-BONSUM, sign=True)}</div><div class="t">Mo., 14.12.2026 · Girokonto</div></div>'
         '<div class="k" style="margin-top:20px">'
         + "".join(f'<div class="r sp" style="padding:11px 0;border-bottom:1px solid var(--hair)"><span class="t">{a}</span><span>{b}</span></div>'
                   for a, b in [("Kategorie", "Lebensmittel ›"), ("Buchungstext", "KARTENZAHLUNG MARKT AM ECK"), ("Konto", "Girokonto"), ("Notiz", "Hinzufügen")])
         + '</div><div class="k"><div class="r" style="gap:12px">' + logo(ic("doc", 18)) + '<div style="flex:1"><b>Als Vertrag markieren</b><div class="t">Wiederkehrende Zahlung?</div></div>' + ic("chev", 18) + '</div></div>'
         '<div class="k"><div class="r" style="gap:12px">' + logo(ic("share", 18)) + '<div style="flex:1"><b>Beleg hinzufügen</b><div class="t">Foto anhängen</div></div>' + ic("chev", 18) + '</div></div>'
         + tab_mf())
    return screen(u, i, MFCSS)

def bon_p1(u):
    L = sum(b[1] for b in BON if b[2] == "L")
    H = sum(b[1] for b in BON if b[2] == "H")
    seg = ""
    for t, v, c in BON:
        seg += f'<span style="flex:{v};height:100%;background:{"var(--ac)" if c == "L" else "var(--ac2)"};border-right:2px solid var(--bg)"></span>'
    def fld(lab, val, ok=True, big=False):
        tag = ('<span class="l" style="color:var(--ok)">✓ sicher</span>' if ok else
               '<span class="l" style="color:var(--bg);background:var(--warn);padding:2px 5px">bitte prüfen</span>')
        return (f'<div style="padding:8px 0;border-bottom:1px var(--sep) var(--hair)"><div class="r sp"><span class="l">{lab}</span>{tag}</div>'
                f'<div class="{"n" if big else ""}" style="font-size:{24 if big else 16}px;font-weight:{700 if big else 600};margin-top:2px">{val}</div></div>')
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("x", 24)}<span class="h" style="font-size:20px">Bon gelesen</span><span class="s" style="font-size:12.5px">Foto 1/1</span></div>'
         '<div class="pd s" style="font-size:12.5px;margin-top:6px">Schätzung der KI – gebucht wird erst mit „Stimmt“.</div>'
         f'<div class="r pd" style="gap:14px;margin-top:14px;align-items:flex-start">{bonpaper(150, 10)}<div style="flex:1">'
         + fld("Summe", eur(BONSUM), True, True) + fld("Geschäft", "Markt am Eck") + fld("Datum", "Mo., 14.12. · 18:42")
         + fld("Topf", "Lebensmittel", False) + '</div></div>'
         '<div class="pd" style="margin-top:16px"><div class="r sp"><span class="l">Bon-Streifen · 6 Posten</span><span class="s" style="font-size:11.5px">Breite = Betrag</span></div>'
         f'<div class="r" style="height:26px;margin-top:6px">{seg}</div>'
         f'<div class="r" style="gap:16px;font-size:13px;margin-top:6px"><span class="r" style="gap:5px"><b style="width:10px;height:10px;background:var(--ac)"></b>Lebensmittel <span class="n">{eur(L)}</span></span>'
         f'<span class="r" style="gap:5px"><b style="width:10px;height:10px;background:var(--ac2)"></b>Haushalt <span class="n">{eur(H)}</span></span></div>'
         '<div class="bx r" style="margin-top:12px;padding:10px 12px;gap:10px;background:var(--tint)"><span style="flex:1;font-size:13.5px">Spülmittel passt eher zu <b>Haushalt</b>. Aufteilen?</span>'
         '<span style="font-weight:700;font-size:14px;border-bottom:2px solid var(--ink)">Aufteilen</span></div>'
         f'<div class="r sp" style="margin-top:14px;padding-top:10px;border-top:var(--rule) solid var(--line)"><span>Danach pro Tag noch</span><b class="big" style="font-size:26px">{eur(PROTAG)}</b></div></div>'
         '<div class="pd" style="position:absolute;left:0;right:0;bottom:34px"><div class="s" style="font-size:12px;margin-bottom:8px">Das Foto bleibt nur auf diesem iPhone.</div>'
         f'<div class="r" style="gap:8px"><span class="bx r" style="width:120px;height:54px;justify-content:center;font-weight:600">Ändern</span>'
         f'<span class="ac r" style="flex:1;height:54px;justify-content:center;gap:8px;font-weight:700;font-size:17px;border-radius:var(--radius)">{ic("check", 22, 2.4)}Stimmt</span></div></div>')
    return screen(u, i)

def bon_posten(u):
    rows = ""
    for t, v, c in BON:
        rows += (f'<div class="r hr" style="padding:10px 0;gap:10px"><span class="bx r" style="width:22px;height:22px;justify-content:center;{"background:var(--ac);color:var(--onac)" if c == "L" else ""}">'
                 f'{ic("check", 14, 2.6) if c == "L" else ""}</span><span style="flex:1">{t}</span>'
                 f'<span class="s" style="font-size:12px">{"Lebensmittel" if c == "L" else "Haushalt"}</span><span class="n" style="width:56px;text-align:right">{eur(v, False)}</span></div>')
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("left", 24)}<span class="h" style="font-size:18px">Posten prüfen</span><span style="width:24px"></span></div>'
         '<div class="pd" style="margin-top:14px"><div class="r sp" style="align-items:flex-end"><div><div style="font-weight:700;font-size:18px">Markt am Eck</div>'
         '<div class="s" style="font-size:13px">14.12. · 18:42 · 6 Posten gelesen</div></div>'
         f'<span class="n" style="font-size:30px;font-weight:700">{eur(BONSUM)}</span></div>'
         '<div class="l" style="margin-top:6px;color:var(--warn)">KI-Schätzung · bitte prüfen</div>'
         f'<div style="margin-top:12px;border-top:var(--rule) solid var(--line)">{rows}</div>'
         '<div class="r sp" style="padding:12px 0;font-weight:700"><span>Summe stimmt mit Bon überein</span>' + ic("check", 20, 2.4) + '</div></div>'
         '<div class="pd" style="position:absolute;left:0;right:0;bottom:34px"><span class="ac r" style="height:54px;justify-content:center;font-weight:700;border-radius:var(--radius)">2 Buchungen anlegen</span></div>')
    return screen(u, i)

def bon_foto(u):
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("x", 24)}<span class="s" style="font-size:13px">Bon gelesen</span><span style="width:24px"></span></div>'
         '<div style="margin:10px 16px 0;height:380px;background:var(--ink);display:flex;justify-content:center;align-items:center;position:relative">'
         f'<div style="transform:rotate(-2deg)">{bonpaper(190, 11)}</div>'
         '<span class="n ac" style="position:absolute;left:52px;top:52px;width:24px;height:24px;display:flex;align-items:center;justify-content:center;font-size:13px">1</span>'
         '<span class="n ac" style="position:absolute;left:52px;top:248px;width:24px;height:24px;display:flex;align-items:center;justify-content:center;font-size:13px">2</span>'
         '<span class="n ac" style="position:absolute;left:52px;top:286px;width:24px;height:24px;display:flex;align-items:center;justify-content:center;font-size:13px">3</span></div>'
         '<div class="pd" style="margin-top:12px">'
         + "".join(f'<div class="r hr" style="padding:9px 0;gap:10px"><span class="n bx r" style="width:22px;height:22px;justify-content:center;font-size:12px">{k}</span>'
                   f'<span class="l" style="width:70px">{a}</span><span style="flex:1;font-weight:600">{b}</span>{ic("pen", 16)}</div>'
                   for k, a, b in [(1, "Geschäft", "Markt am Eck"), (2, "Summe", eur(BONSUM)), (3, "Datum", "14.12.2026")])
         + '<div class="r hr" style="padding:9px 0;gap:10px"><span style="width:22px"></span><span class="l" style="width:70px">Topf</span><span style="flex:1;font-weight:600">Lebensmittel</span><span class="l" style="color:var(--warn)">geraten</span></div></div>'
         '<div class="r pd" style="position:absolute;left:0;right:0;bottom:34px;gap:8px"><span class="bx r" style="flex:1;height:52px;justify-content:center">Neues Foto</span>'
         '<span class="ac r" style="flex:2;height:52px;justify-content:center;font-weight:700;border-radius:var(--radius)">Stimmt, buchen</span></div>')
    return screen(u, i)

def bon_frage(u):
    steps = "".join(f'<span style="flex:1;height:4px;background:{"var(--ink)" if n < 2 else "var(--hair)"}"></span>' for n in range(3))
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("x", 24)}<span class="s" style="font-size:13px">2 von 3</span><span style="width:24px"></span></div>'
         f'<div class="r pd" style="gap:4px;margin-top:10px">{steps}</div>'
         '<div class="pd" style="margin-top:20px"><div class="r" style="gap:12px;align-items:flex-start">'
         + f'<div style="transform:scale(.8);transform-origin:top left;width:120px;height:250px">{bonpaper(150, 10)}</div>'
         + '<div style="flex:1"><div class="l">Gelesen</div><div class="n" style="font-size:34px;font-weight:700">' + eur(BONSUM) + '</div>'
         '<div style="font-size:15px">Markt am Eck · heute 18:42</div><div class="l" style="margin-top:10px;color:var(--ok)">✓ Summe bestätigt</div></div></div>'
         '<div class="h" style="font-size:28px;margin-top:6px">Ist das ein Lebensmittel-Einkauf?</div>'
         '<div class="s" style="font-size:14px;margin-top:6px">5 von 6 Posten sind Lebensmittel. Spülmittel (1,95 €) könnte Haushalt sein.</div></div>'
         '<div class="pd" style="position:absolute;left:0;right:0;bottom:34px">'
         '<span class="ac r" style="height:54px;justify-content:center;font-weight:700;border-radius:var(--radius)">Ja, Lebensmittel</span>'
         '<div class="r" style="gap:8px;margin-top:8px"><span class="bx r" style="flex:1;height:50px;justify-content:center">Aufteilen</span>'
         '<span class="bx r" style="flex:1;height:50px;justify-content:center">Anderer Topf</span></div></div>')
    return screen(u, i)


# =================================================================== Bildschirm 4: Buchungen
def buch_mf(u):
    out = ""
    for d in (14, 13, 12, 11):
        out += f'<div class="t" style="padding:12px 16px 4px;font-weight:600">{wtag(d)}., {d}. Dezember</div><div class="k" style="padding:4px 16px">'
        for b in [x for x in BUCH if x[0] == d]:
            out += (f'<div class="r" style="gap:12px;padding:9px 0">{logo(b[1][0])}<div style="flex:1"><div>{b[1]}</div><div class="t">{b[2]}</div></div>'
                    f'<span class="n">{eur(-b[3], sign=True)}</span></div>')
        out += '</div>'
    chips = "".join(f'<span style="padding:6px 12px;border-radius:20px;background:{"var(--ac);color:var(--onac)" if n == 0 else "var(--card)"};font-size:13px">{t}</span>'
                    for n, t in enumerate(["Alle", "Ausgaben", "Einnahmen", "Kategorie"]))
    i = (sb() + '<div class="pd" style="padding-top:6px"><span style="font-size:30px;font-weight:700">Umsätze</span>'
         f'<div class="r" style="gap:8px;margin-top:10px;background:var(--card);border-radius:calc(var(--radius) + 10px);padding:9px 12px;color:var(--sub)">{ic("search", 18)}Suchen</div>'
         f'<div class="r" style="gap:6px;margin-top:10px">{chips}</div></div><div style="margin-top:4px">{out}</div>' + tab_mf("home"))
    return screen(u, i, MFCSS)

def buch_p1(u):
    out = ""
    for d in (14, 13, 12, 11, 10):
        items = [x for x in BUCH if x[0] == d]
        sm = sum(x[3] for x in items)
        rows = ""
        for b in items:
            src = '<span class="l bx q">Bon</span>' if b[4] == "Bon" else '<span class="l" style="font-size:9px">getippt</span>'
            rows += (f'<div class="r e"><div style="flex:1"><b>{b[1]}</b><div class="r m"><span class="s">{b[2]}</span>{src}</div></div>'
                     f'<span class="n">{eur(-b[3], sign=True)}</span></div>')
        p = min(sm / PLAN, 1.6) / 1.6 * 100
        out += (f'<div class="r y"><div style="width:42px"><div class="big" style="font-size:28px;font-weight:800">{d}</div><div class="l">{wtag(d)}</div></div>'
                f'<div style="flex:1">{rows}<div class="r" style="gap:8px;margin-top:4px"><span class="u"><i class="{"w" if sm > PLAN else ""}" style="width:{p:.0f}%"></i><b></b></span>'
                f'<span class="n s" style="font-size:12px;width:120px;text-align:right">Tag {eur(sm)}</span></div></div></div>')
    filt = "".join(f'<span style="{"box-shadow:inset 0 -2px 0 var(--ink);font-weight:700" if n == 0 else "color:var(--sub)"};padding-bottom:5px">{t}</span>'
                   for n, t in enumerate(["Alle", "Bon", "Getippt", "Topf ▾"]))
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp" style="align-items:flex-end"><span class="h" style="font-size:26px">Buchungen</span>'
         f'<span class="n s" style="font-size:13px">Dezember · {eur(AUSG)}</span></div>'
         f'<div class="r" style="gap:8px;margin-top:12px;border-bottom:var(--rule) solid var(--line);padding:8px 0;color:var(--sub)">{ic("search", 18)}Geschäft, Topf oder Betrag</div>'
         f'<div class="r" style="gap:18px;margin-top:12px;font-size:14px">{filt}</div>'
         f'<div style="margin-top:2px">{out}</div></div>' + tab("buch"))
    return screen(u, i, ".§ .y{align-items:flex-start;gap:12px;padding:10px 0;border-bottom:var(--rule) var(--sep) var(--line)}"
                  ".§ .e{gap:8px;padding:6px 0}.§ .e b{font-weight:600}.§ .m{gap:6px;font-size:12px}.§ .q{padding:0 4px;font-size:9px;color:var(--ink)}"
                  ".§ .u{flex:1;height:6px;background:var(--tint);position:relative}.§ .u i{position:absolute;left:0;top:0;bottom:0;background:var(--ac)}"
                  ".§ .u i.w{background:var(--warn)}.§ .u b{position:absolute;left:62.5%;top:-3px;bottom:-3px;border-left:1.5px solid var(--ink)}")

def buch_spalten(u):
    rows = ""
    run = REST
    for n, b in enumerate(BUCH):
        bg = "background:var(--tint);" if n % 2 == 0 else ""
        rows += (f'<div class="r" style="padding:8px 6px;font-size:13.5px;{bg}"><span class="n" style="width:40px">{b[0]}.</span>'
                 f'<span style="flex:1;overflow:hidden;white-space:nowrap">{b[1]}</span><span class="s" style="width:84px;font-size:12px">{b[2]}</span>'
                 f'<span class="n" style="width:58px;text-align:right">{eur(b[3], False)}</span></div>')
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:24px">Buchungen</span>' + ic("search", 22) + '</div>'
         '<div class="r" style="gap:6px;margin-top:10px">' + "".join(f'<span class="bx" style="padding:4px 9px;font-size:12.5px">{t}</span>' for t in ["Dezember ▾", "alle Töpfe ▾", "Bon + getippt"]) + '</div>'
         '<div class="r l" style="margin-top:14px;padding:6px;border-top:var(--rule) solid var(--line);border-bottom:var(--rule) solid var(--line)">'
         '<span style="width:40px">Tag</span><span style="flex:1">Wofür</span><span style="width:84px">Topf</span><span style="width:58px;text-align:right">€</span></div>'
         f'{rows}<div class="r" style="padding:10px 6px;border-top:var(--rule) solid var(--line);font-weight:700"><span style="flex:1">Summe 1.–14.12.</span><span class="n">{eur(AUSG)}</span></div>'
         '<div class="r" style="padding:4px 6px;font-size:13px"><span class="s" style="flex:1">davon per Bon</span><span class="n">' + eur(sum(b[3] for b in BUCH if b[4] == "Bon")) + '</span></div></div>' + tab("buch"))
    return screen(u, i)

def buch_topf(u):
    out = ""
    for name in ["Lebensmittel", "Haushalt", "Drogerie", "Ausgehen", "ohne Topf"]:
        items = [b for b in BUCH if b[2] == name]
        s = sum(b[3] for b in items)
        out += (f'<div class="r sp" style="margin-top:16px;padding-bottom:5px;border-bottom:var(--rule) solid var(--line)"><span class="h" style="font-size:17px">{name}</span>'
                f'<span class="n" style="font-weight:700">{eur(s)}</span></div>')
        for b in items[:3]:
            out += (f'<div class="r hr" style="padding:7px 0;font-size:14px"><span class="n s" style="width:38px">{b[0]}.</span><span style="flex:1">{b[1]}</span>'
                    f'<span class="n">{eur(b[3], False)}</span></div>')
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:24px">Buchungen</span>' + ic("search", 22) + '</div>'
         '<div class="r" style="margin-top:12px;border:var(--rule) solid var(--line);border-radius:var(--radius);overflow:hidden;font-size:13.5px">'
         '<span style="flex:1;text-align:center;padding:7px">nach Tag</span><span class="ac" style="flex:1;text-align:center;padding:7px;font-weight:700">nach Topf</span></div>'
         f'{out}</div>' + tab("buch"))
    return screen(u, i)

def buch_kalender(u):
    cells = '<span></span>'
    for d in range(1, TAGE + 1):
        v = TAG_AUSG[d - 1] if d <= HEUTE else None
        cl = "c" + (" k" if d == 11 else "") + (" z" if v is None else "") + (" w" if (v or 0) > PLAN else "")
        cells += f'<span class="{cl}"><span class="n">{d}</span><em>{int(round(v)) if v else ""}</em></span>'
    head = "".join(f'<span class="l" style="text-align:center">{w}</span>' for w in WT)
    rows = ""
    for b in [x for x in BUCH if x[0] == 11]:
        rows += (f'<div class="r hr" style="padding:10px 0;gap:10px"><span style="flex:1"><b>{b[1]}</b><br><span class="s" style="font-size:12.5px">{b[2]} · {b[4]}</span></span>'
                 f'<span class="n">{eur(-b[3], sign=True)}</span></div>')
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:24px">Dezember</span>' + ic("search", 22) + '</div>'
         f'<div class="g7" style="gap:2px;margin-top:12px">{head}{cells}</div>'
         f'<div class="r sp" style="margin-top:14px;padding-bottom:6px;border-bottom:var(--rule) solid var(--line)"><span class="h" style="font-size:17px">Fr., 11. Dezember</span>'
         f'<span class="n" style="color:var(--warn);font-weight:700">{eur(142.45)}</span></div>{rows}'
         f'<div class="s" style="font-size:12.5px;margin-top:8px">{eur(142.45 - PLAN)} über dem Tagesplan – Möbelhaus.</div></div>' + tab("buch"))
    return screen(u, i, ".§ .c{height:40px;padding:2px;text-align:center}.§ .c .n{font-size:12.5px;display:block}.§ .c em{font:10px var(--font-num)}"
                  ".§ .c.w em{color:var(--warn);font-weight:700}.§ .c.z{opacity:.4}.§ .c.k{background:var(--ink);color:var(--bg)}.§ .c.k em{color:var(--bg)}")


# =================================================================== Bildschirm 5: Töpfe
def toepfe_mf(u):
    # Ring nur hier (Marktführer-Nachzeichnung)
    r = 52
    c = 2 * 3.1416 * r
    used = sum(t[2] for t in TOEPFE) / TOPFSUM
    rows = ""
    for t in TOEPFE:
        p = t[2] / t[1] * 100
        rows += (f'<div class="r" style="gap:12px;padding:10px 0">{logo(t[0][0])}<div style="flex:1"><div class="r sp"><span>{t[0]}</span>'
                 f'<span class="t">{eur(t[2], False)} von {t[1]} €</span></div><div style="height:6px;border-radius:3px;background:var(--tint);margin-top:6px">'
                 f'<div style="height:6px;width:{p:.0f}%;border-radius:3px;background:var(--ac)"></div></div></div></div>')
    i = (sb() + '<div class="pd" style="padding-top:6px"><span style="font-size:30px;font-weight:700">Budgets</span></div>'
         '<div class="k" style="margin-top:10px;display:flex;align-items:center;gap:18px">'
         f'<svg width="124" height="124" viewBox="0 0 124 124" stroke-width="14"><circle cx="62" cy="62" r="{r}" style="color:var(--tint)"/>'
         f'<circle cx="62" cy="62" r="{r}" style="color:var(--ac)" stroke-dasharray="{c * used:.0f} {c:.0f}" transform="rotate(-90 62 62)" stroke-linecap="round"/></svg>'
         f'<div><div class="t">Noch verfügbar</div><div class="n" style="font-size:26px;font-weight:700">{eur(TOPFSUM - sum(t[2] for t in TOEPFE))}</div>'
         f'<div class="t">von {eur(TOPFSUM)}</div></div></div>'
         f'<div class="k">{rows}</div>'
         '<div class="k r" style="gap:10px;color:var(--ac);font-weight:700">' + ic("plus", 20) + 'Budget anlegen</div>' + tab_mf("pie"))
    return screen(u, i, MFCSS)

def toepfe_p1(u):
    jars = ""
    for t in TOEPFE:
        rest = t[1] - t[2]
        f = rest / t[1]
        jars += (f'<div class="j"><span class="jl"></span><span class="jn"></span><span class="jb"><i class="{"w" if f < .25 else ""}" style="height:{f * 100:.0f}%"></i>'
                 f'<em class="n">{int(round(rest))} €</em></span><b>{t[0]}</b><span class="n s">von {t[1]} €</span></div>')
    rows = ""
    for t in TOEPFE:
        rest = t[1] - t[2]
        d = t[2] - t[3] * HEUTE / 30
        rows += (f'<div class="r hr" style="padding:9px 0;gap:8px;font-size:14px"><span style="flex:1;font-weight:600">{t[0]}</span>'
                 f'<span class="n s" style="width:96px;text-align:right;font-size:12.5px">{eur(rest / RESTTAGE)}/Tag</span>'
                 f'<span class="n" style="width:94px;text-align:right;font-size:12.5px;color:{"var(--warn)" if t[2] > t[3] else "var(--sub)"}">Nov {eur(t[3], False)}</span></div>')
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp" style="align-items:flex-end"><span class="h" style="font-size:26px">Töpfe</span>'
         f'<span class="s" style="font-size:13px">{eur(TOPFSUM, False)} € verteilt</span></div>'
         f'<div class="s" style="font-size:13px;margin-top:4px">Füllstand = was noch im Topf ist · <b class="n" style="color:var(--ink)">{eur(FREI - TOPFSUM)}</b> noch frei</div>'
         f'<div class="r" style="margin-top:20px;align-items:flex-end">{jars}</div>'
         '<div class="r l" style="margin-top:22px;padding-bottom:6px;border-bottom:var(--rule) solid var(--line)"><span style="flex:1">Topf</span>'
         '<span style="width:96px;text-align:right">noch je Tag</span><span style="width:94px;text-align:right">Vormonat</span></div>'
         f'{rows}<div class="bx r" style="margin-top:14px;height:46px;justify-content:center;gap:8px;font-weight:600">{ic("plus", 18)}Topf anlegen</div></div>' + tab("toepfe"))
    return screen(u, i, ".§ .j{flex:1;display:flex;flex-direction:column;align-items:center}.§ .jl{width:52px;height:10px;background:var(--ink);border-radius:calc(var(--radius) / 3)}"
                  ".§ .jn{width:44px;height:7px;border:var(--rule) solid var(--line);border-top:0;border-bottom:0}"
                  ".§ .jb{position:relative;width:64px;height:142px;border:var(--rule) solid var(--line);border-radius:calc(var(--radius) + 12px) calc(var(--radius) + 12px) var(--radius) var(--radius);overflow:hidden}"
                  ".§ .jb i{position:absolute;left:0;right:0;bottom:0;background:var(--ac);border-top:2px solid var(--ink)}.§ .jb i.w{background:var(--warn)}"
                  ".§ .jb em{position:absolute;left:5px;right:5px;top:44px;background:var(--bg);border:1px solid var(--line);text-align:center;font-size:13px;font-weight:700;padding:3px 0;font-style:normal}"
                  ".§ .j b{font-size:11.5px;margin-top:7px}.§ .j .s{font-size:10.5px}")

def toepfe_liste(u):
    rows = ""
    for t in TOEPFE:
        rest = t[1] - t[2]
        f = t[2] / t[1]
        tick = HEUTE / TAGE * 100
        rows += (f'<div style="padding:12px 0;border-bottom:1px var(--sep) var(--hair)"><div class="r sp"><span class="h" style="font-size:18px">{t[0]}</span>'
                 f'<span class="n" style="font-size:18px;font-weight:700">{eur(rest)}</span></div>'
                 f'<div style="position:relative;height:14px;margin-top:8px;border:1px solid var(--line);border-radius:var(--radius);overflow:hidden">'
                 f'<i style="position:absolute;left:0;top:0;bottom:0;width:{f * 100:.0f}%;background:{"var(--warn)" if f > tick / 100 + .2 else "var(--ac)"}"></i></div>'
                 f'<div style="position:relative;height:0"><i style="position:absolute;left:{tick:.0f}%;top:-18px;height:22px;border-left:2px solid var(--ink)"></i></div>'
                 f'<div class="r sp s" style="font-size:12px;margin-top:6px"><span>{eur(t[2])} von {t[1]} € ausgegeben</span><span>{eur(rest / RESTTAGE)} pro Tag</span></div></div>')
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:26px">Töpfe</span>' + ic("plus", 24) + '</div>'
         '<div class="s" style="font-size:13px;margin-top:4px">Strich = heute (Tag 14 von 31). Links davon ist im Plan.</div>'
         f'{rows}</div>' + tab("toepfe"))
    return screen(u, i)

def toepfe_umschlag(u):
    env = ""
    for n, t in enumerate(TOEPFE):
        rest = t[1] - t[2]
        env += (f'<div style="position:relative;margin-top:{0 if n == 0 else -30}px;height:96px;background:{"var(--tint)" if n % 2 else "var(--card)"};'
                f'border:var(--rule) solid var(--line);border-radius:var(--radius);padding:10px 14px">'
                f'<svg width="358" height="30" viewBox="0 0 358 30" stroke-width="1" style="position:absolute;left:0;top:0;color:var(--hair)"><path d="M0 0L179 26L358 0"/></svg>'
                f'<div class="r sp" style="position:relative"><span class="h" style="font-size:17px">{t[0]}</span><span class="n" style="font-size:20px;font-weight:700">{eur(rest)}</span></div></div>')
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:26px">Umschläge</span>' + ic("plus", 24) + '</div>'
         '<div class="s" style="font-size:13px;margin:4px 0 16px">Wie Bargeld in Umschlägen: oben steht, was noch drin ist.</div>'
         f'{env}<div class="r sp" style="margin-top:18px;padding:10px 0;border-top:var(--rule) solid var(--line)"><span>Ohne Umschlag</span><b class="n">{eur(FREI - TOPFSUM)}</b></div>'
         '<div class="r sp" style="padding:4px 0"><span class="s">Gratis: 3 Umschläge · du nutzt 5</span><span style="font-weight:700;border-bottom:1.5px solid var(--ink)">Voll</span></div></div>' + tab("toepfe"))
    return screen(u, i)

def toepfe_tabelle(u):
    rows = ""
    for n, t in enumerate(TOEPFE):
        okt = [388.20, 140.00, 52.10, 41.30, 0.00][n]
        rows += (f'<div class="r hr" style="padding:10px 0;font-size:14px"><span style="flex:1;font-weight:600">{t[0]}</span>'
                 f'<span class="n s" style="width:62px;text-align:right">{int(okt)}</span><span class="n s" style="width:62px;text-align:right">{int(t[3])}</span>'
                 f'<span class="n" style="width:62px;text-align:right;font-weight:700">{int(t[2])}</span><span class="n" style="width:56px;text-align:right">{t[1]}</span></div>')
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:26px">Töpfe</span>' + ic("plus", 24) + '</div>'
         '<div class="r l" style="margin-top:18px;padding-bottom:6px;border-bottom:var(--rule) solid var(--line)"><span style="flex:1">in €</span>'
         '<span style="width:62px;text-align:right">Okt</span><span style="width:62px;text-align:right">Nov</span><span style="width:62px;text-align:right">Dez</span><span style="width:56px;text-align:right">Topf</span></div>'
         f'{rows}<div class="r" style="padding:10px 0;font-weight:700;border-top:var(--rule) solid var(--line)"><span style="flex:1">Summe</span>'
         f'<span class="n" style="width:62px;text-align:right">621</span><span class="n" style="width:62px;text-align:right">705</span><span class="n" style="width:62px;text-align:right">508</span><span class="n" style="width:56px;text-align:right">{TOPFSUM}</span></div>'
         '<div class="l" style="margin-top:22px">Haushalt liegt über dem Vormonat</div><div style="font-size:14px;margin-top:4px">Möbelhaus Brandt (89 €) am 11.12. – einmalig?</div></div>' + tab("toepfe"))
    return screen(u, i)


# =================================================================== Bildschirm 6: Fix
def fix_mf(u):
    rows = ""
    for f in FIX:
        rows += (f'<div class="r" style="gap:12px;padding:10px 0;border-bottom:1px solid var(--hair)">{logo(f[0][0])}<div style="flex:1"><div>{f[0]}</div>'
                 f'<div class="t">{f[3]}</div></div><div style="text-align:right"><div class="n">{eur(-f[1], sign=True)}</div>'
                 f'<div class="t" style="color:var(--ac)">Kündigen</div></div></div>')
    i = (sb() + '<div class="pd" style="padding-top:6px"><span style="font-size:30px;font-weight:700">Verträge</span></div>'
         f'<div class="k" style="margin-top:10px"><div class="t">Monatliche Fixkosten</div><div class="n" style="font-size:30px;font-weight:700">{eur(FIXSUM)}</div>'
         '<div class="r" style="gap:6px;margin-top:10px"><span style="flex:1;text-align:center;padding:7px;border-radius:20px;background:var(--ac);color:var(--onac)">Ausgaben</span>'
         '<span style="flex:1;text-align:center;padding:7px;border-radius:20px;background:var(--tint)">Einnahmen</span></div></div>'
         f'<div class="k" style="padding-top:4px;padding-bottom:4px">{rows}</div>' + tab_mf("doc"))
    return screen(u, i, MFCSS)

def fix_p1(u):
    cells = '<span></span>'
    due = {}
    for f in FIX:
        if f[0] != "Haftpflicht":
            due.setdefault(f[2], []).append(f)
    for d in range(1, TAGE + 1):
        fs = due.get(d, [])
        cl = "c" + ((" p" if d < HEUTE else " a") if fs else "") + (" t" if d == HEUTE else "")
        mark = f'<b class="n">{int(round(sum(f[1] for f in fs)))}</b>' if fs else ""
        cells += f'<span class="{cl}"><span class="n">{d}</span>{mark}</span>'
    head = "".join(f'<span class="l" style="text-align:center;font-size:9.5px">{w}</span>' for w in WT)
    def row(f, paid):
        note = f[4] if "kündigen" in f[4] or "Laufzeit" in f[4] else f[3]
        hl = "color:var(--warn);font-weight:700" if "kündigen" in f[4] else ""
        return (f'<div class="r hr" style="padding:8px 0;gap:10px"><span class="n" style="width:30px;font-weight:700">{f[2]}.</span>'
                f'<div style="flex:1"><div style="font-weight:600">{f[0]}</div><div class="s" style="font-size:12px;{hl}">{note}</div></div>'
                f'<span class="n" style="{"color:var(--sub);text-decoration:line-through" if paid else "font-weight:600"}">{eur(f[1])}</span></div>')
    paid = [f for f in FIX if f[2] < HEUTE and f[0] != "Haftpflicht"]
    comes = [f for f in FIX if f[2] >= HEUTE]
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp" style="align-items:flex-end"><span class="h" style="font-size:26px">Fix</span>'
         f'<span class="n" style="font-size:20px;font-weight:700">{eur(FIXSUM)}<span class="s" style="font-size:12px;font-weight:400"> / Monat</span></span></div>'
         '<div class="s" style="font-size:12.5px;margin-top:2px">schon vom Monatsrest abgezogen</div>'
         f'<div class="g7" style="gap:3px;margin-top:12px">{head}{cells}</div>'
         f'<div class="l" style="margin-top:14px">Kommt noch · {eur(sum(f[1] for f in comes))}</div>' + "".join(row(f, False) for f in comes)
         + f'<div class="l" style="margin-top:12px">Bezahlt · {eur(sum(f[1] for f in paid))}</div>' + "".join(row(f, True) for f in paid[:2])
         + '<div class="r s" style="font-size:12.5px;padding:7px 0">+ Internet 34,99 € · Haftpflicht 6,20 € zurückgelegt</div>'
         '<div class="r" style="gap:6px;margin-top:6px"><span class="ac r" style="height:38px;padding:0 12px;gap:6px;font-weight:700;border-radius:var(--radius)">'
         + ic("plus", 16, 2.4) + 'Fixkosten</span>' + "".join(f'<span class="bx" style="padding:8px 9px;font-size:12.5px">{t}</span>' for t in ["Versicherung", "Verein", "Sparplan"]) + '</div></div>'
         + tab("fix"))
    return screen(u, i, ".§ .c{height:42px;border:1px var(--sep) var(--hair);border-radius:var(--radius);padding:2px 4px;display:flex;flex-direction:column;justify-content:space-between}"
                  ".§ .c .n{font-size:11px}.§ .c b{font-size:11px;font-weight:700}.§ .c.a{background:var(--ac);color:var(--onac);border-color:var(--ac)}"
                  ".§ .c.p{border:var(--rule) solid var(--line)}.§ .c.p b{text-decoration:line-through}.§ .c.t{outline:2px solid var(--ink);outline-offset:-2px}")

def fix_jahr(u):
    rows = ""
    for f in sorted(FIX, key=lambda x: -x[1]):
        y = f[1] * 12
        w = y / (780 * 12) * 100
        rows += (f'<div style="padding:8px 0;border-bottom:1px var(--sep) var(--hair)"><div class="r sp"><span style="font-weight:600">{f[0]}</span>'
                 f'<span class="n"><span class="s" style="font-size:12px">{eur(f[1], False)} × 12 = </span><b>{eur(y)}</b></span></div>'
                 f'<div style="height:5px;margin-top:5px;width:{max(w, 1.5):.1f}%;background:var(--ac)"></div></div>')
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:26px">Fix im Jahr</span>' + ic("plus", 24) + '</div>'
         f'<div class="big" style="font-size:48px;font-weight:800;margin-top:12px">{eur(FIXSUM * 12)}</div>'
         f'<div class="s" style="font-size:13px">im Jahr fest verplant · {eur(FIXSUM)} im Monat</div>'
         f'<div style="margin-top:14px;border-top:var(--rule) solid var(--line)">{rows}</div>'
         '<div class="s" style="font-size:12.5px;margin-top:10px">Ohne Miete: ' + eur((FIXSUM - 780) * 12) + ' im Jahr.</div></div>' + tab("fix"))
    return screen(u, i)

def fix_frist(u):
    items = [("Handyvertrag", "20.01.2027", 37, "15,00 € · 24 Monate, danach monatlich", True),
             ("Internet", "bis 03.03.2027", 79, "34,99 € · Laufzeit bis 06/2027", False),
             ("Streaming", "jederzeit", None, "12,99 € · monatlich kündbar", False),
             ("Deutschlandticket", "bis 10. des Monats", None, "58,00 € · zum Monatsende", False),
             ("Strom", "6 Wochen zum Monatsende", None, "64,00 € Abschlag", False)]
    out = ""
    for n, d, days, sub, hot in items:
        out += (f'<div class="r" style="gap:14px;padding:12px 0;border-bottom:1px var(--sep) var(--hair)">'
                f'<div style="width:62px;text-align:center;{"background:var(--warn);color:var(--bg);" if hot else "border:var(--rule) solid var(--line);"}border-radius:var(--radius);padding:6px 0">'
                f'<div class="n" style="font-size:22px;font-weight:700;line-height:1">{days if days else "–"}</div><div style="font-size:10px">{"Tage" if days else "frei"}</div></div>'
                f'<div style="flex:1"><div style="font-weight:700">{n}</div><div class="s" style="font-size:12.5px">{sub}</div>'
                f'<div style="font-size:12.5px">Kündigen: {d}</div></div></div>')
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:24px">Kündigungs-Wecker</span>' + ic("bell", 22) + '</div>'
         '<div class="s" style="font-size:13px;margin-top:4px">Sortiert nach der nächsten Frist. Erinnerung 14 Tage vorher.</div>'
         f'<div style="margin-top:8px">{out}</div><div class="r sp" style="margin-top:12px"><span>Fix gesamt</span><b class="n">{eur(FIXSUM)}</b></div></div>' + tab("fix"))
    return screen(u, i)

def fix_wochen(u):
    weeks = [(1, 6), (7, 13), (14, 20), (21, 27), (28, 31)]
    out = ""
    for a, b in weeks:
        fs = [f for f in FIX if a <= f[2] <= b]
        s = sum(f[1] for f in fs)
        now = a <= HEUTE <= b
        names = ", ".join(f"{f[0]} {f[2]}." for f in fs) or "nichts fällig"
        out += (f'<div class="r" style="gap:12px;padding:12px 0;border-bottom:1px var(--sep) var(--hair);{"background:var(--tint);" if now else ""}">'
                f'<span class="n" style="width:64px;font-size:13px;padding-left:6px">{a}.–{b}.</span>'
                f'<div style="flex:1"><div style="height:16px;width:{s / 840 * 100 + 1:.0f}%;background:var(--ac)"></div><div class="s" style="font-size:12px;margin-top:4px">{names}</div></div>'
                f'<span class="n" style="width:80px;text-align:right;font-weight:700">{eur(s)}</span></div>')
    i = (sb() + '<div class="pd" style="padding-top:4px"><div class="r sp"><span class="h" style="font-size:26px">Fix nach Wochen</span>' + ic("plus", 24) + '</div>'
         '<div class="s" style="font-size:13px;margin-top:4px">Wann im Dezember Geld fest abgeht.</div>'
         f'<div style="margin-top:12px;border-top:var(--rule) solid var(--line)">{out}</div>'
         f'<div class="r sp" style="margin-top:12px;font-weight:700"><span>Dezember</span><span class="n">{eur(FIXSUM)}</span></div></div>' + tab("fix"))
    return screen(u, i)


# =================================================================== Bildschirm 7: Profil
def profil_mf(u):
    def grp(items):
        o = ""
        for icn, t in items:
            o += (f'<div class="r" style="gap:12px;padding:10px 0;border-bottom:1px solid var(--hair)">{logo(ic(icn, 18))}<span style="flex:1">{t}</span>{ic("chev", 16)}</div>')
        return f'<div class="k" style="padding-top:2px;padding-bottom:2px">{o}</div>'
    i = (sb() + '<div class="pd" style="padding-top:6px"><span style="font-size:30px;font-weight:700">Mehr</span></div>'
         '<div class="k r" style="gap:14px;margin-top:10px"><span class="o" style="width:54px;height:54px;font-size:20px">NM</span><div style="flex:1">'
         '<b>Nutzerkonto</b><div class="t">name@beispiel.de</div></div>' + ic("chev", 18) + '</div>'
         + grp([("card", "Bankzugänge"), ("bell", "Benachrichtigungen"), ("up", "Plus freischalten")])
         + grp([("lock", "Sicherheit"), ("doc", "Datenschutz"), ("dots", "Hilfe & Kontakt")])
         + '<div style="text-align:center;color:var(--warn);margin-top:8px">Abmelden</div>' + tab_mf("dots"))
    return screen(u, i, MFCSS)

def profil_p1(u):
    def f(lab, val, extra=""):
        return (f'<div style="padding:9px 0;border-bottom:1px var(--sep) var(--hair)"><div class="l">{lab}</div>'
                f'<div class="r sp" style="margin-top:3px"><span style="font-size:16px;font-weight:600">{val}</span>{extra or ic("chev", 16)}</div></div>')
    link = lambda t: f'<div class="r sp hr" style="padding:11px 0"><span>{t}</span>{ic("chev", 16)}</div>'
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("left", 24)}<span class="h" style="font-size:20px">Profil</span><span style="width:24px"></span></div>'
         '<div class="pd" style="margin-top:12px"><div class="h" style="font-size:15px;padding-bottom:6px;border-bottom:var(--rule) solid var(--line)">Mein Monat</div>'
         '<div style="padding:9px 0;border-bottom:1px var(--sep) var(--hair)"><div class="l">Monat beginnt am</div><div class="r sp" style="margin-top:4px">'
         + digits("01", 30, 38, 20) + '<span class="s" style="font-size:12.5px">z. B. Gehaltstag</span></div></div>'
         + f("Geld im Monat", f'<span class="n">{eur(EINKOMMEN)}</span>') + f("Währung · Sprache", "Euro (€) · Deutsch")
         + '<div class="h" style="font-size:15px;margin-top:18px;padding-bottom:6px;border-bottom:var(--rule) solid var(--line)">Meine Daten</div>'
         '<div class="r" style="gap:10px;padding:10px 0;font-size:13.5px">' + ic("lock", 20) + '<span>Alles bleibt auf diesem iPhone. Kein Konto, keine Bank, keine Anmeldung.</span></div>'
         '<div class="r" style="gap:8px"><span class="bx r" style="flex:1;height:44px;justify-content:center;gap:6px;font-weight:600">' + ic("share", 17) + 'Export CSV</span>'
         '<span class="bx r" style="flex:1;height:44px;justify-content:center;gap:6px;font-weight:600">' + ic("doc", 17) + 'Sicherung</span></div>'
         + f("Mit Face ID sperren", "Aus", '<span class="bx" style="width:44px;height:26px;padding:2px"><i style="display:block;width:18px;height:18px;background:var(--ink);border-radius:var(--radius)"></i></span>')
         + '<div class="h" style="font-size:15px;margin-top:18px;padding-bottom:6px;border-bottom:var(--rule) solid var(--line)">Abo</div>'
         '<div style="padding:10px 0;font-size:13.5px"><b>Gratis bleibt:</b> Tippen, Monat, Buchungen, 3 Töpfe, 10 Bons im Monat.<br>'
         '<b>Voll:</b> 7 Tage gratis, dann <span class="n">29,99 €</span>/Jahr oder <span class="n">3,99 €</span>/Monat. Kündbar in den iPhone-Einstellungen.</div>'
         + link("Hilfe") + link("Datenschutz · keine Finanzberatung") + '</div>' + tab("monat"))
    return screen(u, i)

def profil_spalten(u):
    def kv(a, b):
        return f'<div class="r sp hr" style="padding:10px 0"><span class="s">{a}</span><span style="font-weight:600">{b}</span></div>'
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("left", 24)}<span class="h" style="font-size:20px">Profil</span><span style="width:24px"></span></div>'
         '<div class="pd" style="margin-top:14px"><div class="bx" style="padding:14px;background:var(--tint)"><div class="l">Dein Monat in einem Satz</div>'
         f'<div style="font-size:17px;margin-top:6px;line-height:1.4">Monat ab dem <b>1.</b>, <b class="n">{eur(EINKOMMEN)}</b> rein, <b class="n">{eur(FIXSUM)}</b> fix – bleiben <b class="n">{eur(FREI)}</b> für den Alltag.</div>'
         '<div style="margin-top:8px;font-weight:700;border-bottom:1.5px solid var(--ink);display:inline-block">Ändern</div></div>'
         + kv("Währung", "Euro (€)") + kv("Sprache", "Deutsch") + kv("Erinnerung Bon", "20:00 Uhr")
         + '<div class="l" style="margin-top:16px">Daten</div>' + kv("Export", "CSV ›") + kv("Sicherung", "Datei ›") + kv("Speicherort", "nur dieses iPhone")
         + '<div class="l" style="margin-top:16px">Abo</div>' + kv("Monatsrest Voll", "29,99 €/Jahr ›") + kv("Hilfe · Datenschutz", "›") + '</div>' + tab("monat"))
    return screen(u, i)

def profil_abo(u):
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("left", 24)}<span class="h" style="font-size:20px">Profil</span><span style="width:24px"></span></div>'
         '<div class="ac" style="margin:14px 16px 0;padding:16px;border-radius:var(--radius)"><div class="l" style="color:var(--onac);opacity:.8">Monatsrest Voll</div>'
         '<div class="h" style="font-size:24px;margin-top:4px">7 Tage gratis testen</div>'
         '<div style="font-size:13.5px;margin-top:6px">Unbegrenzt Bons, alle Töpfe, Kündigungs-Wecker, Export. Danach 29,99 €/Jahr – oder einfach gratis weiter.</div></div>'
         '<div class="pd" style="margin-top:14px">'
         + "".join(f'<div class="r hr" style="padding:12px 0;gap:12px">{ic(a, 20)}<span style="flex:1">{b}</span><span class="s" style="font-size:13px">{c}</span>{ic("chev", 16)}</div>'
                   for a, b, c in [("fix", "Monatsbeginn", "1."), ("card", "Geld im Monat", eur(EINKOMMEN)), ("doc", "Sprache", "Deutsch"),
                                   ("share", "Export CSV", ""), ("lock", "Sicherung & Face ID", ""), ("dots", "Hilfe", ""), ("shield", "Datenschutz", "")])
         + '<div class="s" style="font-size:12px;margin-top:12px">Keine Finanz- oder Schuldnerberatung. Daten nur auf diesem iPhone.</div></div>' + tab("monat"))
    return screen(u, i)

def profil_blatt(u):
    sec = lambda t, body: (f'<div style="margin-top:14px;border:var(--rule) var(--sep) var(--line);border-radius:var(--radius)">'
                           f'<div class="r sp" style="padding:10px 12px;border-bottom:1px var(--sep) var(--hair)"><span class="h" style="font-size:16px">{t}</span>{ic("chev", 16, 2, "transform:rotate(90deg)")}</div>{body}</div>')
    closed = lambda t, s: (f'<div class="r sp" style="margin-top:8px;padding:12px;border:var(--rule) var(--sep) var(--line);border-radius:var(--radius)">'
                           f'<span class="h" style="font-size:16px">{t}</span><span class="s" style="font-size:12.5px">{s}</span></div>')
    body = "".join(f'<div class="r sp" style="padding:9px 12px;font-size:14px"><span class="s">{a}</span><b>{b}</b></div>'
                   for a, b in [("Monatsbeginn", "1. des Monats"), ("Geld im Monat", eur(EINKOMMEN)), ("Währung", "Euro"), ("Sprache", "Deutsch")])
    i = (sb() + f'<div class="r sp pd" style="padding-top:4px">{ic("left", 24)}<span class="h" style="font-size:20px">Profil</span><span style="width:24px"></span></div>'
         '<div class="pd">' + sec("Monat", body) + closed("Daten & Export", "nur auf diesem iPhone") + closed("Sperre", "Face ID aus")
         + closed("Abo", "gratis · 29,99 €/Jahr") + closed("Hilfe", "Fragen & Antworten") + closed("Datenschutz", "nichts verlässt das iPhone*")
         + '<div class="s" style="font-size:11.5px;margin-top:10px">* außer dem Bon-Foto, wenn du „Bon lesen“ wählst – es wird nicht gespeichert.</div></div>' + tab("monat"))
    return screen(u, i)


# =================================================================== Bewertung und Zusammenstellung
W = {"A": 25, "B": 20, "C": 15, "D": 10, "E": 20, "F": 10}

def bew(A, B, C, D, E, F):
    p = {"A": A, "B": B, "C": C, "D": D, "E": E, "F": F}
    p["summe"] = round(sum(p[k] * W[k] for k in W) / 5, 1)
    return p

MF_TXT = "So macht es der Marktführer (nur Vergleich, wird nie gebaut): "
BILDSCHIRME = [
    ("monat", "Monat (Start)", [
        (monat_mf, "So macht es der Marktführer (Finanzguru Übersicht)", MF_TXT + "Gesamtsaldo der Konten oben, darunter runde weiße Karten für Konten, Prognose-Kurve, Budget-Balken und letzte Umsätze.", "marktfuehrer", bew(3, 4, 3, 5, 1, 4)),
        (monat_p1, "Monatsrest + Tagesstreifen", "Statt Kontostand und Kartenstapel: eine große Monatsrest-Zahl, „pro Tag noch“ in Formular-Kästchen, ein Tagesstreifen mit 31 Tagen und ein breiter Bon-Knopf.", "empfehlung", bew(5, 5, 5, 4, 5, 4)),
        (monat_kassenbuch, "Kassenbuch mit Rest-Treppe", "Statt Karten eine Kassenbuch-Tabelle (Datum · Ausgaben · Rest) und eine fallende Rest-Treppe statt Prognose-Kurve.", "", bew(4, 4, 5, 3, 4, 4)),
        (monat_kalender, "Kalenderblatt mit Füllung", "Statt Konten ein Monatskalender: jedes Tagesfeld füllt sich mit der Tagesausgabe, Fixkosten als Punkt.", "", bew(4, 3, 4, 3, 4, 3)),
        (monat_lineal, "Satz + Geld-Lineal", "Statt Saldo ein ganzer Satz mit riesiger Tageszahl und ein Geld-Lineal (fix · ausgegeben · Rest) über die Breite.", "", bew(5, 4, 4, 3, 4, 4)),
    ]),
    ("tippen", "Ausgabe tippen", [
        (tippen_mf, "So macht es der Marktführer (Money Manager / Bargeldkonto)", MF_TXT + "Formular mit Reitern Einnahme/Ausgabe/Umbuchung, Zeilen Datum, Konto, Kategorie, Betrag, Notiz, dann „Speichern“ – 5–6 Tipps.", "marktfuehrer", bew(2, 4, 4, 5, 1, 4)),
        (tippen_p1, "Betrag in Kästchen, Topf speichert", "Statt Formularzeilen und Speichern-Knopf: Betrag in Kästchen, darunter Töpfe als Liste – ein Tipp auf den Topf speichert (3 Tipps), mit Vorschau „danach pro Tag“.", "empfehlung", bew(5, 5, 5, 4, 5, 4)),
        (tippen_streifen, "Rechenstreifen", "Statt einem Betrag ein Addierstreifen wie an der Kasse: mehrere Beträge, eine Summe, ein Topf.", "", bew(3, 4, 4, 3, 5, 4)),
        (tippen_satz, "Ein Satz", "Statt Feldern schreibt man „6,40 Café Ufer“, die App erkennt Betrag, Topf und Tag als Etiketten.", "", bew(4, 4, 3, 2, 4, 2)),
        (tippen_topfzuerst, "Topf zuerst", "Statt Betrag zuerst wählt man den Topf in einer großen Liste und sieht sofort, was danach übrig ist.", "", bew(4, 4, 4, 3, 4, 4)),
    ]),
    ("bon", "Bon gelesen (KI-Ergebnis)", [
        (bon_mf, "So macht es der Marktführer (Finanzguru Umsatz-Detail)", MF_TXT + "Finanzguru liest keine Bons; nachgezeichnet ist sein Umsatz-Detail: Logo im Kreis, Betrag, Zeilen Kategorie/Buchungstext/Konto, Karten für Vertrag und Beleg.", "marktfuehrer", bew(2, 4, 3, 5, 1, 4)),
        (bon_p1, "Bon neben Ergebnis + Bon-Streifen", "Statt Detailkarte: der gelesene Bon links, rechts jedes Feld mit „sicher“ oder „bitte prüfen“, darunter ein Bon-Streifen nach Posten und ein breiter „Stimmt“-Knopf.", "empfehlung", bew(5, 4, 5, 4, 5, 4)),
        (bon_posten, "Posten abhaken", "Statt einer Kategorie für alles: jeder Posten mit Haken und Topf, daraus zwei Buchungen.", "", bew(3, 4, 5, 3, 4, 4)),
        (bon_foto, "Foto mit Nummern", "Statt Logo und Zeilen: das Foto groß mit nummerierten Fundstellen, darunter dieselben Nummern als Felder.", "", bew(4, 4, 5, 3, 4, 3)),
        (bon_frage, "Eine Frage nach der anderen", "Statt alles auf einmal: drei kurze Fragen nacheinander (Summe, Topf, fertig).", "", bew(3, 5, 4, 3, 4, 4)),
    ]),
    ("buchungen", "Buchungen", [
        (buch_mf, "So macht es der Marktführer (Finanzguru Umsätze)", MF_TXT + "Suchfeld, runde Filter-Chips, je Tag eine weiße Karte mit Logo-Kreisen und Beträgen.", "marktfuehrer", bew(4, 4, 3, 5, 1, 4)),
        (buch_p1, "Tagesblöcke mit Tagesbalken", "Statt Karten mit Logos: große Tageszahl links, Einträge mit Bon/getippt-Marke, unter jedem Tag ein Balken gegen den Tagesplan.", "empfehlung", bew(5, 5, 4, 4, 5, 4)),
        (buch_spalten, "Spaltenbuch", "Statt Karten eine gestreifte Tabelle Tag · Wofür · Topf · Betrag mit Summenzeile.", "", bew(4, 3, 4, 3, 4, 3)),
        (buch_topf, "Nach Topf geordnet", "Statt nach Tag nach Topf gruppiert, mit Summe je Topf.", "", bew(3, 4, 4, 3, 3, 4)),
        (buch_kalender, "Kalender + Tag", "Statt endloser Liste ein Monatskalender mit Tagessummen, darunter der gewählte Tag.", "", bew(3, 3, 4, 3, 4, 3)),
    ]),
    ("toepfe", "Töpfe", [
        (toepfe_mf, "So macht es der Marktführer (Finanzguru Budgets)", MF_TXT + "Ring „Noch verfügbar“ oben, darunter Budgets mit Kreis-Symbol und Fortschrittsbalken, „Budget anlegen“.", "marktfuehrer", bew(4, 4, 3, 5, 1, 4)),
        (toepfe_p1, "Topf-Füllstand nebeneinander", "Statt Ring und Balkenliste: fünf Töpfe als Füllstand (was noch drin ist) nebeneinander, darunter „je Tag“ und Vormonat als Tabelle.", "empfehlung", bew(5, 4, 4, 4, 5, 4)),
        (toepfe_liste, "Balken mit Heute-Strich", "Statt Ring: dicke Balken je Topf mit einem Strich für „heute“ – links davon ist man im Plan.", "", bew(4, 5, 4, 4, 3, 5)),
        (toepfe_umschlag, "Umschläge", "Statt Budgets überlappende Umschläge wie bei der Bargeld-Methode, oben der Restbetrag.", "", bew(3, 4, 4, 3, 4, 3)),
        (toepfe_tabelle, "Monatsvergleich-Tabelle", "Statt Ring eine Tabelle Okt · Nov · Dez je Topf mit Hinweis auf Ausreißer.", "", bew(3, 4, 5, 3, 4, 4)),
    ]),
    ("fix", "Fix (Fixkosten und Verträge)", [
        (fix_mf, "So macht es der Marktführer (Finanzguru Verträge)", MF_TXT + "Summe Fixkosten in Karte, Umschalter Ausgaben/Einnahmen, Vertragsliste mit Logo-Kreisen und „Kündigen“.", "marktfuehrer", bew(4, 4, 3, 5, 1, 4)),
        (fix_p1, "Fixkosten-Kalender", "Statt Logo-Liste ein Monatskalender mit den Abbuchungstagen, darunter „kommt noch“ und „bezahlt“ getrennt, Kündigungsfrist rot.", "empfehlung", bew(5, 4, 5, 4, 5, 4)),
        (fix_jahr, "Jahressumme", "Statt Monatsliste jede Fixkoste mal 12 mit Balken – wie viel im Jahr fest weg ist.", "", bew(3, 4, 5, 3, 4, 4)),
        (fix_frist, "Kündigungs-Wecker", "Statt nach Betrag nach nächster Kündigungsfrist sortiert, Tage bis zur Frist als Feld.", "", bew(4, 4, 5, 3, 4, 4)),
        (fix_wochen, "Fix nach Wochen", "Statt Liste fünf Wochenzeilen mit Balken, wann Geld fest abgeht.", "", bew(3, 4, 4, 3, 4, 4)),
    ]),
    ("profil", "Profil", [
        (profil_mf, "So macht es der Marktführer (Finanzguru Mehr)", MF_TXT + "Nutzerkonto mit E-Mail oben, Gruppen-Karten mit Symbolen im Kreis (Bankzugänge, Benachrichtigungen, Plus), „Abmelden“.", "marktfuehrer", bew(3, 4, 3, 5, 1, 4)),
        (profil_p1, "Formularblatt", "Statt Nutzerkonto und Symbolkreisen: ein Formularblatt mit Monatsbeginn in Kästchen, Datenhinweis „bleibt auf diesem iPhone“, Export als zwei Knöpfe, Abo ehrlich ausgeschrieben.", "empfehlung", bew(5, 5, 5, 4, 5, 4)),
        (profil_spalten, "Monat in einem Satz", "Statt Kontoangaben ein Satz, der den eigenen Monat zusammenfasst, darunter schlichte Zeilen.", "", bew(4, 4, 5, 3, 4, 3)),
        (profil_abo, "Abo oben", "Statt Konto oben das Abo-Angebot als farbiger Block, darunter Einstellungen mit Symbolen.", "", bew(3, 4, 3, 4, 3, 4)),
        (profil_blatt, "Aufklappbare Abschnitte", "Statt Kartengruppen aufklappbare Abschnitte mit Kurzstand rechts.", "", bew(4, 4, 4, 3, 3, 4)),
    ]),
]

ABSTAND = {
    "monat": ({"farbe": "anders", "schrift": "anders", "formen": "anders", "symbole": "anders", "start": "anders", "wortwahl": "anders"},
              {"a": "anders", "b": "anders", "c": "anders", "d": "anders", "e": "anders", "f": "gleich"},
              ["Große Monatsrest-Zahl mit „pro Tag noch“ in Formular-Kästchen (statt Kontostand)",
               "Tagesstreifen: 31 Säulen, eine je Tag, Fläche = Tagesausgabe gegen gestrichelten Tagesplan, Zukunft schraffiert"]),
    "tippen": ({"farbe": "anders", "schrift": "anders", "formen": "anders", "symbole": "anders", "start": "anders", "wortwahl": "anders"},
               {"a": "anders", "b": "anders", "c": "anders", "d": "anders", "e": "anders", "f": "anders"}, []),
    "bon": ({"farbe": "anders", "schrift": "anders", "formen": "anders", "symbole": "anders", "start": "anders", "wortwahl": "anders"},
            {"a": "anders", "b": "anders", "c": "anders", "d": "anders", "e": "anders", "f": "anders"}, []),
    "buchungen": ({"farbe": "anders", "schrift": "anders", "formen": "anders", "symbole": "anders", "start": "anders", "wortwahl": "gleich"},
                  {"a": "anders", "b": "gleich", "c": "anders", "d": "gleich", "e": "anders", "f": "gleich"}, []),
    "toepfe": ({"farbe": "anders", "schrift": "anders", "formen": "anders", "symbole": "anders", "start": "anders", "wortwahl": "anders"},
               {"a": "anders", "b": "anders", "c": "anders", "d": "anders", "e": "anders", "f": "gleich"}, []),
    "fix": ({"farbe": "anders", "schrift": "anders", "formen": "anders", "symbole": "anders", "start": "anders", "wortwahl": "anders"},
            {"a": "anders", "b": "anders", "c": "anders", "d": "anders", "e": "anders", "f": "gleich"}, []),
    "profil": ({"farbe": "anders", "schrift": "anders", "formen": "anders", "symbole": "anders", "start": "anders", "wortwahl": "anders"},
               {"a": "anders", "b": "anders", "c": "gleich", "d": "anders", "e": "anders", "f": "anders"}, []),
}
AUFBAU_TXT = {"a": "Hauptelement", "b": "Anordnung", "c": "Diagrammart", "d": "Hauptknöpfe", "e": "Gruppierung", "f": "Aufteilung"}


def build():
    out = {"app": "Monatsrest", "stand": "14.12.2026", "leitbild": "Finanzguru (Aufbau), Money Manager (Hand-Eingabe)",
           "gewichte": W, "summe_formel": "Σ Punkte × Gewicht / 5 (höchstens 100)",
           "stile": STILE, "bildschirme": []}
    for key, titel, vs in BILDSCHIRME:
        varr = []
        for n, (fn, name, text, marke, b) in enumerate(vs, 1):
            html = fn(f"{key[:3]}{n}")
            if len(html.encode()) > 8600:
                print("ZU GROSS", key, n, len(html.encode()))
            varr.append({"name": name, "text": text, "html": html, "marke": marke, "bewertung": b,
                         "bild": f"Apps/Monatsrest/entwuerfe/bilder/{key}-{n}.jpg"})
        s, a, mk = ABSTAND[key]
        ab = {"sichtbar": s, "sichtbar_anders": f"{sum(v == 'anders' for v in s.values())}/6",
              "aufbau": a, "aufbau_anders": f"{sum(v == 'anders' for v in a.values())}/6", "markenzeichen": mk,
              "bild": f"Apps/Monatsrest/entwuerfe/bilder/{key}-grau-platz1-vs-marktfuehrer.jpg"}
        out["bildschirme"].append({"key": key, "titel": titel, "varianten": varr, "abstand": ab})
    with open(os.path.join(HERE, "entwuerfe.json"), "w", encoding="utf-8") as fh:
        json.dump(out, fh, ensure_ascii=False, indent=1)
    write_index(out)
    write_bewertung(out)
    for b in out["bildschirme"]:
        print(b["key"], [len(v["html"].encode()) for v in b["varianten"]])


def write_index(d):
    links = "".join(s["fonts"] for s in d["stile"])
    emp = next(i for i, s in enumerate(d["stile"]) if s["marke"] == "empfehlung")
    btns = ""
    for i, s in enumerate(d["stile"]):
        v = s["vars"]
        btns += (f'<button data-i="{i}" style="--b:{v["--bg"]};--a:{v["--ac"]};--k:{v["--ink"]}"><i></i><span><b>{s["name"]}</b>'
                 f'{" · Empfehlung" if s["marke"] else ""}<br><small>{s["inspiration"]}</small></span></button>')
    secs = ""
    for b in d["bildschirme"]:
        cards = ""
        for n, v in enumerate(b["varianten"], 1):
            badge = {"marktfuehrer": '<em class="mf">Marktführer · nur Vergleich</em>', "empfehlung": '<em class="p1">Platz 1 · Empfehlung</em>'}.get(v["marke"], "")
            bw = v["bewertung"]
            cards += (f'<figure class="{v["marke"]}"><div class="ph"><div class="sc">{v["html"]}</div></div><figcaption>{badge}<b>{n}. {v["name"]}</b>'
                      f'<p>{v["text"]}</p><p class="bw">A {bw["A"]} · B {bw["B"]} · C {bw["C"]} · D {bw["D"]} · E {bw["E"]} · F {bw["F"]} = <b>{bw["summe"]}</b></p></figcaption></figure>')
        ab = b["abstand"]
        secs += (f'<section><h2>{b["titel"]}</h2><p class="ab">Abstand Platz 1 zum Marktführer: sichtbar {ab["sichtbar_anders"]}, Aufbau {ab["aufbau_anders"]}'
                 f'{(" · Markenzeichen: " + "; ".join(ab["markenzeichen"])) if ab["markenzeichen"] else ""}</p><div class="row">{cards}</div></section>')
    styles_js = json.dumps([s["vars"] for s in d["stile"]], ensure_ascii=False)
    html = f"""<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Monatsrest – Entwürfe</title>{links}
<style>
:root{{--p-bg:#F4F4F2;--p-ink:#17171A;--p-sub:#66666E;--p-line:#D9D9DE}}
body{{margin:0;background:var(--p-bg);color:var(--p-ink);font:15px/1.45 system-ui,sans-serif}}
header{{position:sticky;top:0;z-index:5;background:var(--p-bg);border-bottom:1px solid var(--p-line);padding:12px 16px}}
h1{{font-size:20px;margin:0 0 8px}} h2{{font-size:22px;margin:28px 0 4px}}
.st{{display:flex;gap:8px;overflow-x:auto;padding-bottom:4px}}
.st button{{display:flex;gap:8px;align-items:flex-start;text-align:left;min-width:220px;max-width:260px;border:1.5px solid var(--p-line);background:#fff;padding:8px;border-radius:6px;cursor:pointer;font:inherit;font-size:13px;color:var(--p-ink)}}
.st button.on{{border-color:var(--p-ink);box-shadow:inset 0 0 0 1px var(--p-ink)}}
.st i{{flex:none;width:30px;height:30px;background:linear-gradient(90deg,var(--b) 0 50%,var(--a) 50%);border:1px solid var(--k)}}
.st small{{color:var(--p-sub)}}
main{{padding:0 16px 60px}} .ab{{color:var(--p-sub);margin:0 0 10px;max-width:900px}}
.row{{display:flex;gap:18px;overflow-x:auto;padding-bottom:10px}}
figure{{margin:0;flex:none;width:254px}} .ph{{width:254px;height:550px;overflow:hidden;border:1px solid var(--p-line);border-radius:4px;background:#fff}}
.sc{{transform:scale(.6513);transform-origin:0 0;width:390px}}
figure.empfehlung .ph{{outline:3px solid var(--p-ink);outline-offset:2px}}
figcaption{{font-size:13px;padding-top:8px}} figcaption p{{margin:4px 0;color:var(--p-sub)}} .bw{{font-variant-numeric:tabular-nums}}
em{{display:table;font-style:normal;font-size:11px;font-weight:700;padding:2px 6px;margin-bottom:4px;text-transform:uppercase;letter-spacing:.06em}}
em.mf{{background:#E4E4E8;color:#333}} em.p1{{background:var(--p-ink);color:#fff}}
@media (prefers-color-scheme:dark){{:root:not([data-theme=light]){{--p-bg:#141416;--p-ink:#EDEDEF;--p-sub:#A0A0A8;--p-line:#33333A}} :root:not([data-theme=light]) .st button{{background:#1E1E22}} :root:not([data-theme=light]) em.p1{{color:#141416}}}}
</style></head><body>
<header><h1>Monatsrest · 7 Bildschirme × 5 Entwürfe</h1><div class="st">{btns}</div></header>
<main id="m">{secs}</main>
<script>
const S={styles_js};const m=document.getElementById('m');const bs=[...document.querySelectorAll('.st button')];
function pick(i){{Object.entries(S[i]).forEach(([k,v])=>m.style.setProperty(k,v));bs.forEach((b,j)=>b.classList.toggle('on',j==i));try{{localStorage.setItem('mr-stil',i)}}catch(e){{}}}}
bs.forEach(b=>b.onclick=()=>pick(+b.dataset.i));let s={emp};try{{const x=localStorage.getItem('mr-stil');if(x!==null)s=+x}}catch(e){{}}pick(s);
</script></body></html>"""
    with open(os.path.join(HERE, "index.html"), "w", encoding="utf-8") as fh:
        fh.write(html)


BEGRUENDUNG = {
    "monat": "Hauptaufgabe ohne Tipp: Monatsrest und „pro Tag noch“ stehen ganz oben, der Tagesstreifen zeigt sofort, an welchen Tagen es zu viel war; "
             "Bon-Knopf breit am Daumen. Ehrlich: die Rechnung (rein − fix − ausgegeben) steht in einer Zeile darunter. Beide Markenzeichen sichtbar.",
    "tippen": "3 Tipps (＋, Betrag, Topf) statt 5–6; kein Speichern-Knopf, der Topf-Tipp speichert. Vorschau „danach pro Tag“ macht die Folge sichtbar.",
    "bon": "Bon und Ergebnis nebeneinander: man prüft am Original. Jedes Feld sagt „sicher“ oder „bitte prüfen“, gebucht wird erst mit „Stimmt“; "
           "Bon-Streifen zeigt, welcher Posten in welchen Topf fällt.",
    "buchungen": "Tagesblöcke mit großer Tageszahl und Tagesbalken gegen den Plan – man sieht in der Liste, welcher Tag teuer war; Bon/getippt als Marke. "
                 "Aufbau bleibt eine Liste nach Tag (vertraut), deshalb nur 3/6 Aufbau-Unterschiede (Mindestmaß erfüllt).",
    "toepfe": "Füllstand zeigt, was noch drin ist (nicht, was weg ist) – passt zum Wort „Topf“; darunter „je Tag“ und Vormonat ohne Ring.",
    "fix": "Kalender der Abbuchungstage beantwortet „wann geht was ab?“; getrennt „kommt noch“/„bezahlt“, Kündigungsfrist hervorgehoben, Vorschläge zum Eintragen.",
    "profil": "Formularblatt statt Konto: Monatsbeginn in Kästchen, Datenhinweis „bleibt auf diesem iPhone“, Abo mit Preis und Gratis-Umfang ausgeschrieben.",
}

def write_bewertung(d):
    L = ["# Monatsrest – Bewertung der Entwürfe", "",
         "Stand 14.12.2026 · Gewichte A25 B20 C15 D10 E20 F10 (Nachtrag 17:15), Summe = Σ Punkte × Gewicht / 5 (höchstens 100).",
         "A Hauptaufgabe schnell · B lesbar · C ehrlich · D vertrauter Ablauf · E eigenständig/kein KI-Look · F baubar (8 Sprachen, große Schrift, kleine iPhones).",
         "Bewerter: Claude (App-Chat). Zweitprüfer ohne Vorwissen und Astra-Runden (Nachträge 17:45/18:35) stehen noch aus.",
         "Bilder im Empfehlungs-Stil „Überweisungsträger“: `bilder/<bildschirm>-<1..5>.jpg`; Graustufen-Vergleich: `bilder/<bildschirm>-grau-platz1-vs-marktfuehrer.jpg`.", ""]
    for b in d["bildschirme"]:
        ab = b["abstand"]
        L += [f"## {b['titel']}", "", "| Nr | Variante | Marke | A | B | C | D | E | F | Summe |", "|---|---|---|---|---|---|---|---|---|---|"]
        for n, v in enumerate(b["varianten"], 1):
            w = v["bewertung"]
            mk = {"marktfuehrer": "Marktführer (nur Vergleich)", "empfehlung": "**Platz 1**"}.get(v["marke"], "")
            L.append(f"| {n} | {v['name']} | {mk} | {w['A']} | {w['B']} | {w['C']} | {w['D']} | {w['E']} | {w['F']} | {w['summe']} |")
        s = ", ".join(f"{k} {v}" for k, v in ab["sichtbar"].items())
        a = ", ".join(f"{k} ({AUFBAU_TXT[k]}) {v}" for k, v in ab["aufbau"].items())
        L += ["", f"**Abstand Platz 1 ↔ Marktführer:** sichtbar {ab['sichtbar_anders']} ({s}); Aufbau {ab['aufbau_anders']} ({a}).",
              f"**Begründung Platz 1:** {BEGRUENDUNG[b['key']]}"]
        if ab["markenzeichen"]:
            L.append("**Markenzeichen Start:** " + " · ".join(ab["markenzeichen"]))
        L.append("")
    L += ["## Hinweise", "",
          "- Die Marktführer-Nachzeichnung nutzt dieselben Stil-Werte (Farbe/Schrift) wie alle Entwürfe, damit die Stilwahl alles umfärbt. "
          "Der echte Marktführer hat Petrol/Dunkelblau und Systemschrift; „Schrift“ und „Farbe“ zählen deshalb als anders.",
          "- Buchungen erreicht Aufbau nur 3/6 (Liste nach Tag bleibt bewusst vertraut); das ist das Mindestmaß nach Nachtrag 17:30.",
          "- KI-Look-Prüfung (18:15 B): keine 2×2-Kacheln, keine Symbole im Farbkreis (nur in der Nachzeichnung), kein Ring als Hauptelement "
          "(nur Nachzeichnung Töpfe), keine Verläufe, keine Emoji, keine Begrüßung, keine zentrierten Leerzustände.", ""]
    with open(os.path.join(HERE, "bewertung.md"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(L))


if __name__ == "__main__":
    build()
