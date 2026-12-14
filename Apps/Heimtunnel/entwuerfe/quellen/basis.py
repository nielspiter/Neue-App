# Gemeinsame Bausteine für die Entwürfe Fassung 2 (leicht und modern). Jede Variante: statisches HTML 390x844, kein Script,
# Farben/Schriften/Radien/Schatten NUR über CSS-Variablen aus stile.py (--bg --fg --mute --ac --ac2 --warn --ok --on-ac --card --line --hair
# --radius --stroke --shadow --w-num --font --font-head --font-mono).
#
# Regeln (bindend): leicht und modern (Vorbild Cal AI): viel Weißraum, feine Linien (1 px var(--hair)/var(--line)), große LEICHTE Zahlen
# (font-weight:var(--w-num)), Titel 500–600 (nie 800/900), Knöpfe sanft gerundet, Schatten nur var(--shadow), höchstens 2 Akzentfarben je Bildschirm.
# Verboten: dicke Rahmen/Balken, schwarze Flächen/Bänder, harte Kanten als Motiv, Retro/Papier/Stempel/Etiketten, Großbuchstaben-Etiketten in Fettschrift,
# 2x2-Kacheln mit Zahl + grauem Untertitel, Symbol im farbigen Kreis vor jeder Zeile, Fortschrittsring als Hauptelement, Verläufe, Glas, Emoji.
import sys, os

sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "alt", "quellen"))

BASE = ("&{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:400 16px/1.4 var(--font);text-align:left;"
        "-webkit-font-smoothing:antialiased}"
        "*{box-sizing:border-box;margin:0;padding:0}"
        ".h{font-family:var(--font-head)}.m{color:var(--mute)}.mo{font-family:var(--font-mono)}.w{color:var(--warn)}.a{color:var(--ac)}.ok{color:var(--ok)}"
        ".k{font-size:13px;font-weight:500;color:var(--mute);letter-spacing:.01em}"
        ".dot{display:inline-block;width:8px;height:8px;border-radius:50%;background:var(--ok);margin-right:7px;vertical-align:1px}"
        ".dot.w{background:var(--warn)}.dot.b{background:var(--ac2)}.dot.o{background:var(--line)}"
        ".n{font-family:var(--font-head);font-weight:var(--w-num);letter-spacing:-.02em}"
        ".sb{height:44px;padding:15px 28px 0;font-size:15px;font-weight:600;display:flex;justify-content:space-between}")

# Eigene Menüleiste (leicht): feine Linien-Symbole, aktiver Reiter = Tinte + kleiner Punkt darunter, keine Kästen
TB = (".tb{position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:1px solid var(--hair);display:flex;padding:8px 10px 0}"
      ".tb b{flex:1;text-align:center;font-size:11px;font-weight:500;color:var(--mute);position:relative}"
      ".tb svg{display:block;margin:4px auto 3px;width:24px;height:24px;fill:none;stroke:currentColor;stroke-width:1.5;stroke-linecap:round;stroke-linejoin:round}"
      ".tb .on{color:var(--fg)}.tb .on:after{content:'';position:absolute;left:50%;margin-left:-2px;bottom:-7px;width:4px;height:4px;border-radius:50%;background:var(--ac)}")
TB_NAMES = ["Unterwegs", "Zuhause", "Tagebuch", "Ich"]
TB_ICON = {"Unterwegs": '<circle cx=4 cy=18 r=2 /><circle cx=20 cy=6 r=2 /><path d="M6 18h5a3 3 0 0 0 3-3v-6a3 3 0 0 1 3-3h1"/>',
           "Zuhause": '<path d="M3 11l9-7 9 7M6 9v11h12V9M12 14v3"/>',
           "Tagebuch": '<path d="M5 4h14v16H5zM9 9h6M9 13h6M9 17h3"/>',
           "Ich": '<circle cx=12 cy=8 r=3.5 /><path d="M5 20c1-4 4-6 7-6s6 2 7 6"/>'}

# Hauptknopf (leicht): Akzentfläche, sanft gerundet, weicher Schatten, Schrift 600
GO = (".go{position:absolute;left:20px;right:20px;bottom:104px;height:58px;background:var(--ac);color:var(--on-ac);border-radius:var(--radius);"
      "box-shadow:var(--shadow);display:flex;align-items:center;justify-content:center;gap:10px;font:600 18px var(--font-head)}"
      ".go small{font:400 14px var(--font);opacity:.8}")


def go(t, s=""):
    return "<div class=go><span>%s</span>%s</div>" % (t, ("<small>%s</small>" % s) if s else "")


def scope(css, X):
    out = []
    for chunk in css.split("}"):
        if "{" not in chunk:
            continue
        sel, rule = chunk.split("{", 1)
        sels = []
        for s in sel.split(","):
            s = s.strip()
            sels.append("." + X if s == "&" else (("." + X + s[1:]) if s.startswith("&") else "." + X + " " + s))
        out.append(",".join(sels) + "{" + rule + "}")
    return "".join(out)


def page(X, css, body, tab=None):
    t = ""
    if tab:
        css += TB
        t = "<nav class=tb>" + "".join("<b%s><svg viewBox='0 0 24 24'>%s</svg>%s</b>" % (" class=on" if n == tab else "", TB_ICON[n], n) for n in TB_NAMES) + "</nav>"
    sb = "<div class=sb><span>9:41</span><span>•••</span></div>"
    return '<div class="%s"><style>%s</style>%s%s%s</div>' % (X, scope(BASE + css, X), sb, body, t)


def V(name, text, marke, X, css, body, tab=None):
    """marke: '' | 'empfehlung' (genau eine je Bildschirm, vorläufig – Abstimmung entscheidet)."""
    return dict(name=name, text=text, marke=marke, html=page(X, css, body, tab))


def strecke(w=350, prot=False, labels=True, wlan="Café-WLAN", wlan2="offen, kein Kennwort", ziel="Zuhause", ziel2="FRITZ!Box 7590"):
    """Markenzeichen 1 (leicht): feine Strecke iPhone · WLAN · Zuhause. Geschützt = durchgezogene Akzentlinie, ungeschützt = feine gepunktete Warnlinie."""
    x1, x2, x3 = 6, w // 2, w - 6
    if prot:
        seg = ('<line x1=%d y1=30 x2=%d y2=30 style="stroke:var(--ok);stroke-width:var(--stroke);stroke-linecap:round"/>' % (x1, x3))
    else:
        seg = ('<line x1=%d y1=30 x2=%d y2=30 style="stroke:var(--warn);stroke-width:var(--stroke);stroke-dasharray:1 7;stroke-linecap:round"/>' % (x1, x2) +
               '<line x1=%d y1=30 x2=%d y2=30 style="stroke:var(--line);stroke-width:1"/>' % (x2, x3))
    st = ('<circle cx=%d cy=30 r=5 style="fill:var(--fg)"/>' % x1 +
          '<circle cx=%d cy=30 r=5 style="fill:var(--bg);stroke:%s;stroke-width:1.5"/>' % (x2, "var(--ok)" if prot else "var(--warn)") +
          '<circle cx=%d cy=30 r=7 style="fill:%s"/>' % (x3, "var(--ok)" if prot else "var(--line)"))
    t = ""
    if labels:
        t = ('<text x=%d y=12 text-anchor=middle style="fill:%s;font:500 11px var(--font)">%s</text>' % ((x1 + x2) // 2, "var(--ok)" if prot else "var(--warn)", "geschützt" if prot else "ungeschützt") +
             '<text x=%d y=12 text-anchor=middle style="fill:var(--mute);font:400 11px var(--font)">%s</text>' % ((x2 + x3) // 2, "Tunnel steht" if prot else "Tunnel aus") +
             '<text x=%d y=58 style="fill:var(--fg);font:500 13px var(--font)">Dieses iPhone</text>' % (x1 - 6) +
             '<text x=%d y=58 text-anchor=middle style="fill:var(--fg);font:500 13px var(--font)">%s</text>' % (x2, wlan) +
             '<text x=%d y=58 text-anchor=end style="fill:var(--fg);font:500 13px var(--font)">%s</text>' % (x3 + 6, ziel) +
             '<text x=%d y=75 style="fill:var(--mute);font:400 12px var(--font)">iPhone 15</text>' % (x1 - 6) +
             '<text x=%d y=75 text-anchor=middle style="fill:var(--mute);font:400 12px var(--font)">%s</text>' % (x2, wlan2) +
             '<text x=%d y=75 text-anchor=end style="fill:var(--mute);font:400 12px var(--font)">%s</text>' % (x3 + 6, ziel2))
    return '<svg width=%d height=82 style="display:block;overflow:visible">%s%s%s</svg>' % (w, seg, st, t)


def marktfuehrer(key):
    """Variante 1 = Nachzeichnung des Marktführers (NordVPN) aus Fassung 1, unverändert (nur Vergleich, wird nie gebaut)."""
    from bildschirme import S as ALT  # alt/quellen/bildschirme.py
    v = dict(ALT[key][0])
    v["marke"] = "marktfuehrer"
    return v
