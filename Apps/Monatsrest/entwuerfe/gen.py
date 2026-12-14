# -*- coding: utf-8 -*-
"""Monatsrest – Entwurfsrunde 2 „leicht und modern“ (Auftrag Inhaber 14.12.2026).

Erzeugt: entwuerfe.json (4 Grundstile, 7 Bildschirme × 5 Varianten, Bewertung, Abstand), index.html (Stilwechsel per Klick),
stile.html (alle Grundstile am Start) und bewertung.md. Alle Farben/Schriften/Radien nur über CSS-Variablen.
Aufruf: python3 gen.py && python3 pruefe_hintergrund.py && node render.js
Vorige Runde („Überweisungsträger“): alt/.
"""
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))

# =================================================================== Beispieldaten (eine Geschichte für alle Bildschirme)
EINKOMMEN = 2340.00
FIX = [  # Name, Betrag/Monat, Tag, Rhythmus, Hinweis
    ("Miete", 780.00, 1, "monatlich", "Wohnung Lindenstraße"),
    ("Deutschlandticket", 58.00, 1, "monatlich", "kündbar zum Monatsende"),
    ("Internet", 34.99, 3, "monatlich", "Laufzeit bis 06/2027"),
    ("Strom", 64.00, 15, "monatlich", "Abschlag, Abrechnung im Mai"),
    ("Streaming", 12.99, 18, "monatlich", "monatlich kündbar"),
    ("Handyvertrag", 15.00, 20, "monatlich", "kündigen bis 20.01.2027"),
    ("Haftpflicht", 6.20, 1, "jährlich 74,40 €", "monatlich zurückgelegt"),
]
FIXSUM = round(sum(f[1] for f in FIX), 2)            # 971,18
FREI = round(EINKOMMEN - FIXSUM, 2)                  # 1.368,82
TAGE, HEUTE = 31, 14
TAG_AUSG = [12.40, 61.80, 0, 23.15, 88.60, 41.20, 9.90, 0, 54.30, 18.75, 142.45, 33.10, 27.85, 18.40]
AUSG = round(sum(TAG_AUSG), 2)                       # 531,90
REST = round(FREI - AUSG, 2)                         # 836,92
RESTTAGE = TAGE - HEUTE + 1                          # 18
PROTAG = round(REST / RESTTAGE, 2)                   # 46,50
PLAN = round(FREI / TAGE, 2)                         # 44,16
WT = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]
def wtag(d):  # 1.12.2026 ist ein Dienstag
    return WT[d % 7]
TOEPFE = [  # Name, Topf, ausgegeben, November
    ("Lebensmittel", 420, 268.35, 402.10),
    ("Ausgehen", 120, 96.50, 131.00),
    ("Haushalt", 150, 112.80, 64.30),
    ("Drogerie", 50, 31.20, 47.85),
    ("Kleidung", 80, 0.00, 59.90),
]
TOPFSUM = sum(t[1] for t in TOEPFE)
TOPF_REST = {t[0]: t[1] - t[2] for t in TOEPFE}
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


# =================================================================== Grundstile (leicht, hell, kühl)
def fonts(q):
    return f'<link href="https://fonts.googleapis.com/css2?{q}&display=swap" rel="stylesheet">'

KEYS = ["--bg", "--surf", "--ink", "--sub", "--mute", "--hair", "--line", "--ac", "--acsoft", "--onac", "--btn", "--onbtn",
        "--warn", "--ok", "--bar", "--over", "--r", "--rs", "--sh", "--font", "--font-head", "--font-num", "--wbig", "--whead", "--wnum"]

def V(*vals):
    return dict(zip(KEYS, vals))

SH = "0 1px 2px rgba(17,20,28,.04),0 6px 20px rgba(17,20,28,.06)"
STILE = [
    {
        "key": "fruehlicht", "name": "Frühlicht",
        "inspiration": "Ein frisch gestrichenes, weißes Bad im Morgenlicht: kühle Fliesenfugen, sonst nichts – und eine Mohnblüte auf dem Fensterbrett.",
        "schrift": "Onest 300/500 (Zahlen, Titel) + Figtree 400/500/600 (Text)",
        "text": "Reines Weiß, kühles Fugengrau für die wenigen Flächen, Mohn-Koralle nur für „über Plan“ und den Heute-Punkt; "
                "Hauptknopf schwarz (Tinte), große Zahlen in Onest 300. Gegenteil des Marktführers (Petrol, weiße Karten auf Grau, Logos im Kreis).",
        "vars": V("#FFFFFF", "#F4F5F7", "#15171C", "#5F6470", "#9A9FA9", "#E8EAEE", "#D5D8DE", "#FF5A3C", "#FFE7E1", "#FFFFFF",
                  "#15171C", "#FFFFFF", "#E5432A", "#1F8A5B", "#CDD1D8", "#FF5A3C", "20px", "12px", SH,
                  "'Figtree', sans-serif", "'Onest', sans-serif", "'Onest', sans-serif", "300", "500", "400"),
        "dark": V("#0E0F12", "#1A1C21", "#F2F3F5", "#A3A8B2", "#6C717B", "#26292F", "#343841", "#FF6E52", "#3A1E18", "#0E0F12",
                  "#F2F3F5", "#0E0F12", "#FF6E52", "#4CC08A", "#3A3E47", "#FF6E52", "20px", "12px", "none",
                  "'Figtree', sans-serif", "'Onest', sans-serif", "'Onest', sans-serif", "300", "500", "400"),
        "fonts": fonts("family=Onest:wght@300;400;500;600&family=Figtree:wght@400;500;600"),
        "marke": "empfehlung",
    },
    {
        "key": "glashaus", "name": "Glashaus",
        "inspiration": "Ein Gewächshaus an einem bedeckten Tag: kühles Hellgrau durch Glas, dünne Metallsprossen, frisches Blattgrün.",
        "schrift": "Red Hat Display 300/500 (Zahlen, Titel) + Red Hat Text 400/500 (Text)",
        "text": "Kühles Hellgrau als Grund, weiße Flächen ohne Schatten, Blattgrün (kein Petrol: Farbton 145°) für „im Plan“ und Hauptknopf. "
                "Feine 1-px-Sprossen als Gliederung.",
        "vars": V("#F2F4F6", "#FFFFFF", "#121815", "#5A635E", "#97A09B", "#E1E5E8", "#CED4D8", "#1E9E52", "#E2F3E8", "#FFFFFF",
                  "#1E9E52", "#FFFFFF", "#D9472B", "#1E9E52", "#C5CCC8", "#D9472B", "18px", "12px", "none",
                  "'Red Hat Text', sans-serif", "'Red Hat Display', sans-serif", "'Red Hat Display', sans-serif", "300", "500", "400"),
        "dark": V("#0F1211", "#1A1F1C", "#EEF2EF", "#A0A9A4", "#6B746F", "#262C29", "#333A36", "#3CC273", "#173322", "#0F1211",
                  "#3CC273", "#0F1211", "#FF6E52", "#3CC273", "#3A423E", "#FF6E52", "18px", "12px", "none",
                  "'Red Hat Text', sans-serif", "'Red Hat Display', sans-serif", "'Red Hat Display', sans-serif", "300", "500", "400"),
        "fonts": fonts("family=Red+Hat+Display:wght@300;400;500;600&family=Red+Hat+Text:wght@400;500;600"),
        "marke": "",
    },
    {
        "key": "himbeere", "name": "Himbeerluft",
        "inspiration": "Ein weißer Joghurtbecher mit einem Löffel Himbeermark: viel Weiß, ein einziger kräftiger Farbtupfer.",
        "schrift": "Bricolage Grotesque 300/500 (Zahlen, Titel) + Albert Sans 400/500/600 (Text)",
        "text": "Weiß mit kühlem Grau, Himbeere als einzige Farbe (Hauptknopf, Heute, über Plan), Bricolage Grotesque in 300 gibt den Zahlen "
                "eigenen Charakter ohne Gewicht.",
        "vars": V("#FFFFFF", "#F5F5F8", "#17151C", "#615E69", "#9E9BA6", "#EAE9EF", "#D8D6DE", "#E2336B", "#FCE6EE", "#FFFFFF",
                  "#E2336B", "#FFFFFF", "#E2336B", "#2A8C5F", "#D3D1DA", "#E2336B", "22px", "14px", SH,
                  "'Albert Sans', sans-serif", "'Bricolage Grotesque', sans-serif", "'Bricolage Grotesque', sans-serif", "300", "500", "400"),
        "dark": V("#100F13", "#1C1B21", "#F3F2F6", "#A9A6B1", "#706D78", "#28262E", "#36343D", "#FF5C8F", "#3A1726", "#100F13",
                  "#FF5C8F", "#100F13", "#FF5C8F", "#4CC08A", "#3C3A43", "#FF5C8F", "22px", "14px", "none",
                  "'Albert Sans', sans-serif", "'Bricolage Grotesque', sans-serif", "'Bricolage Grotesque', sans-serif", "300", "500", "400"),
        "fonts": fonts("family=Bricolage+Grotesque:wght@300;400;500;600&family=Albert+Sans:wght@400;500;600"),
        "marke": "",
    },
    {
        "key": "kobaltluft", "name": "Kobaltluft",
        "inspiration": "Ein Notizblock mit Millimeterpapier-Grau und ein Kobalt-Fineliner: technisch, sehr fein, sehr hell.",
        "schrift": "Geist 200/400 (Zahlen, Titel) + Instrument Sans 400/500/600 (Text)",
        "text": "Kühles Fast-Weiß, Kobalt (nicht Ultramarin/Archivo, nicht Petrol) nur für Markierungen, Geist in 200 für sehr leichte große "
                "Zahlen; Hauptknopf in Kobalt, „über Plan“ in Ziegelrot.",
        "vars": V("#F7F8FA", "#FFFFFF", "#0E1422", "#59606E", "#979DAA", "#E4E7EC", "#D0D5DD", "#2F5BEA", "#E6ECFD", "#FFFFFF",
                  "#2F5BEA", "#FFFFFF", "#D9472B", "#1F8A5B", "#C9CED8", "#D9472B", "16px", "10px", SH,
                  "'Instrument Sans', sans-serif", "'Geist', sans-serif", "'Geist', sans-serif", "200", "500", "400"),
        "dark": V("#0B0E14", "#161A22", "#EEF1F6", "#A1A8B5", "#6A7180", "#232835", "#313746", "#6E8DFF", "#18234A", "#0B0E14",
                  "#6E8DFF", "#0B0E14", "#FF6E52", "#4CC08A", "#363C4A", "#FF6E52", "16px", "10px", "none",
                  "'Instrument Sans', sans-serif", "'Geist', sans-serif", "'Geist', sans-serif", "200", "500", "400"),
        "fonts": fonts("family=Geist:wght@200;300;400;500&family=Instrument+Sans:wght@400;500;600"),
        "marke": "",
    },
]

# =================================================================== Bausteine
P = {
    "monat": "M5 19V12M9.5 19V7M14 19V14M18.5 19V9",
    "buch": "M5 7h14M5 12h14M5 17h9",
    "topf": "M8 4h8M9 4v3L7 9.5V19a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1V9.5L15 7V4M7 14h10",
    "fix": "M5 6h14v13H5zM5 10h14M9 3.5v4M15 3.5v4",
    "plus": "M12 5v14M5 12h14",
    "pers": "M12 11.5a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7zM5.5 20c.8-3.4 3.4-5 6.5-5s5.7 1.6 6.5 5",
    "cam": "M4 8.5h3.2L9 6h6l1.8 2.5H20V19H4zM12 16.5a3.2 3.2 0 1 0 0-6.4 3.2 3.2 0 0 0 0 6.4z",
    "search": "M10.8 17a6.2 6.2 0 1 0 0-12.4 6.2 6.2 0 0 0 0 12.4zM19.5 19.5l-4.3-4.3",
    "chev": "M10 7l5 5-5 5", "left": "M14.5 6.5L9 12l5.5 5.5", "down": "M7 10l5 5 5-5",
    "x": "M7 7l10 10M17 7 7 17", "check": "M6 12.5l4 4L18 8",
    "back": "M20 7H9.5L5 12l4.5 5H20zM12 10l4 4M16 10l-4 4",
    "home": "M5 11l7-6 7 6v8H5z", "doc": "M7 4h7l4 4v12H7zM14 4v4h4", "pie": "M12 4v8h8A8 8 0 1 1 12 4z",
    "shield": "M12 4l7 2.5v5c0 4.5-3.2 7.2-7 8.5-3.8-1.3-7-4-7-8.5v-5z", "dots": "M6 12h.01M12 12h.01M18 12h.01",
    "bell": "M7 16v-4.5a5 5 0 0 1 10 0V16l1.5 1.5h-13zM10.5 20h3", "pen": "M5 19h3.5L18 9.5 14.5 6 5 15.5z",
    "lock": "M7 11h10v8H7zM9.5 11V8.5a2.5 2.5 0 0 1 5 0V11", "share": "M12 4v11M8 8l4-4 4 4M6 13v6h12v-6",
    "card": "M4 7h16v11H4zM4 10.5h16", "bon": "M7 4h10v16l-1.7-1.2L13.6 20 12 18.8 10.4 20l-1.7-1.2L7 20zM9.5 8.5h5M9.5 12h5",
    "filter": "M5 7h14M8 12h8M10.5 17h3", "flash": "M13 4L6 13h5l-1 7 7-9h-5z", "sun": "M12 8v8M8 12h8",
}

def ic(n, s=20, w=1.5, st=""):
    style = f' style="{st}"' if st else ""
    return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" stroke="currentColor" stroke-width="{w}"{style}><path d="{P[n]}"/></svg>'

BASE = (".§{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);"
        "font:400 15px/1.4 var(--font);box-sizing:border-box;text-align:left;-webkit-font-smoothing:antialiased}"
        ".§ *{box-sizing:border-box;margin:0}"
        ".§ svg{fill:none;stroke-linecap:round;stroke-linejoin:round;flex:none;display:block}"
        ".§ .h{font-family:var(--font-head);font-weight:var(--whead);letter-spacing:-.02em;line-height:1.1}"
        ".§ .big{font-family:var(--font-num);font-weight:var(--wbig);letter-spacing:-.045em;line-height:1;font-variant-numeric:tabular-nums;white-space:nowrap}"
        ".§ .n{font-family:var(--font-num);font-weight:var(--wnum);font-variant-numeric:tabular-nums;white-space:nowrap;letter-spacing:-.01em}"
        ".§ .s{color:var(--sub)}.§ .m{color:var(--mute)}"
        ".§ .lab{font-size:13px;color:var(--sub);font-weight:500}"
        ".§ .r{display:flex;align-items:center}.§ .sp{justify-content:space-between}"
        ".§ .hr{border-bottom:1px solid var(--hair)}"
        ".§ .pnl{background:var(--surf);border-radius:var(--r)}"
        ".§ .btn{display:flex;align-items:center;justify-content:center;gap:8px;height:52px;border-radius:999px;background:var(--btn);color:var(--onbtn);font-weight:500;font-size:16px}"
        ".§ .gh{display:flex;align-items:center;justify-content:center;gap:8px;height:52px;border-radius:999px;border:1px solid var(--line);font-weight:500;font-size:16px}"
        ".§ .pill{display:inline-flex;align-items:center;gap:6px;padding:6px 12px;border-radius:999px;border:1px solid var(--line);font-size:14px;white-space:nowrap}"
        ".§ .pill.on{background:var(--ink);color:var(--bg);border-color:var(--ink)}"
        ".§ .sb{display:flex;justify-content:space-between;align-items:center;padding:14px 28px 6px;font:600 15px var(--font)}"
        ".§ .tb{position:absolute;left:0;right:0;bottom:0;height:83px;background:var(--bg);border-top:1px solid var(--hair);display:flex;padding:0 8px}"
        ".§ .tb>div{flex:1;font-size:10.5px;color:var(--mute);display:flex;flex-direction:column;align-items:center;gap:3px;padding-top:9px;font-weight:500}"
        ".§ .tb .on{color:var(--ink)}"
        ".§ .pd{padding-left:20px;padding-right:20px}"
        ".§ .dot{width:6px;height:6px;border-radius:50%;flex:none;display:inline-block}")


def sb():
    return ('<div class="sb"><span>9:41</span><svg width="48" height="12" viewBox="0 0 48 12" stroke="currentColor" stroke-width="1.6"><path d="M2 11V8M6 11V6M10 11V4M14 11V2"/>'
            '<rect x="22" y="1.5" width="20" height="9" rx="2.5" stroke-width="1"/><path d="M44.5 4.5v3" stroke-width="1"/><rect x="24" y="3.5" width="14" height="5" rx="1" fill="currentColor" stroke="none"/></svg></div>')

def tab(act):
    items = [("monat", "Monat"), ("buch", "Buchungen"), None, ("topf", "Töpfe"), ("fix", "Fix")]
    o = ""
    for it in items:
        if it is None:
            o += ('<div style="padding-top:6px"><span style="width:52px;height:40px;border-radius:14px;background:var(--btn);color:var(--onbtn);'
                  f'display:flex;align-items:center;justify-content:center">{ic("plus", 22, 1.8)}</span></div>')
            continue
        o += f'<div class="{"on" if it[0] == act else ""}">{ic(it[0], 24, 1.5)}<span>{it[1]}</span></div>'
    return f'<div class="tb">{o}</div>'

def head(title, right="", sub=""):
    s = f'<div class="s" style="font-size:13px;margin-top:2px">{sub}</div>' if sub else ""
    return (f'<div class="r sp pd" style="padding-top:8px;align-items:flex-start"><div><div class="h" style="font-size:28px">{title}</div>{s}</div>{right}</div>')

def round_btn(icon, size=38):
    return (f'<span class="r" style="width:{size}px;height:{size}px;border-radius:50%;border:1px solid var(--line);justify-content:center">{ic(icon, 20)}</span>')

def screen(uid, inner, css=""):
    st = (BASE + css).replace("§", uid)
    return f'<div class="{uid}"><style>{st}</style>{inner}</div>'


# ---------- Tagesstreifen (Markenzeichen 1): feine Säulen je Tag gegen gestrichelten Tagesplan
def strip(h=72, w=7, gap=4, labels=True, thin=False):
    mid = h * .5
    o = ""
    for d in range(1, TAGE + 1):
        x = (d - 1) * (w + gap)
        if d <= HEUTE:
            v = TAG_AUSG[d - 1]
            hh = max(min(v / PLAN * mid, h), 2)
            col = "var(--over)" if v > PLAN else ("var(--ink)" if d == HEUTE else "var(--bar)")
            o += f'<rect x="{x}" y="{h - hh:.1f}" width="{w}" height="{hh:.1f}" rx="{w / 2}" fill="{col}"/>'
        else:
            hz = PROTAG / PLAN * mid
            o += f'<rect x="{x + .5}" y="{h - hz + .5:.1f}" width="{w - 1}" height="{hz - 1:.1f}" rx="{(w - 1) / 2}" fill="none" stroke="var(--line)" stroke-width="1"/>'
    W = TAGE * (w + gap) - gap
    o += f'<line x1="0" x2="{W}" y1="{h - mid}" y2="{h - mid}" stroke="var(--sub)" stroke-width="1" stroke-dasharray="2 3"/>'
    tx = (HEUTE - 1) * (w + gap) + w / 2
    o += f'<circle cx="{tx}" cy="{h + 8}" r="2.5" fill="var(--ac)"/>'
    lab = ""
    if labels:
        for d in (1, 7, 14, 21, 28, 31):
            x = (d - 1) * (w + gap) + w / 2
            fw = 600 if d == HEUTE else 400
            lab += f'<text x="{x}" y="{h + 26}" text-anchor="middle" font-size="11" font-weight="{fw}" fill="var(--{"ink" if d == HEUTE else "mute"})" style="font-family:var(--font)">{d}.</text>'
    return f'<svg width="{W}" height="{h + (30 if labels else 12)}" viewBox="0 0 {W} {h + (30 if labels else 12)}" style="overflow:visible">{o}{lab}</svg>'


# ---------- Topf als Glas mit Heute-Strich (Markenzeichen 2), fein gezeichnet
def jar(w, h, rest_ratio, today_ratio, warn=False, fill="color-mix(in srgb,var(--ink) 7%,var(--bg))", edge="var(--ink)"):
    neck = h * .12
    body_top = neck + 6
    path = (f"M{w * .22} 1 H{w * .78} M{w * .26} 1 V{neck} Q{w * .26} {body_top} {w * .1} {body_top + 4} Q2 {body_top + 7} 2 {body_top + 18} "
            f"V{h - 10} Q2 {h - 1} 12 {h - 1} H{w - 12} Q{w - 2} {h - 1} {w - 2} {h - 10} V{body_top + 18} Q{w - 2} {body_top + 7} {w * .9} {body_top + 4} "
            f"Q{w * .74} {body_top} {w * .74} {neck} V1")
    inner_top = body_top + 10
    ih = h - 1 - inner_top
    fh = ih * max(min(rest_ratio, 1), 0)
    ty = h - 1 - ih * today_ratio
    col = "var(--over)" if warn else edge
    fcol = "color-mix(in srgb,var(--over) 14%,var(--bg))" if warn else fill
    return (f'<svg width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<clipPath id="c{w}{h}{int(rest_ratio * 1000)}"><path d="{path}"/></clipPath>'
            f'<rect x="0" y="{h - 1 - fh:.1f}" width="{w}" height="{fh:.1f}" fill="{fcol}" clip-path="url(#c{w}{h}{int(rest_ratio * 1000)})"/>'
            f'<line x1="5" x2="{w - 5}" y1="{h - 1 - fh:.1f}" y2="{h - 1 - fh:.1f}" stroke="{col}" stroke-width="1.5"/>'
            f'<path d="{path}" fill="none" stroke="var(--line)" stroke-width="1.25"/>'
            f'<line x1="-4" x2="{w + 4}" y1="{ty:.1f}" y2="{ty:.1f}" stroke="var(--ink)" stroke-width="1" stroke-dasharray="2 2.5"/></svg>')

TODAY_SHOULD = 1 - HEUTE / TAGE  # was am Tag 14 noch im Topf sein sollte (Anteil)


def keypad(h=56, gap=6):
    keys = ["1", "2", "3", "4", "5", "6", "7", "8", "9", ",", "0", "⌫"]
    o = ""
    for k in keys:
        cont = ic("back", 24, 1.4) if k == "⌫" else k
        bg = "transparent" if k in ",⌫" else "var(--surf)"
        o += (f'<span class="r" style="justify-content:center;height:{h}px;font:var(--wnum) 26px var(--font-num);border-radius:14px;background:{bg}">{cont}</span>')
    return f'<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:{gap}px;padding:0 12px">{o}</div>'


# =================================================================== Neutrale Nachzeichnung des Marktführers (eigene, feste Graustufen-Werte)
MFVARS = ("--bg:#EFF0F2;--surf:#FFFFFF;--ink:#1C1C1E;--sub:#6E6E73;--mute:#9A9AA0;--hair:#E3E3E7;--line:#D1D1D6;--ac:#55575C;"
          "--acsoft:#E5E5EA;--onac:#fff;--btn:#55575C;--onbtn:#fff;--warn:#55575C;--ok:#55575C;--bar:#C7C7CC;--over:#55575C;--r:14px;--rs:10px;"
          "--font:-apple-system,'Segoe UI',system-ui,sans-serif;--font-head:var(--font);--font-num:var(--font);--wbig:700;--whead:700;--wnum:500;")
MFCSS = ("§§{" + MFVARS + "}"
         ".§ .k{background:var(--surf);border-radius:14px;box-shadow:0 2px 10px rgba(0,0,0,.06);padding:14px 16px;margin:0 16px 12px}"
         ".§ .o{width:36px;height:36px;border-radius:50%;background:var(--acsoft);color:var(--ac);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:13px;flex:none}"
         ".§ .t{font-size:13px;color:var(--sub)}")

def mfscreen(uid, inner):
    css = MFCSS.replace("§§", "." + uid)
    return screen(uid, inner, css)

def logo(txt):
    return f'<span class="o">{txt}</span>'

def tab_mf(act="home"):
    items = [("home", "Übersicht"), ("doc", "Verträge"), ("pie", "Analysen"), ("shield", "Versicherungen"), ("dots", "Mehr")]
    o = "".join(f'<div class="{"on" if k == act else ""}">{ic(k, 23)}<span>{t}</span></div>' for k, t in items)
    return f'<div class="tb" style="background:var(--surf)">{o}</div>'


# =================================================================== 1 Monat (Start)
def monat_mf(u):
    bars = ""
    for t in TOEPFE[:3]:
        p = t[2] / t[1] * 100
        bars += (f'<div style="margin-top:10px"><div class="r sp" style="font-size:14px"><span>{t[0]}</span><span class="t">{eur(t[2], False)} / {t[1]} €</span></div>'
                 f'<div style="height:6px;border-radius:3px;background:var(--acsoft);margin-top:5px"><div style="width:{p:.0f}%;height:6px;border-radius:3px;background:var(--ac)"></div></div></div>')
    ums = "".join(f'<div class="r" style="gap:10px;padding:7px 0">{logo(b[1][0])}<div style="flex:1"><div style="font-size:14px">{b[1]}</div><div class="t">{b[2]}</div></div>'
                  f'<span class="n" style="font-size:14px">{eur(-b[3], sign=True)}</span></div>' for b in BUCH[:2])
    i = (sb() + f'<div class="r sp" style="padding:6px 16px 12px"><span style="font-size:30px;font-weight:700">Übersicht</span>{ic("bell", 22)}</div>'
         f'<div class="k"><div class="t">Gesamtsaldo</div><div style="font-size:32px;font-weight:700">{eur(1784.12)}</div>'
         f'<div class="r" style="gap:10px;margin-top:10px">{logo("G")}<span style="flex:1">Girokonto</span><span>{eur(1712.40)}</span></div>'
         f'<div class="r" style="gap:10px;margin-top:8px">{logo("B")}<span style="flex:1">Bargeld</span><span>{eur(71.72)}</span></div></div>'
         '<div class="k"><div class="r sp"><b>Kontostand-Prognose</b><span class="t">Plus</span></div>'
         '<svg width="326" height="64" viewBox="0 0 326 64" stroke="currentColor" stroke-width="2.5" style="color:var(--ac);margin-top:8px"><path d="M0 10 L60 16 L110 20 L150 36 L200 40 L250 48 L326 54"/></svg>'
         f'<div class="r sp"><span class="t">Voraussichtlich am 31.12.</span><b>{eur(836.92)}</b></div></div>'
         f'<div class="k"><b>Budgets</b>{bars}</div><div class="k"><b>Letzte Umsätze</b>{ums}</div>' + tab_mf())
    return mfscreen(u, i)

def monat_v2(u):
    fx = "".join(f'<div class="fx"><span class="n s" style="font-size:13px">{f[2]}.12.</span><span style="font-weight:500">{f[0]}</span><span class="n s" style="font-size:13px">{eur(f[1])}</span></div>'
                 for f in FIX if f[2] > HEUTE)
    heute = "".join(f'<div class="r hr" style="padding:11px 0;gap:10px"><span style="flex:1">{b[1]}<span class="m" style="font-size:13px"> · {b[2]}{" · Bon" if b[4] == "Bon" else ""}</span></span>'
                    f'<span class="n">{eur(-b[3], sign=True)}</span></div>' for b in BUCH[:2])
    i = (sb() + f'<div class="r sp pd" style="padding-top:6px"><div><div class="h" style="font-size:17px">Dezember</div><div class="m" style="font-size:13px">Tag {HEUTE} von {TAGE}</div></div>{round_btn("pers")}</div>'
         '<div class="pd" style="margin-top:22px"><div class="lab">Monatsrest</div>'
         f'<div class="big" style="font-size:68px;margin-top:6px">{eur(REST, False)}<span style="font-size:30px;color:var(--sub);margin-left:6px;letter-spacing:0">€</span></div>'
         f'<div class="r" style="gap:10px;margin-top:14px"><span class="r" style="gap:8px;background:var(--surf);border-radius:999px;padding:7px 14px 7px 12px">'
         f'<span class="dot" style="background:var(--ac)"></span><b class="n" style="font-weight:500;font-size:17px">{eur(PROTAG)}</b><span>pro Tag noch</span></span>'
         f'<span class="m" style="font-size:13px">für {RESTTAGE} Tage</span></div>'
         f'<div class="m n" style="font-size:12.5px;margin-top:12px;font-family:var(--font)">{eur(EINKOMMEN)} rein − {eur(FIXSUM)} fix − {eur(AUSG)} ausgegeben</div></div>'
         f'<div class="pd" style="margin-top:26px"><div class="r sp" style="margin-bottom:12px"><span class="lab">Tag für Tag</span>'
         f'<span class="m" style="font-size:12px">┄ Plan {eur(PLAN)}</span></div>{strip(64, 7, 4.1)}</div>'
         f'<div class="pd" style="margin-top:18px"><div class="lab" style="margin-bottom:8px">Fix kommt noch</div><div class="r" style="gap:0;align-items:stretch">{fx}</div></div>'
         f'<div class="pd" style="margin-top:16px"><div class="lab">Heute</div>{heute}</div>'
         '<div class="r pd" style="position:absolute;left:0;right:0;bottom:98px;gap:10px">'
         f'<span class="btn" style="flex:1;box-shadow:var(--sh)">{ic("cam", 20)}Bon fotografieren</span>'
         f'<span class="gh" style="width:52px;background:var(--bg)">{ic("pen", 20)}</span></div>' + tab("monat"))
    return screen(u, i, ".§ .fx{flex:1;display:flex;flex-direction:column;gap:1px;font-size:14px;padding:0 10px;border-left:1px solid var(--hair)}.§ .fx:first-child{padding-left:0;border-left:0}")

def monat_v3(u):
    jars = ""
    for t in TOEPFE[:4]:
        rr = (t[1] - t[2]) / t[1]
        jars += (f'<div style="display:flex;flex-direction:column;align-items:center;gap:6px;flex:1">{jar(54, 100, rr, TODAY_SHOULD, rr < .25)}'
                 f'<span style="font-size:12.5px">{t[0] if len(t[0]) < 11 else t[0][:8] + "."}</span><span class="n s" style="font-size:12px;margin-top:-5px">{eur(t[1] - t[2])}</span></div>')
    i = (sb() + f'<div class="r sp pd" style="padding-top:6px"><span class="h" style="font-size:17px">Dezember · Tag {HEUTE}</span>{round_btn("pers")}</div>'
         '<div class="pd" style="margin-top:30px"><div class="lab">Pro Tag noch</div>'
         f'<div class="big" style="font-size:96px;margin-top:4px">46<span style="font-size:48px">,50</span><span style="font-size:34px;color:var(--sub);margin-left:6px;letter-spacing:0">€</span></div>'
         f'<div style="font-size:15px;margin-top:10px">Monatsrest <b class="n" style="font-weight:500">{eur(REST)}</b> <span class="s">für {RESTTAGE} Tage</span></div></div>'
         f'<div class="pd" style="margin-top:28px"><div class="lab" style="margin-bottom:10px">Tag für Tag</div>{strip(52, 7, 4.1)}</div>'
         '<div class="pd" style="margin-top:22px"><div class="r sp"><span class="lab">Töpfe</span><span class="m" style="font-size:12px">┄ heute sollte noch drin sein</span></div>'
         f'<div class="r" style="margin-top:12px;align-items:flex-start">{jars}</div></div>'
         '<div class="r pd" style="position:absolute;left:0;right:0;bottom:98px;gap:10px">'
         f'<span class="btn" style="flex:1">{ic("cam", 20)}Bon</span><span class="gh" style="flex:1">{ic("pen", 20)}Tippen</span></div>' + tab("monat"))
    return screen(u, i)

def monat_v4(u):
    W = 350
    fw, aw = FIXSUM / EINKOMMEN * W, AUSG / EINKOMMEN * W
    i = (sb() + head("Dezember", round_btn("pers"), f"Monat ab 1. · noch {RESTTAGE} Tage")
         + '<div class="pd" style="margin-top:26px"><div class="r" style="gap:4px;background:var(--surf);border-radius:999px;padding:3px;width:max-content">'
         '<span style="background:var(--bg);border-radius:999px;padding:5px 14px;font-size:13px;font-weight:500;box-shadow:var(--sh)">Monat</span><span class="s" style="padding:5px 14px;font-size:13px">Woche</span></div>'
         f'<div class="big" style="font-size:60px;margin-top:22px">{eur(REST, False)} €</div><div class="s" style="margin-top:6px">bleiben vom Dezember</div>'
         f'<svg width="{W}" height="30" style="margin-top:22px"><rect x="0" y="8" width="{fw - 2:.0f}" height="10" rx="5" fill="var(--bar)"/>'
         f'<rect x="{fw:.0f}" y="8" width="{aw - 2:.0f}" height="10" rx="5" fill="var(--ink)"/>'
         f'<rect x="{fw + aw:.0f}" y="8" width="{W - fw - aw:.0f}" height="10" rx="5" fill="none" stroke="var(--ac)" stroke-width="1.5"/></svg>'
         f'<div class="r" style="gap:16px;font-size:13px;margin-top:4px"><span class="r" style="gap:6px"><span class="dot" style="background:var(--bar)"></span>fix {eur(FIXSUM)}</span>'
         f'<span class="r" style="gap:6px"><span class="dot" style="background:var(--ink)"></span>ausgegeben {eur(AUSG)}</span>'
         f'<span class="r" style="gap:6px"><span class="dot" style="border:1.5px solid var(--ac)"></span>Rest</span></div></div>'
         f'<div class="pd hr" style="margin:26px 20px 0;padding:0 0 14px"><div class="r sp"><span>Pro Tag noch</span><span class="n" style="font-size:22px">{eur(PROTAG)}</span></div></div>'
         f'<div class="pd" style="margin-top:16px"><div class="lab" style="margin-bottom:10px">Tag für Tag</div>{strip(50, 7, 4.1)}</div>'
         f'<div class="pd s" style="margin-top:14px;font-size:14px">Als Nächstes fix: <span style="color:var(--ink)">Strom 64,00 € am 15.</span></div>'
         '<div class="pd" style="position:absolute;left:0;right:0;bottom:98px"><span class="btn">' + ic("cam", 20) + 'Bon fotografieren</span></div>' + tab("monat"))
    return screen(u, i)

def monat_v5(u):
    rows = [("Geld im Monat", eur(EINKOMMEN), ""), ("Fixkosten", "− " + eur(FIXSUM), "schon abgezogen"), ("Ausgegeben bis heute", "− " + eur(AUSG), "14 Tage")]
    rr = "".join(f'<div class="r sp hr" style="padding:12px 0"><span>{a}<span class="m" style="font-size:12.5px"> {c}</span></span><span class="n">{b}</span></div>' for a, b, c in rows)
    i = (sb() + head("Dein Dezember", round_btn("pers"))
         + f'<div class="pd" style="margin-top:16px">{rr}'
         f'<div class="r sp" style="padding:14px 0 0;align-items:flex-end"><span class="lab" style="color:var(--ink)">Monatsrest</span><span class="big" style="font-size:52px">{eur(REST)}</span></div>'
         f'<div class="r sp" style="padding:6px 0 0"><span class="s">pro Tag noch</span><span class="n" style="font-size:20px;color:var(--ac)">{eur(PROTAG)}</span></div></div>'
         '<div class="pnl" style="margin:24px 20px 0;padding:16px 16px 10px"><div class="r sp" style="margin-bottom:10px"><span class="lab">Tag für Tag</span>'
         f'<span class="m" style="font-size:12px">Plan {eur(PLAN)}</span></div>{strip(56, 6.5, 3.9)}</div>'
         f'<div class="pd" style="margin-top:18px"><div class="r sp hr" style="padding:10px 0"><span>Ausgehen <span class="m" style="font-size:13px">fast leer</span></span><span class="n" style="color:var(--ac)">noch {eur(TOPF_REST["Ausgehen"])}</span></div>'
         f'<div class="r sp hr" style="padding:10px 0"><span>Strom <span class="m" style="font-size:13px">morgen fix</span></span><span class="n">{eur(64)}</span></div></div>'
         '<div class="r pd" style="position:absolute;left:0;right:0;bottom:98px;gap:10px">'
         f'<span class="btn" style="flex:1">{ic("cam", 20)}Bon fotografieren</span><span class="gh" style="width:52px">{ic("pen", 20)}</span></div>' + tab("monat"))
    return screen(u, i)


# =================================================================== 2 Ausgabe tippen
def tippen_mf(u):
    rows = "".join(f'<div class="r" style="padding:13px 0;border-bottom:1px solid var(--hair)"><span class="t" style="width:92px">{k}</span><span style="flex:1;font-size:16px">{v}</span></div>'
                   for k, v in [("Datum", "Mo., 14.12.2026"), ("Konto", "Bargeld"), ("Kategorie", "Lebensmittel"), ("Betrag", "6,40"), ("Notiz", "")])
    seg = "".join(f'<span style="flex:1;text-align:center;padding:8px 0;border-radius:9px;{s}">{t}</span>'
                  for t, s in [("Einnahme", ""), ("Ausgabe", "background:var(--surf);font-weight:700"), ("Umbuchung", "")])
    i = (sb() + f'<div class="r sp" style="padding:6px 16px">{ic("left", 24)}<b style="font-size:17px">Ausgabe</b><span style="width:24px"></span></div>'
         f'<div style="margin:12px 16px 0"><div class="r" style="background:var(--acsoft);border-radius:11px;padding:3px">{seg}</div></div>'
         f'<div style="margin:10px 16px 0">{rows}</div>'
         '<div class="r" style="gap:10px;margin:22px 16px 0"><span style="flex:2;text-align:center;padding:15px;border-radius:12px;background:var(--ac);color:#fff;font-weight:700">Speichern</span>'
         '<span style="flex:1;text-align:center;padding:15px;border-radius:12px;border:1px solid var(--line)">Weiter</span></div>'
         f'<div style="position:absolute;left:0;right:0;bottom:0;background:var(--acsoft);padding:10px 0 26px">{keypad(52)}</div>')
    return mfscreen(u, i)

def pots_row(sel=0, pad="20px", wrap=False):
    order = ["Ausgehen", "Lebensmittel", "Drogerie", "Haushalt", "Kleidung"]
    o = ""
    for n, name in enumerate(order):
        on = n == sel
        o += (f'<span style="flex:none;padding:10px 14px;border-radius:16px;border:1px solid {"var(--ink)" if on else "var(--line)"};'
              f'{"background:var(--ink);color:var(--bg);" if on else ""}"><span style="font-weight:500">{name}</span><br>'
              f'<span class="n" style="font-size:12.5px;opacity:.7">noch {eur(TOPF_REST[name])}</span></span>')
    return f'<div class="r" style="gap:8px;overflow:hidden;padding:0 {pad};{"flex-wrap:wrap" if wrap else ""}">{o}</div>'

def tippen_v2(u):
    after = (REST - 6.40) / RESTTAGE
    i = (sb() + f'<div class="r sp pd" style="padding-top:8px">{round_btn("x", 36)}'
         '<div class="r" style="background:var(--surf);border-radius:999px;padding:3px;font-size:14px">'
         '<span style="background:var(--bg);border-radius:999px;padding:6px 14px;font-weight:500;box-shadow:var(--sh)">Ausgabe</span><span class="s" style="padding:6px 14px">Einnahme</span></div>'
         '<span class="s r" style="font-size:14px;gap:2px">heute' + ic("down", 16) + '</span></div>'
         '<div class="pd" style="margin-top:34px"><div class="big" style="font-size:84px">6,40<span style="display:inline-block;width:2px;height:64px;background:var(--ac);margin:0 6px;vertical-align:-6px"></span><span style="font-size:36px;color:var(--sub);letter-spacing:0">€</span></div>'
         f'<div class="r sp" style="margin-top:14px;font-size:14px"><span class="m">Wofür? <span style="color:var(--ink)">Café Ufer</span></span>'
         f'<span class="s">danach pro Tag <b class="n" style="color:var(--ink);font-weight:500">{eur(after)}</b></span></div></div>'
         '<div class="pd" style="margin-top:30px"><div class="lab">Topf antippen – fertig gespeichert</div></div>'
         f'<div style="margin-top:10px">{pots_row(-1, wrap=True)}</div>'
         f'<div style="position:absolute;left:0;right:0;bottom:30px">{keypad(54)}</div>')
    return screen(u, i)

def tippen_v3(u):
    order = ["Ausgehen", "Lebensmittel", "Drogerie", "Haushalt", "Kleidung"]
    rows = "".join(f'<div class="r hr" style="padding:0 2px;height:46px;gap:10px"><span style="flex:1;font-weight:{500 if n == 0 else 400}">{name}'
                   f'{"<span class=m style=font-size:12.5px> · passt zu Café Ufer</span>" if n == 0 else ""}</span>'
                   f'<span class="n s" style="font-size:13px">noch {eur(TOPF_REST[name])}</span>{ic("chev", 16)}</div>' for n, name in enumerate(order[:4]))
    i = (sb() + f'<div class="r sp pd" style="padding-top:8px">{round_btn("x", 36)}<span class="h" style="font-size:17px">Ausgabe</span><span class="s" style="font-size:14px">heute</span></div>'
         '<div class="pd" style="margin-top:22px;text-align:center"><div class="big" style="font-size:64px">6,40 €</div>'
         '<div class="m" style="margin-top:8px;font-size:14px">Café Ufer</div></div>'
         f'<div class="pd" style="margin-top:20px"><div class="lab" style="margin-bottom:4px">In welchen Topf?</div>{rows}</div>'
         f'<div style="position:absolute;left:0;right:0;bottom:30px">{keypad(50)}</div>')
    return screen(u, i)

def tippen_v4(u):
    tape = "".join(f'<div class="r sp" style="padding:7px 0"><span>{t}</span><span class="n">{eur(v, False)}</span></div>' for t, v in [("Bäckerei", 4.60), ("Kaffee", 3.20), ("Zeitung", 2.90)])
    i = (sb() + f'<div class="r sp pd" style="padding-top:8px">{round_btn("x", 36)}<span class="h" style="font-size:17px">Mehrere Beträge</span><span class="s" style="font-size:14px">heute</span></div>'
         f'<div class="pnl" style="margin:22px 20px 0;padding:14px 18px">{tape}'
         '<div class="r sp" style="padding:7px 0;color:var(--ac)"><span>+ nächster Betrag</span><span class="n">_</span></div>'
         f'<div class="r sp" style="border-top:1px solid var(--line);margin-top:6px;padding-top:12px"><span class="s">Zusammen</span><span class="big" style="font-size:40px">{eur(10.70)}</span></div></div>'
         '<div class="pd" style="margin-top:18px"><div class="lab">Topf</div></div>'
         f'<div style="margin-top:10px">{pots_row(1)}</div>'
         f'<div style="position:absolute;left:0;right:0;bottom:30px"><div class="pd" style="padding-bottom:12px"><span class="btn">{eur(10.70)} in Lebensmittel</span></div>{keypad(46)}</div>')
    return screen(u, i)

def tippen_v5(u):
    sug = "".join(f'<div class="r hr" style="padding:12px 0;gap:10px"><span style="flex:1">{t}<br><span class="m" style="font-size:13px">{s}</span></span>{ic("chev", 16)}</div>'
                  for t, s in [("Café Ufer", "Ausgehen · zuletzt 18,75 €"), ("Bäckerei Kranz", "Lebensmittel · meist 4,60 €")])
    kb = "".join('<div class="r" style="gap:5px;justify-content:center;margin-top:9px">' + "".join(
        f'<span class="r" style="width:31px;height:40px;justify-content:center;background:var(--bg);border-radius:7px;font-size:16px">{k}</span>' for k in row) + '</div>'
        for row in ["qwertzuiop", "asdfghjkl", "yxcvbnm"])
    i = (sb() + f'<div class="r sp pd" style="padding-top:8px">{round_btn("x", 36)}<span class="s" style="font-size:14px">Mo., 14.12.</span></div>'
         '<div class="pd" style="margin-top:26px"><div class="lab">Schreib es, wie du es sagst</div>'
         '<div style="margin-top:10px;font:var(--wbig) 34px/1.2 var(--font-head);letter-spacing:-.03em">6,40 Café U<span style="display:inline-block;width:2px;height:30px;background:var(--ac);vertical-align:-4px"></span></div>'
         '<div class="r" style="gap:6px;margin-top:16px;flex-wrap:wrap"><span class="pill"><span class="m">Betrag</span> 6,40 €</span><span class="pill"><span class="m">Topf</span> Ausgehen</span><span class="pill"><span class="m">Tag</span> heute</span></div>'
         f'<div style="margin-top:18px">{sug}</div></div>'
         '<div style="position:absolute;left:0;right:0;bottom:0;height:282px;background:var(--surf);padding-top:10px">'
         '<div class="pd"><span class="btn" style="height:46px">Speichern</span></div>' + kb + '</div>')
    return screen(u, i)


# =================================================================== 3 Bon gelesen
def bonpaper(w=150, fs=10.5, mark=True):
    lines = "".join(f'<div class="r sp"><span>{t}</span><span>{eur(v, False)}</span></div>' for t, v, c in BON)
    hl = "background:color-mix(in srgb,var(--ac) 16%,transparent);border-radius:3px;" if mark else ""
    return (f'<div style="width:{w}px;background:#fff;padding:12px 10px 14px;font:{fs}px/1.5 ui-monospace,Menlo,monospace;color:#333;border-radius:4px;'
            'box-shadow:0 1px 3px rgba(0,0,0,.08),0 8px 24px rgba(0,0,0,.06);transform:rotate(-1.2deg)">'
            f'<div style="text-align:center;font-weight:700;font-size:{fs + 1.5}px;{hl}">MARKT AM ECK</div><div style="text-align:center">Eckstr. 4 · Kasse 2</div>'
            f'<div style="border-top:1px dashed #999;margin:6px 0"></div>{lines}<div style="border-top:1px dashed #999;margin:6px 0"></div>'
            f'<div class="r sp" style="font-weight:700;font-size:{fs + 1.5}px;{hl}"><span>SUMME</span><span>{eur(BONSUM, False)}</span></div>'
            f'<div style="margin-top:6px">14.12.2026 18:42</div></div>')

def bonstrip(W=350):
    l = sum(v for _, v, c in BON if c == "L")
    h = BONSUM - l
    wl = l / BONSUM * W
    return (f'<svg width="{W}" height="8"><rect x="0" y="0" width="{wl - 2:.0f}" height="8" rx="4" fill="var(--ink)"/>'
            f'<rect x="{wl + 2:.0f}" y="0" width="{W - wl - 2:.0f}" height="8" rx="4" fill="var(--ac)"/></svg>'
            f'<div class="r" style="gap:16px;font-size:13px;margin-top:8px"><span class="r" style="gap:6px"><span class="dot" style="background:var(--ink)"></span>Lebensmittel <span class="n">{eur(l)}</span></span>'
            f'<span class="r" style="gap:6px"><span class="dot" style="background:var(--ac)"></span>Haushalt <span class="n">{eur(h)}</span></span></div>')

def bon_mf(u):
    i = (sb() + f'<div class="r sp" style="padding:6px 16px">{ic("left", 24)}<b style="font-size:17px">Umsatz</b>{ic("dots", 24, 3)}</div>'
         '<div style="text-align:center;margin-top:18px"><span class="o" style="width:64px;height:64px;font-size:24px;margin:0 auto">M</span>'
         f'<div style="font-size:19px;font-weight:700;margin-top:10px">Markt am Eck</div><div style="font-size:34px;font-weight:700;margin-top:4px">{eur(-BONSUM, sign=True)}</div>'
         '<div class="t">Mo., 14.12.2026 · Girokonto</div></div><div class="k" style="margin-top:20px">'
         + "".join(f'<div class="r sp" style="padding:11px 0;border-bottom:1px solid var(--hair)"><span class="t">{a}</span><span>{b}</span></div>'
                   for a, b in [("Kategorie", "Lebensmittel ›"), ("Buchungstext", "KARTENZAHLUNG MARKT…"), ("Konto", "Girokonto"), ("Notiz", "Hinzufügen")])
         + '</div><div class="k r" style="gap:12px">' + logo(ic("doc", 18)) + '<div style="flex:1"><b>Als Vertrag markieren</b><div class="t">Wiederkehrende Zahlung?</div></div></div>'
         '<div class="k r" style="gap:12px">' + logo(ic("share", 18)) + '<div style="flex:1"><b>Beleg hinzufügen</b><div class="t">Foto anhängen</div></div></div>' + tab_mf("home"))
    return mfscreen(u, i)

def chk(ok):
    return (f'<span class="r" style="gap:5px;font-size:12.5px;color:var(--sub)"><span class="dot" style="background:{"var(--bar)" if ok else "var(--over)"}"></span>'
            f'{"gut lesbar" if ok else "bitte prüfen"}</span>')

def bon_v2(u):
    f = lambda k, v, ok, big=False: (f'<div class="hr" style="padding:11px 0"><div class="r sp"><span class="lab">{k}</span>{chk(ok)}</div>'
                                     f'<div style="margin-top:3px;{"font:var(--wbig) 44px/1.05 var(--font-num);letter-spacing:-.04em" if big else "font-size:17px"}">{v}</div></div>')
    i = (sb() + f'<div class="r sp pd" style="padding-top:8px">{round_btn("x", 36)}<span class="h" style="font-size:17px">Bon gelesen</span><span style="width:36px"></span></div>'
         '<div class="r pd" style="margin-top:18px;gap:16px;align-items:flex-start">'
         f'<div style="flex:none">{bonpaper(132, 9.5)}</div><div style="flex:1;margin-top:-10px">'
         + f("Summe", eur(BONSUM), True, True) + f("Geschäft", "Markt am Eck", True) + f("Datum", "Mo., 14.12.", True) + f("Topf", "Lebensmittel ▾", False)
         + '</div></div>'
         f'<div class="pd" style="margin-top:22px"><div class="lab" style="margin-bottom:10px">6 Posten, zwei Töpfe</div>{bonstrip()}'
         '<div class="r" style="gap:10px;margin-top:14px;font-size:14px;line-height:1.35"><span style="width:3px;align-self:stretch;background:var(--ac);border-radius:2px"></span>'
         '<span>Spülmittel passt eher zu Haushalt. <u>Aufteilen</u></span></div>'
         f'<div class="r sp" style="margin-top:18px;padding-top:12px;border-top:1px solid var(--hair)"><span class="s">Danach pro Tag noch</span><span class="n" style="font-size:20px">{eur((REST - BONSUM) / RESTTAGE)}</span></div></div>'
         f'<div class="pd" style="position:absolute;left:0;right:0;bottom:30px"><div class="m" style="font-size:12.5px;margin-bottom:12px">Schätzung der KI – gebucht wird erst mit „Stimmt“. Das Foto bleibt auf diesem iPhone.</div>'
         f'<div class="r" style="gap:10px"><span class="gh" style="width:120px">Ändern</span><span class="btn" style="flex:1">{ic("check", 20)}Stimmt</span></div></div>')
    return screen(u, i)

def bon_v3(u):
    rows = "".join(f'<div class="r hr" style="padding:10px 0;gap:12px"><span class="r" style="width:20px;height:20px;border-radius:6px;justify-content:center;'
                   f'{"background:var(--ink);color:var(--bg)" if c == "L" else "border:1px solid var(--line)"}">{ic("check", 14, 2) if c == "L" else ""}</span>'
                   f'<span style="flex:1">{t}</span><span class="m" style="font-size:12.5px">{"Lebensmittel" if c == "L" else "Haushalt"}</span><span class="n" style="width:56px;text-align:right">{eur(v, False)}</span></div>' for t, v, c in BON)
    i = (sb() + f'<div class="r sp pd" style="padding-top:8px">{round_btn("x", 36)}<span class="h" style="font-size:17px">Markt am Eck</span><span class="s" style="font-size:14px">14.12.</span></div>'
         f'<div class="pd" style="margin-top:18px"><div class="r sp" style="align-items:flex-end"><span class="big" style="font-size:52px">{eur(BONSUM)}</span>{chk(True)}</div>'
         f'<div class="lab" style="margin-top:20px">Posten – abgehakt = Lebensmittel</div>{rows}</div>'
         f'<div class="pd" style="position:absolute;left:0;right:0;bottom:30px"><div class="m" style="font-size:12.5px;margin-bottom:12px">Wird als zwei Buchungen gespeichert: {eur(11.85)} + {eur(1.95)}.</div>'
         '<span class="btn">Stimmt, buchen</span></div>')
    return screen(u, i)

def bon_v4(u):
    i = (sb() + f'<div class="r sp pd" style="padding-top:8px">{round_btn("x", 36)}<span class="h" style="font-size:17px">Bon gelesen</span><span style="width:36px"></span></div>'
         '<div class="pnl r" style="margin:16px 20px 0;height:270px;justify-content:center;position:relative">' + bonpaper(170, 10)
         + '<span class="r" style="position:absolute;left:66px;top:30px;width:22px;height:22px;border-radius:50%;background:var(--ink);color:var(--bg);justify-content:center;font-size:12px">1</span>'
         '<span class="r" style="position:absolute;left:66px;bottom:52px;width:22px;height:22px;border-radius:50%;background:var(--ink);color:var(--bg);justify-content:center;font-size:12px">2</span></div>'
         '<div class="pd" style="margin-top:14px">'
         + "".join(f'<div class="r hr" style="padding:11px 0;gap:12px"><span class="n m" style="width:16px">{n}</span><span class="lab" style="width:76px">{k}</span><span style="flex:1">{v}</span>{chk(ok)}</div>'
                   for n, k, v, ok in [("1", "Geschäft", "Markt am Eck", True), ("2", "Summe", eur(BONSUM), True), ("", "Topf", "Lebensmittel", False)])
         + '</div><div class="pd" style="position:absolute;left:0;right:0;bottom:30px"><div class="r" style="gap:10px"><span class="gh" style="flex:1">Ändern</span><span class="btn" style="flex:2">Stimmt</span></div></div>')
    return screen(u, i)

def bon_v5(u):
    i = (sb() + f'<div class="r sp pd" style="padding-top:8px">{round_btn("x", 36)}<span class="m" style="font-size:14px">1 von 2</span><span style="width:36px"></span></div>'
         '<div class="r pd" style="margin-top:10px;gap:4px"><span style="flex:1;height:3px;border-radius:2px;background:var(--ink)"></span><span style="flex:1;height:3px;border-radius:2px;background:var(--hair)"></span></div>'
         '<div class="pd" style="margin-top:40px"><div class="h" style="font-size:26px;line-height:1.25">Bei Markt am Eck<br>bezahlt?</div>'
         f'<div class="big" style="font-size:80px;margin-top:22px">13,80 €</div><div class="m" style="margin-top:10px">Mo., 14.12. · 18:42 · laut Bon gut lesbar</div></div>'
         '<div class="pd" style="margin-top:34px">' + bonpaper(120, 8.5, False) + '</div>'
         '<div class="pd" style="position:absolute;left:0;right:0;bottom:30px"><div class="r" style="gap:10px"><span class="gh" style="flex:1">Nein, ändern</span><span class="btn" style="flex:1">Ja, stimmt</span></div></div>')
    return screen(u, i)


# =================================================================== 4 Buchungen
def buch_mf(u):
    chips = "".join(f'<span style="padding:6px 12px;border-radius:16px;background:{"var(--ac);color:#fff" if n == 0 else "var(--surf)"};font-size:13px">{t}</span>'
                    for n, t in enumerate(["Alle", "Ausgaben", "Einnahmen", "Kategorie"]))
    days = ""
    for d in (14, 13, 12):
        rows = "".join(f'<div class="r" style="gap:10px;padding:8px 0">{logo(b[1][0])}<div style="flex:1"><div style="font-size:14px">{b[1]}</div><div class="t">{b[2]}</div></div>'
                       f'<span style="font-size:14px">{eur(-b[3], sign=True)}</span></div>' for b in BUCH if b[0] == d)
        days += f'<div class="t" style="margin:6px 16px 6px">{wtag(d)}., {d}.12.2026</div><div class="k" style="padding-top:4px;padding-bottom:4px">{rows}</div>'
    i = (sb() + '<div style="padding:6px 16px"><span style="font-size:30px;font-weight:700">Umsätze</span></div>'
         f'<div class="r" style="margin:6px 16px;gap:8px;background:var(--surf);border-radius:10px;padding:9px 10px;color:var(--sub)">{ic("search", 18)}Suchen</div>'
         f'<div class="r" style="gap:6px;margin:8px 16px 10px">{chips}</div>{days}' + tab_mf("home"))
    return mfscreen(u, i)

def search_bar(t="Geschäft, Topf oder Betrag"):
    return f'<div class="r pd" style="margin-top:14px"><div class="r" style="flex:1;gap:8px;height:42px;background:var(--surf);border-radius:12px;padding:0 12px;color:var(--mute)">{ic("search", 18)}{t}</div></div>'

def daybar(d, W=350):
    v = TAG_AUSG[d - 1]
    s = 160
    w = min(v / (PLAN * 2) * W, W)
    px = W / 2
    return (f'<svg width="{W}" height="10"><rect x="0" y="3" width="{W}" height="4" rx="2" fill="var(--surf)"/>'
            f'<rect x="0" y="3" width="{w:.0f}" height="4" rx="2" fill="{"var(--over)" if v > PLAN else "var(--bar)"}"/>'
            f'<line x1="{px}" x2="{px}" y1="0" y2="10" stroke="var(--ink)" stroke-width="1"/></svg>')

def buch_v2(u):
    days = ""
    for d in (14, 13, 12, 11):
        rows = "".join(f'<div class="r" style="padding:7px 0;gap:10px"><span style="flex:1">{b[1]}<span class="m" style="font-size:13px"> · {b[2]}</span></span>'
                       f'{"<span class=m style=font-size:12px>Bon</span>" if b[4] == "Bon" else ""}<span class="n" style="width:72px;text-align:right">{eur(-b[3], sign=True)}</span></div>'
                       for b in BUCH if b[0] == d)
        v = TAG_AUSG[d - 1]
        days += (f'<div style="padding:14px 0 10px;border-bottom:1px solid var(--hair)"><div class="r sp" style="margin-bottom:4px"><span class="h" style="font-size:15px">{"Heute" if d == HEUTE else wtag(d) + "., " + str(d) + ". Dez."}</span>'
                 f'<span class="n {"" if v > PLAN else "s"}" style="font-size:14px;{"color:var(--over)" if v > PLAN else ""}">{eur(v)}</span></div>{rows}<div style="margin-top:6px">{daybar(d)}</div></div>')
    i = (sb() + head("Buchungen", f'<span class="n s" style="font-size:14px;padding-top:10px">{eur(AUSG)}</span>') + search_bar()
         + '<div class="r pd" style="gap:6px;margin-top:12px"><span class="pill on">Alle</span><span class="pill">Bon</span><span class="pill">Getippt</span><span class="pill">Topf ▾</span></div>'
         f'<div class="pd" style="margin-top:4px">{days}</div><div class="pd m" style="font-size:12px;margin-top:8px">Strich = Tagesplan {eur(PLAN)}</div>' + tab("buch"))
    return screen(u, i)

def buch_v3(u):
    wk = ""
    for d in range(8, 15):
        v = TAG_AUSG[d - 1]
        hh = max(min(v / PLAN * 22, 44), 2)
        on = d == 13
        wk += (f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:6px;padding:8px 0;border-radius:14px;{"background:var(--surf);" if on else ""}">'
               f'<span class="m" style="font-size:12px">{wtag(d)}</span><span style="height:44px;display:flex;align-items:flex-end"><span style="width:8px;height:{hh:.0f}px;border-radius:4px;background:{"var(--over)" if v > PLAN else ("var(--ink)" if on else "var(--bar)")}"></span></span>'
               f'<span class="n" style="font-size:15px;font-weight:{500 if on else 400}">{d}</span></div>')
    rows = "".join(f'<div class="r hr" style="padding:13px 0;gap:10px"><span style="flex:1">{b[1]}<br><span class="m" style="font-size:13px">{b[2]} · {b[4]}</span></span>'
                   f'<span class="n">{eur(-b[3], sign=True)}</span></div>' for b in BUCH if b[0] == 13)
    i = (sb() + head("Buchungen", round_btn("search")) + f'<div class="r pd" style="margin-top:16px;gap:2px">{wk}</div>'
         f'<div class="pd" style="margin-top:22px"><div class="r sp"><span class="h" style="font-size:20px">Sonntag, 13.</span><span class="big" style="font-size:28px">{eur(27.85)}</span></div>'
         f'<div class="m" style="font-size:13px;margin-top:2px">unter Plan ({eur(PLAN)})</div>{rows}</div>'
         f'<div class="pnl" style="margin:22px 20px 0;padding:14px 16px"><div class="r sp"><span class="s">Diese Woche</span><span class="n">{eur(sum(TAG_AUSG[7:14]))}</span></div>'
         f'<div class="r sp" style="margin-top:6px"><span class="s">Plan für 7 Tage</span><span class="n m">{eur(PLAN * 7)}</span></div></div>' + tab("buch"))
    return screen(u, i)

def buch_v4(u):
    out = ""
    for t in ["Lebensmittel", "Drogerie", "Haushalt"]:
        bs = [b for b in BUCH if b[2] == t][:3]
        s = sum(b[3] for b in BUCH if b[2] == t)
        out += (f'<div style="margin-top:18px"><div class="r sp"><span class="h" style="font-size:16px">{t}</span><span class="n s">{eur(s)}</span></div>'
                + "".join(f'<div class="r hr" style="padding:10px 0;gap:10px"><span class="n m" style="width:34px;font-size:13px">{b[0]}.12.</span><span style="flex:1">{b[1]}</span><span class="n">{eur(-b[3], sign=True)}</span></div>' for b in bs) + '</div>')
    i = (sb() + head("Buchungen", round_btn("search"), "nach Topf · Dezember")
         + '<div class="r pd" style="gap:6px;margin-top:14px"><span class="pill">nach Tag</span><span class="pill on">nach Topf</span></div>'
         f'<div class="pd">{out}</div>' + tab("buch"))
    return screen(u, i)

def buch_v5(u):
    out = ""
    for b in BUCH[:7]:
        out += (f'<div class="r" style="gap:14px;align-items:stretch"><div style="width:44px;padding-top:12px" class="n m"><span style="font-size:13px">{b[0]}.12.</span></div>'
                f'<div style="width:1px;background:var(--hair);position:relative"><span style="position:absolute;left:-3px;top:17px;width:7px;height:7px;border-radius:50%;background:{"var(--ink)" if b[4] == "Bon" else "var(--bg)"};border:1px solid var(--ink)"></span></div>'
                f'<div class="r" style="flex:1;padding:10px 0;gap:10px"><span style="flex:1">{b[1]}<br><span class="m" style="font-size:13px">{b[2]}</span></span><span class="n">{eur(-b[3], sign=True)}</span></div></div>')
    i = (sb() + head("Buchungen", round_btn("search")) + search_bar("Suchen")
         + f'<div class="pd" style="margin-top:12px">{out}</div><div class="pd m" style="font-size:12px;margin-top:8px">● Bon  ○ getippt</div>' + tab("buch"))
    return screen(u, i)


# =================================================================== 5 Töpfe
def toepfe_mf(u):
    rows = "".join(f'<div style="padding:10px 0"><div class="r" style="gap:10px">{logo(t[0][0])}<span style="flex:1">{t[0]}</span><span class="t">{eur(t[2], False)} von {t[1]} €</span></div>'
                   f'<div style="height:6px;border-radius:3px;background:var(--acsoft);margin:8px 0 0 46px"><div style="width:{t[2] / t[1] * 100:.0f}%;height:6px;border-radius:3px;background:var(--ac)"></div></div></div>' for t in TOEPFE)
    i = (sb() + '<div style="padding:6px 16px"><span style="font-size:30px;font-weight:700">Budgets</span></div>'
         '<div class="k" style="text-align:center"><svg width="150" height="150" viewBox="0 0 150 150" style="margin:0 auto"><circle cx="75" cy="75" r="62" stroke="var(--acsoft)" stroke-width="14"/>'
         '<circle cx="75" cy="75" r="62" stroke="var(--ac)" stroke-width="14" stroke-dasharray="389" stroke-dashoffset="260" transform="rotate(-90 75 75)"/>'
         f'<text x="75" y="72" text-anchor="middle" font-size="12" fill="var(--sub)">Noch verfügbar</text><text x="75" y="94" text-anchor="middle" font-size="20" font-weight="700" fill="var(--ink)">{eur(TOPFSUM - 508.85)}</text></svg></div>'
         f'<div class="k">{rows}</div><div style="text-align:center;color:var(--ac);font-weight:600">+ Budget anlegen</div>' + tab_mf("pie"))
    return mfscreen(u, i)

def toepfe_v2(u):
    jars = ""
    for t in TOEPFE:
        rest = t[1] - t[2]
        rr = rest / t[1]
        jars += (f'<div style="flex:1;display:flex;flex-direction:column;align-items:center">{jar(56, 128, rr, TODAY_SHOULD, rr < .25)}'
                 f'<span class="n" style="font-size:15px;margin-top:10px;{"color:var(--over)" if rr < .25 else ""}">{eur(rest, False)}</span>'
                 f'<span style="font-size:12.5px;margin-top:1px">{t[0] if len(t[0]) < 10 else t[0][:7] + "."}</span><span class="m n" style="font-size:11.5px">von {t[1]}</span></div>')
    tbl = "".join(f'<div class="r hr" style="padding:11px 0"><span style="flex:1">{t[0]}</span><span class="n s" style="width:90px;text-align:right">{eur((t[1] - t[2]) / RESTTAGE)}</span>'
                  f'<span class="n" style="width:90px;text-align:right;{"color:var(--over)" if t[3] > t[1] else "color:var(--mute)"}">{eur(t[3], False)}</span></div>' for t in TOEPFE[:4])
    i = (sb() + head("Töpfe", round_btn("plus"), f"{eur(TOPFSUM)} verteilt · {eur(TOPFSUM - sum(t[2] for t in TOEPFE))} noch drin")
         + f'<div class="r pd" style="margin-top:26px;align-items:flex-start;gap:4px">{jars}</div>'
         '<div class="pd m" style="font-size:12px;margin-top:12px">Füllung = was noch drin ist · ┄ so viel sollte heute noch drin sein</div>'
         '<div class="pd" style="margin-top:18px"><div class="r hr" style="padding-bottom:6px"><span class="lab" style="flex:1">Topf</span><span class="lab" style="width:90px;text-align:right">je Tag noch</span>'
         f'<span class="lab" style="width:90px;text-align:right">November</span></div>{tbl}</div>' + tab("topf"))
    return screen(u, i)

def toepfe_v3(u):
    W = 350
    out = ""
    for t in TOEPFE:
        rest = t[1] - t[2]
        p = t[2] / t[1]
        over = p > (HEUTE / TAGE) + .25
        out += (f'<div style="padding:14px 0;border-bottom:1px solid var(--hair)"><div class="r sp"><span style="font-weight:500">{t[0]}</span>'
                f'<span><span class="n">{eur(rest)}</span> <span class="m" style="font-size:13px">von {t[1]} €</span></span></div>'
                f'<svg width="{W}" height="14" style="margin-top:8px"><rect x="0" y="4" width="{W}" height="6" rx="3" fill="var(--surf)"/>'
                f'<rect x="0" y="4" width="{max(p * W, 6):.0f}" height="6" rx="3" fill="{"var(--over)" if over else "var(--ink)"}"/>'
                f'<line x1="{HEUTE / TAGE * W:.0f}" x2="{HEUTE / TAGE * W:.0f}" y1="0" y2="14" stroke="var(--ink)" stroke-width="1.2"/></svg></div>')
    i = (sb() + head("Töpfe", round_btn("plus"), "Strich = heute, Tag 14 von 31") + f'<div class="pd" style="margin-top:12px">{out}</div>' + tab("topf"))
    return screen(u, i)

def toepfe_v4(u):
    t = TOEPFE[1]
    rest = t[1] - t[2]
    small = "".join(f'<div class="r hr" style="padding:11px 0;gap:12px">{jar(18, 26, (x[1] - x[2]) / x[1], TODAY_SHOULD)}<span style="flex:1">{x[0]}</span><span class="n">{eur(x[1] - x[2])}</span></div>'
                    for x in TOEPFE if x is not t)
    i = (sb() + head("Töpfe", round_btn("plus"))
         + '<div class="r pd" style="gap:6px;margin-top:14px;overflow:hidden">' + "".join(f'<span class="pill{" on" if x is t else ""}">{x[0]}</span>' for x in TOEPFE[:4]) + '</div>'
         f'<div class="r pd" style="margin-top:22px;gap:22px;align-items:flex-end">{jar(92, 170, rest / t[1], TODAY_SHOULD, True)}'
         f'<div><div class="lab">Ausgehen</div><div class="big" style="font-size:48px;margin-top:4px">{eur(rest, False)} €</div><div class="s" style="font-size:14px;margin-top:4px">noch drin von {t[1]} €</div>'
         f'<div style="font-size:14px;margin-top:12px;color:var(--over)">knapp: {eur(rest / RESTTAGE)} je Tag</div><div class="m" style="font-size:13px">November: {eur(t[3])}</div></div></div>'
         f'<div class="pd" style="margin-top:22px">{small}</div>' + tab("topf"))
    return screen(u, i)

def toepfe_v5(u):
    W = 220
    mx = 420
    out = ""
    for t in TOEPFE:
        out += (f'<div class="r hr" style="padding:12px 0;gap:12px"><span style="width:96px">{t[0]}</span><div style="flex:1">'
                f'<svg width="{W}" height="18"><rect x="0" y="1" width="{max(t[3] / mx * W, 3):.0f}" height="6" rx="3" fill="var(--bar)"/>'
                f'<rect x="0" y="11" width="{max(t[2] / mx * W, 3):.0f}" height="6" rx="3" fill="var(--ink)"/>'
                f'<line x1="{t[1] / mx * W:.0f}" x2="{t[1] / mx * W:.0f}" y1="0" y2="18" stroke="var(--ac)" stroke-width="1.2"/></svg></div></div>')
    i = (sb() + head("Töpfe", round_btn("plus"), "Dezember bis heute gegen November")
         + '<div class="r pd" style="gap:16px;font-size:13px;margin-top:16px"><span class="r" style="gap:6px"><span class="dot" style="background:var(--bar)"></span>November</span>'
         '<span class="r" style="gap:6px"><span class="dot" style="background:var(--ink)"></span>Dezember</span><span class="r" style="gap:6px"><span style="width:1px;height:12px;background:var(--ac)"></span>Topf</span></div>'
         f'<div class="pd" style="margin-top:8px">{out}</div>'
         '<div class="pd s" style="margin-top:14px;font-size:14px">Haushalt liegt schon über November (Möbelhaus Brandt, 89,00 €).</div>' + tab("topf"))
    return screen(u, i)


# =================================================================== 6 Fix
def fix_mf(u):
    rows = "".join(f'<div class="r" style="gap:10px;padding:9px 0;border-bottom:1px solid var(--hair)">{logo(f[0][0])}<div style="flex:1"><div style="font-size:14px">{f[0]}</div>'
                   f'<div class="t">{f[3]}</div></div><span style="font-size:14px">{eur(f[1])}</span></div>' for f in FIX[:6])
    i = (sb() + '<div style="padding:6px 16px"><span style="font-size:30px;font-weight:700">Verträge</span></div>'
         f'<div class="k"><div class="t">Fixkosten pro Monat</div><div style="font-size:30px;font-weight:700">{eur(FIXSUM)}</div></div>'
         '<div class="r" style="margin:0 16px 12px;background:var(--acsoft);border-radius:10px;padding:3px"><span style="flex:1;text-align:center;padding:7px;background:var(--surf);border-radius:8px;font-weight:600">Ausgaben</span><span style="flex:1;text-align:center;padding:7px">Einnahmen</span></div>'
         f'<div class="k">{rows}</div>' + tab_mf("doc"))
    return mfscreen(u, i)

def fix_line(W=350):
    o = f'<line x1="0" x2="{W}" y1="30" y2="30" stroke="var(--line)" stroke-width="1"/>'
    tx = 7 + (HEUTE - 1) / (TAGE - 1) * (W - 14)
    o += f'<line x1="0" x2="{tx:.0f}" y1="30" y2="30" stroke="var(--ink)" stroke-width="1.5"/>'
    days = {}
    for f in FIX:
        days.setdefault(f[2], 0)
        days[f[2]] += f[1]
    for d, s in days.items():
        x = 7 + (d - 1) / (TAGE - 1) * (W - 14)
        paid = d <= HEUTE
        o += f'<circle cx="{x:.0f}" cy="30" r="{4 if s < 100 else 6}" fill="{"var(--ink)" if paid else "var(--bg)"}" stroke="{"var(--ink)" if paid else "var(--ac)"}" stroke-width="1.5"/>'
        if d == 3:
            continue
        o += f'<text x="{min(max(x, 8), W - 20):.0f}" y="14" text-anchor="middle" font-size="11" fill="var(--sub)" style="font-family:var(--font)">{d}.</text>'
    o += f'<line x1="{tx:.0f}" x2="{tx:.0f}" y1="22" y2="44" stroke="var(--ac)" stroke-width="1.5"/><text x="{tx:.0f}" y="58" text-anchor="middle" font-size="11" fill="var(--ink)" font-weight="600" style="font-family:var(--font)">heute</text>'
    return f'<svg width="{W}" height="62">{o}</svg>'

def fix_v2(u):
    kommt = [f for f in FIX if f[2] > HEUTE]
    bez = [f for f in FIX if f[2] <= HEUTE]
    row = lambda f, done: (f'<div class="r hr" style="padding:12px 0;gap:12px"><span class="n m" style="width:30px;font-size:13px">{f[2]}.</span>'
                           f'<span style="flex:1">{f[0]}<br><span style="font-size:13px;{"color:var(--over)" if "kündigen" in f[4] else "color:var(--mute)"}">{f[4]}</span></span>'
                           f'<span class="n {"m" if done else ""}">{eur(f[1])}</span></div>')
    i = (sb() + head("Fix", round_btn("plus"), "schon vom Monatsrest abgezogen")
         + f'<div class="pd" style="margin-top:18px"><div class="big" style="font-size:44px">{eur(FIXSUM)}<span class="s" style="font-size:16px;letter-spacing:0;margin-left:6px">im Monat</span></div></div>'
         f'<div class="pd" style="margin-top:18px">{fix_line()}</div>'
         f'<div class="pd" style="margin-top:12px"><div class="r sp"><span class="lab">Kommt noch</span><span class="n s" style="font-size:13px">{eur(sum(f[1] for f in kommt))}</span></div>'
         + "".join(row(f, False) for f in kommt)
         + f'<div class="r sp" style="margin-top:18px"><span class="lab">Bezahlt</span><span class="n s" style="font-size:13px">{eur(sum(f[1] for f in bez))}</span></div>'
         + "".join(row(f, True) for f in bez[:3]) + '</div>' + tab("fix"))
    return screen(u, i)

def fix_v3(u):
    days = {}
    for f in FIX:
        days[f[2]] = days.get(f[2], 0) + f[1]
    cells = '<span></span>'  # 1.12. = Dienstag
    for d in range(1, 32):
        s = days.get(d)
        st = ""
        if s and d <= HEUTE:
            st = "background:var(--surf);"
        if s and d > HEUTE:
            st = "box-shadow:inset 0 0 0 1px var(--ac);"
        if d == HEUTE:
            st += "box-shadow:inset 0 0 0 1.5px var(--ink);"
        cells += (f'<span style="height:46px;border-radius:12px;padding:5px 0 0;text-align:center;{st}"><span style="font-size:13px" class="{"" if s or d == HEUTE else "m"}">{d}</span>'
                  f'{f"<br><span class=n style=font-size:10.5px>{eur(s, False).split(chr(44))[0]} €</span>" if s else ""}</span>')
    i = (sb() + head("Fix", round_btn("plus"), f"{eur(FIXSUM)} im Monat · schon abgezogen")
         + '<div class="pd" style="margin-top:18px;display:grid;grid-template-columns:repeat(7,1fr);gap:4px">'
         + "".join(f'<span class="m" style="text-align:center;font-size:12px">{w}</span>' for w in WT) + cells + '</div>'
         '<div class="pd" style="margin-top:18px">'
         + "".join(f'<div class="r hr" style="padding:11px 0;gap:10px"><span class="n m" style="width:30px;font-size:13px">{f[2]}.</span><span style="flex:1">{f[0]}</span><span class="n">{eur(f[1])}</span></div>' for f in FIX if f[2] > HEUTE)
         + '</div>' + tab("fix"))
    return screen(u, i)

def fix_v4(u):
    W = 140
    mx = 780 * 12
    rows = "".join(f'<div class="r hr" style="padding:12px 0;gap:12px"><span style="flex:1">{f[0]}<br><span class="m n" style="font-size:12.5px">{eur(f[1])} × 12</span></span>'
                   f'<svg width="{W}" height="6"><rect x="0" y="0" width="{max(f[1] * 12 / mx * W, 3):.0f}" height="6" rx="3" fill="var(--ink)"/></svg>'
                   f'<span class="n" style="width:88px;text-align:right">{eur(f[1] * 12)}</span></div>' for f in FIX)
    i = (sb() + head("Fix im Jahr", round_btn("plus"))
         + f'<div class="pd" style="margin-top:16px"><div class="big" style="font-size:52px">{eur(FIXSUM * 12)}</div><div class="s" style="margin-top:4px">gehen 2027 fest weg</div></div>'
         f'<div class="pd" style="margin-top:16px">{rows}</div>' + tab("fix"))
    return screen(u, i)

def fix_v5(u):
    lst = [("Handyvertrag", "20.01.2027", 37, "15,00 € im Monat"), ("Streaming", "jederzeit", 0, "12,99 € im Monat"), ("Deutschlandticket", "bis 10. des Monats", 0, "58,00 € im Monat"),
           ("Internet", "bis 06/2027", 180, "34,99 € im Monat")]
    rows = "".join(f'<div class="r hr" style="padding:14px 0;gap:14px"><div style="width:62px"><div class="big" style="font-size:30px">{d if d else "–"}</div><div class="m" style="font-size:11.5px">{"Tage" if d else "frei"}</div></div>'
                   f'<span style="flex:1">{n}<br><span class="m" style="font-size:13px">{b}</span></span><span class="s" style="font-size:13px;text-align:right">kündigen<br>{f}</span></div>' for n, f, d, b in lst)
    i = (sb() + head("Kündigungsfristen", round_btn("plus"), "sortiert nach der nächsten Frist")
         + f'<div class="pd" style="margin-top:14px">{rows}</div>'
         '<div class="pd s" style="margin-top:16px;font-size:14px">Wir erinnern 14 Tage vorher. Kündigen musst du selbst beim Anbieter.</div>' + tab("fix"))
    return screen(u, i)


# =================================================================== 7 Profil
def profil_mf(u):
    def grp(items):
        o = "".join(f'<div class="r" style="gap:12px;padding:10px 0;border-bottom:1px solid var(--hair)">{logo(ic(a, 18))}<span style="flex:1">{t}</span>{ic("chev", 16)}</div>' for a, t in items)
        return f'<div class="k" style="padding-top:2px;padding-bottom:2px">{o}</div>'
    i = (sb() + '<div style="padding:6px 16px"><span style="font-size:30px;font-weight:700">Mehr</span></div>'
         '<div class="k r" style="gap:14px;margin-top:10px"><span class="o" style="width:54px;height:54px;font-size:20px">NM</span><div style="flex:1"><b>Nutzerkonto</b><div class="t">name@beispiel.de</div></div></div>'
         + grp([("card", "Bankzugänge"), ("bell", "Benachrichtigungen"), ("pie", "Plus freischalten")])
         + grp([("lock", "Sicherheit"), ("doc", "Datenschutz"), ("dots", "Hilfe & Kontakt")])
         + '<div style="text-align:center;margin-top:8px">Abmelden</div>' + tab_mf("dots"))
    return mfscreen(u, i)

def prof_head():
    return sb() + f'<div class="r sp pd" style="padding-top:8px">{round_btn("left", 36)}<span class="h" style="font-size:17px">Profil</span><span style="width:36px"></span></div>'

def kv(a, b, chev=True):
    return f'<div class="r sp hr" style="padding:13px 0;gap:10px"><span>{a}</span><span class="r s" style="gap:4px">{b}{ic("chev", 16) if chev else ""}</span></div>'

def toggle(on=False):
    return (f'<span style="width:44px;height:26px;border-radius:13px;background:{"var(--ink)" if on else "var(--hair)"};position:relative;display:inline-block">'
            f'<span style="position:absolute;top:2px;{"right" if on else "left"}:2px;width:22px;height:22px;border-radius:50%;background:#fff;box-shadow:0 1px 3px rgba(0,0,0,.15)"></span></span>')

def profil_v2(u):
    i = (prof_head()
         + '<div class="pd" style="margin-top:24px"><div class="lab">Dein Monat</div>'
         f'<div style="font:var(--wbig) 27px/1.35 var(--font-head);letter-spacing:-.02em;margin-top:8px">Er beginnt am <u style="text-decoration-thickness:1px;text-underline-offset:5px">1.</u>, bringt '
         f'<u style="text-decoration-thickness:1px;text-underline-offset:5px">{eur(EINKOMMEN)}</u>, und nach den Fixkosten bleiben <span style="font-weight:500">{eur(FREI)}</span> für den Alltag.</div>'
         '<div class="m" style="font-size:13px;margin-top:8px">Unterstrichenes antippen zum Ändern</div></div>'
         '<div class="pd" style="margin-top:26px"><div class="lab">Daten</div>'
         f'<div class="r" style="gap:10px;padding:12px 0;font-size:14px" class="s">{ic("lock", 18)}<span class="s">Alles bleibt auf diesem iPhone. Kein Konto, keine Bank.</span></div>'
         + kv("Export als CSV", "") + kv("Sicherung", "Datei") + f'<div class="r sp hr" style="padding:11px 0"><span>Mit Face ID sperren</span>{toggle()}</div>'
         + kv("Sprache · Währung", "Deutsch · €") + '</div>'
         '<div class="pd" style="margin-top:24px"><div class="lab">Abo</div><div style="font-size:14px;margin-top:8px;line-height:1.5">'
         'Gratis bleibt: Tippen, Monat, Buchungen, 3 Töpfe, 10 Bons im Monat. Voll: 7 Tage gratis, dann <b class="n" style="font-weight:500">29,99 €</b>/Jahr oder <b class="n" style="font-weight:500">3,99 €</b>/Monat.</div></div>'
         '<div class="pd m" style="margin-top:18px;font-size:13px">Hilfe · Datenschutz · keine Finanzberatung</div>')
    return screen(u, i)

def profil_v3(u):
    grp = lambda t, rows: f'<div class="lab pd" style="margin-top:22px;margin-bottom:6px">{t}</div><div style="margin:0 20px;background:var(--surf);border-radius:var(--r);padding:0 16px">{rows}</div>'
    last = lambda s: s.replace('hr"', '"', 1) if False else s
    i = (prof_head()
         + grp("Mein Monat", kv("Monat beginnt am", "1.") + kv("Geld im Monat", eur(EINKOMMEN)) + kv("Währung", "Euro"))
         + grp("Meine Daten", kv("Export CSV", "") + kv("Sicherung", "") + f'<div class="r sp" style="padding:11px 0"><span>Face ID</span>{toggle()}</div>')
         + grp("Abo", kv("Monatsrest Voll", "29,99 €/Jahr") + kv("Hilfe", "") )
         + '<div class="pd m" style="margin-top:14px;font-size:13px">Daten nur auf diesem iPhone · keine Finanzberatung</div>')
    return screen(u, i, ".§ .pnl .hr:last-child{border:0}")

def profil_v4(u):
    i = (prof_head()
         + '<div style="margin:18px 20px 0;padding:18px;border-radius:var(--r);border:1px solid var(--line)"><div class="lab">Monatsrest Voll</div>'
         '<div class="h" style="font-size:22px;margin-top:6px">7 Tage gratis testen</div>'
         '<div class="s" style="font-size:14px;margin-top:6px">Unbegrenzt Bons, alle Töpfe, Erinnerung an Kündigungsfristen, Export. Danach 29,99 €/Jahr – oder gratis weiter.</div>'
         '<span class="btn" style="margin-top:14px;height:46px">Testen</span></div>'
         '<div class="pd" style="margin-top:14px">' + kv("Monatsbeginn", "1.") + kv("Geld im Monat", eur(EINKOMMEN)) + kv("Sprache", "Deutsch") + kv("Export CSV", "") + kv("Sicherung & Face ID", "") + kv("Hilfe", "")
         + '<div class="m" style="font-size:13px;margin-top:12px">Keine Finanzberatung. Daten nur auf diesem iPhone.</div></div>')
    return screen(u, i)

def profil_v5(u):
    sec = lambda t, s, open_=False, body="": (f'<div style="border-bottom:1px solid var(--hair);padding:16px 0"><div class="r sp"><span class="h" style="font-size:17px">{t}</span>'
                                             f'<span class="r m" style="gap:6px;font-size:13px">{s}{ic("down" if not open_ else "down", 16, 1.5, "" if not open_ else "transform:rotate(180deg)")}</span></div>{body}</div>')
    body = "".join(f'<div class="r sp" style="padding:8px 0;font-size:14px"><span class="s">{a}</span><span>{b}</span></div>' for a, b in [("Monatsbeginn", "1. des Monats"), ("Geld im Monat", eur(EINKOMMEN)), ("Währung", "Euro"), ("Sprache", "Deutsch")])
    i = (prof_head() + '<div class="pd" style="margin-top:12px">' + sec("Monat", "", True, '<div style="margin-top:8px">' + body + '</div>')
         + sec("Daten & Export", "nur dieses iPhone") + sec("Sperre", "Face ID aus") + sec("Abo", "gratis") + sec("Hilfe", "") + sec("Datenschutz", "")
         + '<div class="m" style="font-size:12px;margin-top:12px">Das Bon-Foto wird nur zum Lesen geschickt und nicht gespeichert.</div></div>')
    return screen(u, i)


# =================================================================== Bewertung und Zusammenstellung
W8 = {"A": 25, "B": 20, "C": 15, "D": 10, "E": 20, "F": 10}

def bew(A, B, C, D, E, F):
    p = {"A": A, "B": B, "C": C, "D": D, "E": E, "F": F}
    p["summe"] = round(sum(p[k] * W8[k] for k in W8) / 5, 1)
    return p

MF_TXT = "So macht es der Marktführer (nur Vergleich, wird nie gebaut, neutral in Grau): "
BILDSCHIRME = [
    ("monat", "Monat (Start)", [
        (monat_mf, "So macht es der Marktführer (Finanzguru Übersicht)", MF_TXT + "Gesamtsaldo der Konten, runde weiße Karten für Konten, Prognose-Kurve, Budget-Balken, letzte Umsätze.", "marktfuehrer", bew(3, 4, 3, 5, 1, 4)),
        (monat_v2, "Leichte Zahl + Tagesstreifen", "Statt Kontostand und Kartenstapel: eine große, leichte Monatsrest-Zahl, „pro Tag noch“ als Marke, feiner Tagesstreifen mit 31 Säulen und ein Bon-Knopf am Daumen.", "empfehlung", bew(5, 5, 5, 4, 4, 4)),
        (monat_v3, "Pro Tag zuerst + Gläser", "Statt Saldo steht „pro Tag noch“ riesig oben; Töpfe als vier fein gezeichnete Gläser mit Heute-Strich.", "", bew(5, 4, 4, 3, 5, 4)),
        (monat_v4, "Monats-Lineal", "Statt Karten ein einziges Lineal fix · ausgegeben · Rest über die Breite, darunter der Tagesstreifen.", "", bew(4, 4, 5, 3, 4, 4)),
        (monat_v5, "Rechnung von oben nach unten", "Statt Saldo die Rechnung als Zeilen (rein − fix − ausgegeben = Rest), Tagesstreifen auf grauer Fläche.", "", bew(4, 5, 5, 4, 3, 4)),
    ]),
    ("tippen", "Ausgabe tippen", [
        (tippen_mf, "So macht es der Marktführer (Money Manager / Bargeldkonto)", MF_TXT + "Reiter Einnahme/Ausgabe/Umbuchung, Zeilen Datum, Konto, Kategorie, Betrag, Notiz, dann „Speichern“ – 5–6 Tipps.", "marktfuehrer", bew(2, 4, 4, 5, 1, 4)),
        (tippen_v2, "Große Zahl, Topf-Tipp speichert", "Statt Formular und Speichern-Knopf: nur die große, leichte Zahl und eine Topf-Reihe – ein Tipp auf den Topf speichert (3 Tipps), mit „danach pro Tag“.", "empfehlung", bew(5, 5, 5, 4, 4, 4)),
        (tippen_v3, "Topf-Liste unter dem Betrag", "Statt Kategorie-Feld eine Topf-Liste mit Restbetrag, passender Topf oben.", "", bew(5, 5, 4, 4, 3, 4)),
        (tippen_v4, "Mehrere Beträge", "Statt einem Betrag ein Rechenstreifen: mehrere Beträge, eine Summe, ein Topf.", "", bew(3, 4, 4, 3, 4, 4)),
        (tippen_v5, "Ein Satz", "Statt Feldern schreibt man „6,40 Café Ufer“, die App erkennt Betrag, Topf und Tag.", "", bew(4, 4, 3, 2, 4, 2)),
    ]),
    ("bon", "Bon gelesen (KI-Ergebnis)", [
        (bon_mf, "So macht es der Marktführer (Finanzguru Umsatz-Detail)", MF_TXT + "Finanzguru liest keine Bons; nachgezeichnet ist sein Umsatz-Detail: Logo im Kreis, Betrag, Zeilen, Karten für Vertrag und Beleg.", "marktfuehrer", bew(2, 4, 3, 5, 1, 4)),
        (bon_v2, "Bon neben Ergebnis + Posten-Streifen", "Statt Detailkarte: der Bon schräg links, rechts jedes Feld mit „gut lesbar“/„bitte prüfen“, darunter ein feiner Posten-Streifen nach Topf und „Stimmt“.", "empfehlung", bew(5, 4, 5, 4, 5, 4)),
        (bon_v3, "Posten abhaken", "Statt einer Kategorie: jeder Posten mit Haken, daraus zwei Buchungen.", "", bew(3, 4, 5, 3, 4, 4)),
        (bon_v4, "Foto mit Nummern", "Statt Logo und Zeilen: das Foto groß mit nummerierten Fundstellen und gleichen Nummern in der Liste.", "", bew(4, 4, 5, 3, 3, 4)),
        (bon_v5, "Eine Frage", "Statt allem auf einmal eine Frage „Bei Markt am Eck bezahlt? 13,80 €“ mit Ja/Nein.", "", bew(4, 5, 4, 3, 4, 4)),
    ]),
    ("buchungen", "Buchungen", [
        (buch_mf, "So macht es der Marktführer (Finanzguru Umsätze)", MF_TXT + "Suchfeld, Filter-Chips, je Tag eine weiße Karte mit Logo-Kreisen und Beträgen.", "marktfuehrer", bew(4, 4, 3, 5, 1, 4)),
        (buch_v2, "Tage mit Tagesbalken", "Statt Karten mit Logos: offene Tagesabschnitte ohne Kästen, Tagessumme rechts (über Plan farbig), unter jedem Tag ein feiner Balken gegen den Tagesplan.", "empfehlung", bew(5, 5, 4, 4, 4, 4)),
        (buch_v3, "Wochenleiste + Tag", "Statt endloser Liste eine Wochenleiste mit Tagessäulen, darunter der gewählte Tag.", "", bew(4, 4, 4, 3, 5, 4)),
        (buch_v4, "Nach Topf", "Statt nach Tag nach Topf gruppiert, Summe je Topf.", "", bew(3, 5, 4, 3, 3, 4)),
        (buch_v5, "Zeitstrahl", "Statt Karten ein feiner senkrechter Zeitstrahl, gefüllter Punkt = Bon.", "", bew(3, 4, 4, 3, 4, 4)),
    ]),
    ("toepfe", "Töpfe", [
        (toepfe_mf, "So macht es der Marktführer (Finanzguru Budgets)", MF_TXT + "Ring „Noch verfügbar“ oben, Budgets mit Kreis-Symbol und Fortschrittsbalken, „Budget anlegen“.", "marktfuehrer", bew(4, 4, 3, 5, 1, 4)),
        (toepfe_v2, "Gläser mit Heute-Strich", "Statt Ring und Balkenliste: fünf fein gezeichnete Gläser, Füllung = was noch drin ist, gestrichelter Heute-Strich, darunter „je Tag noch“ und November.", "empfehlung", bew(5, 4, 5, 4, 5, 4)),
        (toepfe_v3, "Feine Balken mit Heute-Strich", "Statt Ring dünne Balken je Topf mit einem Strich für heute.", "", bew(5, 5, 4, 4, 3, 5)),
        (toepfe_v4, "Ein Glas groß", "Statt Ring ein gewählter Topf groß als Glas, die anderen klein darunter.", "", bew(3, 4, 4, 3, 4, 4)),
        (toepfe_v5, "Gegen November", "Statt Ring je Topf zwei feine Balken (November, Dezember) und die Topf-Grenze.", "", bew(3, 4, 5, 3, 4, 4)),
    ]),
    ("fix", "Fix (Fixkosten und Verträge)", [
        (fix_mf, "So macht es der Marktführer (Finanzguru Verträge)", MF_TXT + "Summe in Karte, Umschalter Ausgaben/Einnahmen, Vertragsliste mit Logo-Kreisen.", "marktfuehrer", bew(4, 4, 3, 5, 1, 4)),
        (fix_v2, "Monats-Linie + kommt noch/bezahlt", "Statt Logo-Liste eine feine Monatslinie mit den Abbuchungstagen und Heute-Strich, darunter „kommt noch“ und „bezahlt“ getrennt, Kündigungsfrist farbig.", "empfehlung", bew(5, 4, 5, 4, 5, 4)),
        (fix_v3, "Kalender", "Statt Liste ein heller Monatskalender mit Beträgen an den Abbuchungstagen.", "", bew(4, 4, 5, 4, 4, 3)),
        (fix_v4, "Jahressumme", "Statt Monatsliste jede Fixkoste × 12 mit feinem Balken.", "", bew(3, 4, 5, 3, 4, 4)),
        (fix_v5, "Kündigungsfristen", "Statt nach Betrag nach nächster Frist sortiert, Tage bis zur Frist groß.", "", bew(4, 4, 5, 3, 4, 4)),
    ]),
    ("profil", "Profil", [
        (profil_mf, "So macht es der Marktführer (Finanzguru Mehr)", MF_TXT + "Nutzerkonto mit E-Mail, Gruppen-Karten mit Symbolen im Kreis, „Abmelden“.", "marktfuehrer", bew(3, 4, 3, 5, 1, 4)),
        (profil_v2, "Dein Monat als Satz", "Statt Nutzerkonto und Symbolkreisen ein Satz über den eigenen Monat (Unterstrichenes antippen), darunter offene Zeilen ohne Karten, Abo ehrlich ausgeschrieben.", "empfehlung", bew(5, 4, 5, 4, 5, 4)),
        (profil_v3, "Graue Gruppen", "Statt Konto oben drei graue Gruppen (Monat, Daten, Abo) wie in den iPhone-Einstellungen.", "", bew(4, 5, 4, 5, 2, 5)),
        (profil_v4, "Abo oben", "Statt Konto das Abo-Angebot oben in feinem Rahmen, darunter Zeilen.", "", bew(3, 4, 3, 4, 3, 4)),
        (profil_v5, "Aufklappbar", "Statt Kartengruppen aufklappbare Abschnitte mit Kurzstand rechts.", "", bew(4, 4, 4, 3, 4, 4)),
    ]),
]

ABSTAND = {  # sichtbar (Farbe, Schrift, Formen, Symbole, Start, Wortwahl) / Aufbau (a..f) für Platz 1
    "monat": ("666", "anders anders anders anders anders anders", "anders anders anders anders anders gleich",
              ["Große, leichte Monatsrest-Zahl mit „pro Tag noch“-Marke (statt Kontostand)", "Tagesstreifen: 31 feine Säulen gegen gestrichelten Tagesplan, Zukunft als Umriss in Höhe „pro Tag noch“, Heute-Punkt"]),
    "tippen": ("", "anders anders anders anders anders anders", "anders anders anders anders anders anders", []),
    "bon": ("", "anders anders anders anders anders anders", "anders anders anders anders anders anders", []),
    "buchungen": ("", "anders anders anders anders anders gleich", "anders gleich anders gleich anders anders", []),
    "toepfe": ("", "anders anders anders anders anders anders", "anders anders anders anders anders gleich", []),
    "fix": ("", "anders anders anders anders anders anders", "anders anders anders anders anders gleich", []),
    "profil": ("", "anders anders anders anders anders anders", "anders anders gleich anders anders anders", []),
}
SKEYS = ["farbe", "schrift", "formen", "symbole", "start", "wortwahl"]
AKEYS = ["a", "b", "c", "d", "e", "f"]
AUFBAU_TXT = {"a": "Hauptelement", "b": "Anordnung", "c": "Diagrammart", "d": "Hauptknöpfe", "e": "Gruppierung", "f": "Aufteilung"}

BEGRUENDUNG = {
    "monat": "Hauptaufgabe ohne Tipp: Monatsrest groß und leicht, „pro Tag noch“ als einzige farbige Marke, darunter die Rechnung in einer Zeile. "
             "Der Tagesstreifen zeigt sofort teure Tage (Koralle) und was pro Tag noch geht (Umrisse). Bon-Knopf schwarz am Daumen.",
    "tippen": "3 Tipps (＋, Betrag, Topf); der Topf-Tipp speichert. Große leichte Zahl, ruhige Tastatur auf grauen Flächen, Vorschau „danach pro Tag“.",
    "bon": "Bon und Ergebnis nebeneinander: man prüft am Original. Jedes Feld sagt neutral „gut lesbar“ oder „bitte prüfen“ (kein grünes „sicher“), gebucht erst mit „Stimmt“.",
    "buchungen": "Offene Tagesabschnitte statt Karten, Tagessumme rechts und ein feiner Tagesbalken gegen den Plan – teure Tage fallen auf, ohne Logos und Kreise.",
    "toepfe": "Gläser zeigen, was noch drin ist; der gestrichelte Heute-Strich sagt, ob man im Plan ist. Tabelle „je Tag noch“ und November ohne Ring.",
    "fix": "Die Monatslinie beantwortet „wann geht was ab?“ ohne schweren Kalender; getrennt „kommt noch“/„bezahlt“, Kündigungsfrist farbig.",
    "profil": "Ein Satz fasst den Monat zusammen (Monatsbeginn, Geld, Rest für den Alltag), Daten-Hinweis „bleibt auf diesem iPhone“, Abo mit Preis ausgeschrieben.",
}


def build():
    out = {"app": "Monatsrest", "runde": 2, "stand": "14.12.2026", "auftrag": "leicht und modern (Inhaber), Stil-Vorbild Cal AI",
           "leitbild": "Finanzguru (Aufbau), Money Manager (Hand-Eingabe)", "gewichte": W8,
           "summe_formel": "Σ Punkte × Gewicht / 5 (höchstens 100)", "stile": STILE, "bildschirme": []}
    for key, titel, vs in BILDSCHIRME:
        varr = []
        for n, (fn, name, text, marke, b) in enumerate(vs, 1):
            html = fn(f"{key[:3]}{n}")
            varr.append({"name": name, "text": text, "html": html, "marke": marke, "bewertung": b,
                         "bild": f"Apps/Monatsrest/entwuerfe/bilder/{key}-{n}.jpg"})
        _, s, a, mk = ABSTAND[key]
        sd = dict(zip(SKEYS, s.split()))
        ad = dict(zip(AKEYS, a.split()))
        ab = {"sichtbar": sd, "sichtbar_anders": f"{sum(v == 'anders' for v in sd.values())}/6",
              "aufbau": ad, "aufbau_anders": f"{sum(v == 'anders' for v in ad.values())}/6", "markenzeichen": mk}
        out["bildschirme"].append({"key": key, "titel": titel, "varianten": varr, "abstand": ab})
    with open(os.path.join(HERE, "entwuerfe.json"), "w", encoding="utf-8") as fh:
        json.dump(out, fh, ensure_ascii=False, indent=1)
    write_index(out)
    write_stile(out)
    write_bewertung(out)
    for b in out["bildschirme"]:
        print(b["key"], [len(v["html"].encode()) for v in b["varianten"]])


PAGE_CSS = """
:root{--p-bg:#F6F7F9;--p-card:#FFFFFF;--p-ink:#15171C;--p-sub:#5F6470;--p-line:#E3E6EB}
@media (prefers-color-scheme:dark){:root:not([data-theme=light]){--p-bg:#0E0F12;--p-card:#1A1C21;--p-ink:#F2F3F5;--p-sub:#A3A8B2;--p-line:#2A2D34}}
:root[data-theme=dark]{--p-bg:#0E0F12;--p-card:#1A1C21;--p-ink:#F2F3F5;--p-sub:#A3A8B2;--p-line:#2A2D34}
body{margin:0;background:var(--p-bg);color:var(--p-ink);font:15px/1.45 system-ui,sans-serif}
header{position:sticky;top:0;z-index:5;background:var(--p-bg);border-bottom:1px solid var(--p-line);padding:12px 16px}
h1{font-size:19px;margin:0 0 8px;font-weight:600} h2{font-size:21px;margin:28px 0 4px;font-weight:600}
.st{display:flex;gap:8px;overflow-x:auto;padding-bottom:4px}
.st button{display:flex;gap:8px;align-items:flex-start;text-align:left;min-width:220px;max-width:260px;border:1px solid var(--p-line);background:var(--p-card);padding:9px;border-radius:12px;cursor:pointer;font:inherit;font-size:13px;color:var(--p-ink)}
.st button.on{border-color:var(--p-ink);box-shadow:inset 0 0 0 1px var(--p-ink)}
.st i{flex:none;width:28px;height:28px;border-radius:8px;background:linear-gradient(90deg,var(--b) 0 50%,var(--a) 50%);border:1px solid var(--p-line)}
.st small{color:var(--p-sub)} .dk{margin-left:auto;font-size:13px;color:var(--p-sub)}
main{padding:0 16px 60px} .ab{color:var(--p-sub);margin:0 0 10px;max-width:900px}
.row{display:flex;gap:18px;overflow-x:auto;padding-bottom:10px}
figure{margin:0;flex:none;width:254px} .ph{width:254px;height:550px;overflow:hidden;border:1px solid var(--p-line);border-radius:22px;background:#fff}
.sc{transform:scale(.6513);transform-origin:0 0;width:390px}
figure.empfehlung .ph{outline:2px solid var(--p-ink);outline-offset:3px}
figcaption{font-size:13px;padding-top:8px} figcaption p{margin:4px 0;color:var(--p-sub)} .bw{font-variant-numeric:tabular-nums}
em{display:table;font-style:normal;font-size:11px;font-weight:600;padding:2px 8px;margin-bottom:4px;border-radius:999px}
em.mf{background:var(--p-line);color:var(--p-ink)} em.p1{background:var(--p-ink);color:var(--p-bg)}
"""

def write_index(d):
    links = "".join(s["fonts"] for s in d["stile"])
    emp = next(i for i, s in enumerate(d["stile"]) if s["marke"] == "empfehlung")
    btns = ""
    for i, s in enumerate(d["stile"]):
        v = s["vars"]
        btns += (f'<button data-i="{i}" style="--b:{v["--bg"]};--a:{v["--ac"]}"><i></i><span><b>{s["name"]}</b>'
                 f'{" · Empfehlung" if s["marke"] else ""}<br><small>{s["schrift"]}</small></span></button>')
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
    styles_js = json.dumps([[s["vars"], s["dark"]] for s in d["stile"]], ensure_ascii=False)
    html = f"""<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Monatsrest Entwürfe 2</title>{links}<style>{PAGE_CSS}</style></head><body>
<header><h1>Monatsrest · Runde 2 „leicht und modern“ · 7 Bildschirme × 5 Entwürfe</h1><div class="st">{btns}<label class="dk"><input type="checkbox" id="dk"> Dunkelmodus</label></div></header>
<main id="m">{secs}</main>
<script>
const S={styles_js};const m=document.getElementById('m');const bs=[...document.querySelectorAll('.st button')];const dk=document.getElementById('dk');let cur={emp};
function pick(i){{cur=i;const v=S[i][dk.checked?1:0];Object.entries(v).forEach(([k,x])=>m.style.setProperty(k,x));bs.forEach((b,j)=>b.classList.toggle('on',j==i));try{{localStorage.setItem('mr2-stil',i)}}catch(e){{}}}}
bs.forEach(b=>b.onclick=()=>pick(+b.dataset.i));dk.onchange=()=>pick(cur);try{{const x=localStorage.getItem('mr2-stil');if(x!==null)cur=+x}}catch(e){{}}pick(cur);
</script></body></html>"""
    with open(os.path.join(HERE, "index.html"), "w", encoding="utf-8") as fh:
        fh.write(html)


def write_stile(d):
    links = "".join(s["fonts"] for s in d["stile"])
    start = next(v for v in d["bildschirme"][0]["varianten"] if v["marke"] == "empfehlung")
    figs = ""
    for i, s in enumerate(d["stile"]):
        vv = ";".join(f"{k}:{v}" for k, v in s["vars"].items())
        figs += (f'<figure class="{s["marke"]}"><div class="ph" style="{vv}"><div class="sc">{start["html"].replace("mon2", "mon2s" + str(i))}</div></div>'
                 f'<figcaption>{"<em class=p1>Empfehlung</em>" if s["marke"] else ""}<b>{chr(65 + i)} · {s["name"]}</b><p>{s["inspiration"]}</p><p>{s["schrift"]}</p>'
                 f'<p>Hintergrund {s["vars"]["--bg"]} · Fläche {s["vars"]["--surf"]} · Akzent {s["vars"]["--ac"]} · Ecken {s["vars"]["--r"]}</p></figcaption></figure>')
    html = f"""<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Monatsrest Grundstile</title>{links}<style>{PAGE_CSS} figure{{width:300px}} .ph{{width:300px;height:649px}} .sc{{transform:scale(.7692)}}</style></head><body>
<header><h1>Monatsrest · 4 leichte Grundstile am Start-Bildschirm</h1></header><main><div class="row" style="margin-top:20px">{figs}</div></main></body></html>"""
    with open(os.path.join(HERE, "stile.html"), "w", encoding="utf-8") as fh:
        fh.write(html)


SELBST = {  # ehrliche Selbstprüfung je Platz-1-Kandidat (nach Ansicht der gerenderten Bilder)
    "monat": ("Ja, weitgehend: viel Weiß, eine große Zahl in 300er-Strich, feine Säulen, ein schwarzer Knopf – nahe an Cal AI, ohne Ring. "
              "Etwas voll im unteren Drittel (Fix + Heute + Knopf).",
              "Teilweise: die Pille „46,50 € pro Tag noch“ mit Punkt, der runde Profil-Knopf und der schwarze Pillen-Knopf sind heute Standard. "
              "Eigen machen es der Tagesstreifen (Umriss-Zukunft, Heute-Punkt) und die Rechenzeile – deshalb E 4, nicht 5."),
    "tippen": ("Ja: nur Zahl, Topf-Reihe und ruhige graue Tasten.",
               "Große Zahl + Zifferntastatur ist das übliche Muster aller Rechner-Apps; eigen ist nur „Topf-Tipp speichert“ und „danach pro Tag“. E 4."),
    "bon": ("Ja: Bon als leicht schräges Papier auf Weiß, Felder als offene Zeilen, eine Farbe nur für „bitte prüfen“.",
            "Nein: Bon neben Ergebnis und der Posten-Streifen kommen aus der Sache; keine Karten, keine Symbolkreise."),
    "buchungen": ("Ja, aber dichter als die anderen Seiten (viele Zeilen); die feinen Tagesbalken wirken leicht.",
                  "Gering: eine Liste nach Tag ist überall gleich; eigen sind Tagesbalken mit Plan-Strich und die farbige Tagessumme. E 4."),
    "toepfe": ("Ja: fünf dünn gezeichnete Gläser mit grauer Füllung, eine Farbe nur für knappe Töpfe.",
               "Nein: kein Ring, keine Fortschrittsbalken-Liste; Gläser mit Heute-Strich sind Markenzeichen."),
    "fix": ("Ja: eine feine Linie statt Kalender-Raster, große leichte Summe.",
            "Nein: Monatslinie mit Heute-Strich und Trennung „kommt noch/bezahlt“ ist eigen; Liste ohne Logos."),
    "profil": ("Ja: ein Satz in leichter Schrift statt Kontokarte, offene Zeilen, iOS-Schalter.",
               "Nein für den Satz; die Zeilen darunter sind bewusst vertraut (iOS-Einstellungen)."),
}

def write_bewertung(d):
    L = ["# Monatsrest – Bewertung Runde 2 „leicht und modern“", "",
         "Stand 14.12.2026 · Auftrag Inhaber: alle Grundstile und Varianten neu, leicht und modern (Bezug Cal AI), kein Beige, keine Retro-/Formular-Optik.",
         "Gewichte A25 B20 C15 D10 E20 F10, Summe = Σ Punkte × Gewicht / 5 (höchstens 100). E schließt das Sperrkriterium „leicht & modern“ ein: "
         "wer schwer/altbacken wirkt, bekommt höchstens E 2.",
         "A Hauptaufgabe schnell · B lesbar · C ehrlich · D vertrauter Ablauf · E eigenständig/kein KI-Look/leicht · F baubar (8 Sprachen, große Schrift, kleine iPhones).",
         "Bewerter: Claude (Entwurfs-Agent). Bilder im Empfehlungs-Stil „Frühlicht“: `bilder/<bildschirm>-<1..5>.jpg` (Variante 1 = Marktführer, neutral grau nachgezeichnet).",
         "Vorige Runde (Überweisungsträger): `alt/`.", "",
         "## Grundstile", "",
         "| | Stil | Hintergrund / Fläche | Akzent | Schriften | Ecken | Urteil |", "|---|---|---|---|---|---|---|"]
    ur = {"fruehlicht": "**Platz 1** – am nächsten an „leicht wie Cal AI“, Koralle nur als Signal, Schwarz als Knopf; warm genug für Geld ohne Beige.",
          "glashaus": "2 – ruhig und frisch; Grün als Knopf liest sich aber als „alles gut“ und konkurriert mit „über Plan“-Rot (zwei Signalfarben).",
          "himbeere": "3 – eigenständig, Bricolage gibt Charakter; Himbeere auf Knopf und Warnung zugleich ist doppeldeutig.",
          "kobaltluft": "4 – sehr fein (Geist 200), aber am nächsten am Fintech-Standard (Blau + Grotesk); Blau + Rot = zwei Farben."}
    for i, st in enumerate(d["stile"]):
        v = st["vars"]
        L.append(f"| {chr(65 + i)} | {st['name']} | `{v['--bg']}` / `{v['--surf']}` | `{v['--ac']}` (Knopf `{v['--btn']}`) | {st['schrift']} | {v['--r']} | {ur[st['key']]} |")
    L += ["", "Inspiration je Stil und Hintergrund-Prüfung (Farbton/Sättigung, Beige-Sperre): `stile.html`, `hintergrund-pruefung.md` (Skript `pruefe_hintergrund.py`, alle „ok“).",
          "Alle Hauptschriften sind Google-Fonts-Grotesks, keine davon Inter/Roboto/SF/Helvetica, keine Buch-Serife; keine der vergebenen Stilwelten "
          "(Signalgelb+Schwarz, Bonrot+Golos, Ultramarin+Archivo, Pflaume+Schibsted, Violett+Archivo, Taschenkalender-Rot+Schibsted).", ""]
    for b in d["bildschirme"]:
        ab = b["abstand"]
        L += [f"## {b['titel']}", "", "| Nr | Variante | Unterschied zum Marktführer | Marke | A | B | C | D | E | F | Summe |", "|---|---|---|---|---|---|---|---|---|---|---|"]
        for n, v in enumerate(b["varianten"], 1):
            w = v["bewertung"]
            mk = {"marktfuehrer": "Marktführer (nur Vergleich)", "empfehlung": "**Platz 1**"}.get(v["marke"], "")
            txt = v["text"].replace(MF_TXT, "")
            L.append(f"| {n} | {v['name']} | {txt} | {mk} | {w['A']} | {w['B']} | {w['C']} | {w['D']} | {w['E']} | {w['F']} | {w['summe']} |")
        sx = ", ".join(f"{k} {x}" for k, x in ab["sichtbar"].items())
        ax = ", ".join(f"{k} ({AUFBAU_TXT[k]}) {x}" for k, x in ab["aufbau"].items())
        L += ["", f"**Abstand Platz 1 ↔ Marktführer:** sichtbar {ab['sichtbar_anders']} ({sx}); Aufbau {ab['aufbau_anders']} ({ax}).",
              f"**Begründung Platz 1:** {BEGRUENDUNG[b['key']]}"]
        if ab["markenzeichen"]:
            L.append("**Markenzeichen Start:** " + " · ".join(ab["markenzeichen"]) + " (dazu auf Variante 3: Töpfe als Gläser mit Heute-Strich).")
        a1, a2 = SELBST[b["key"]]
        L += [f"**Selbstprüfung – wirkt das leicht und modern wie eine aktuelle Spitzen-App (Bezug Cal AI)?** {a1}",
              f"**Selbstprüfung – sieht das nach KI-/Claude-Standarddesign aus?** {a2}", ""]
    L += ["## Empfehlung", "",
          "| Bildschirm | Platz 1 | Summe |", "|---|---|---|"]
    for b in d["bildschirme"]:
        n, v = next((n, v) for n, v in enumerate(b["varianten"], 1) if v["marke"] == "empfehlung")
        L.append(f"| {b['titel']} | V{n} {v['name']} | {v['bewertung']['summe']} |")
    L += ["", "Grundstil: **Frühlicht** (A). Zweitwahl Glashaus.", "",
          "## Hinweise", "",
          "- Die Marktführer-Nachzeichnung ist absichtlich neutral grau mit Systemschrift (eigene feste Werte, nicht umschaltbar); der echte Marktführer ist Petrol/Türkis.",
          "- KI-Look-Prüfung: keine 2×2-Kacheln, keine Symbole im Farbkreis (nur Nachzeichnung), kein Ring (nur Nachzeichnung Töpfe), keine Verläufe/Glas, "
          "keine Emoji, keine Begrüßung, keine zentrierten Leerzustände; graue Flächen nur gezielt (Pille, Suchfeld, Tasten), sonst offene Zeilen mit 1-px-Linien.",
          "- Bekannte Schwächen: Monat Platz 1 unten dicht; Tippen V2 Topf-Reihe bricht bei langen Sprachen um (gewollt, 2 Zeilen); Buchungen bleibt Liste nach Tag (3/6 Aufbau, Mindestmaß).",
          "- Blinde Zweitbewertung: `astra-eingabe-v2/` (gemischt, ohne Empfehlung).", ""]
    with open(os.path.join(HERE, "bewertung.md"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(L))


if __name__ == "__main__":
    build()
