#!/usr/bin/env python3
"""Sepalio – leichte Entwürfe. Schreibt je Stil und Bildschirm eine HTML-Datei (390x844) und index.html.

Aufruf: python3 gen.py   (danach python3 render.py für die PNGs)
"""
import json
import os

HIER = os.path.dirname(os.path.abspath(__file__))
STILE = json.load(open(os.path.join(HIER, "stile.json"), encoding="utf-8"))["stile"]

# ---------------------------------------------------------------- Symbole (eine Strichstärke)
P = {
    "entdecken": '<circle cx="12" cy="12" r="8.5"/><path d="M15 9l-1.8 4.2L9 15l1.8-4.2z"/>',
    "diagnose": '<path d="M3.5 12h4l2-4.5 4 9 2-4.5h5"/>',
    "bestimmen": '<path d="M4 8.5V6.5A2.5 2.5 0 0 1 6.5 4h2M15.5 4h2A2.5 2.5 0 0 1 20 6.5v2M20 15.5v2a2.5 2.5 0 0 1-2.5 2.5h-2M8.5 20h-2A2.5 2.5 0 0 1 4 17.5v-2"/><circle cx="12" cy="12" r="3"/>',
    "garten": '<path d="M5.5 18.5C5.5 10.5 10 5.5 18.5 5.5c0 8.5-5 13-13 13z"/><path d="M5.5 18.5l7.5-7.5"/>',
    "profil": '<circle cx="12" cy="8.5" r="3.5"/><path d="M5 19.5c1.3-3.3 3.9-5 7-5s5.7 1.7 7 5"/>',
    "zurueck": '<path d="M14.5 5.5L8 12l6.5 6.5"/>',
    "teilen": '<path d="M12 3.5v11M8.5 7L12 3.5 15.5 7M6 11v7.5A1.5 1.5 0 0 0 7.5 20h9a1.5 1.5 0 0 0 1.5-1.5V11"/>',
    "weiter": '<path d="M10 6.5l5.5 5.5-5.5 5.5"/>',
    "plus": '<path d="M12 5.5v13M5.5 12h13"/>',
    "haken": '<path d="M6 12.5l4 4L18 8"/>',
    "warn": '<path d="M12 4.5l8.5 15h-17z"/><path d="M12 10v4.2M12 16.8v.2"/>',
    "mehr": '<circle cx="6.5" cy="12" r=".6"/><circle cx="12" cy="12" r=".6"/><circle cx="17.5" cy="12" r=".6"/>',
}


def ic(name, size=24, cls="ic", sw=1.6):
    return (f'<svg class="{cls}" width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" '
            f'stroke="currentColor" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round">{P[name]}</svg>')


# ---------------------------------------------------------------- Pflanzenbilder (nur in Fotos Grüntöne)
WAND = "#E7EBE6"
G1, G2, G3 = "#6F8E76", "#85A38A", "#9DB7A0"


def monstera(x, y, s, rot, col):
    schlitze = ("M-58 -12L-26 -5M-50 14L-22 8M-36 36L-14 22M-46 -36L-20 -22"
                "M58 -12L26 -5M50 14L22 8M36 36L14 22M46 -36L20 -22")
    return (f'<g transform="translate({x} {y}) rotate({rot}) scale({s})">'
            f'<path d="M0 58C-12 50-60 32-61-6C-62-42-30-62 0-50C30-62 62-42 61-6C60 32 12 50 0 58Z" fill="{col}"/>'
            f'<path d="{schlitze}" stroke="{WAND}" stroke-width="5" stroke-linecap="round"/>'
            f'<path d="M0 56L0-46" stroke="#B9CDBB" stroke-width="1.6" stroke-linecap="round" opacity=".7"/></g>')


def herz(x, y, s, rot, col):
    return (f'<g transform="translate({x} {y}) rotate({rot}) scale({s})">'
            f'<path d="M0 30C-20 12-22-12 0-30C22-12 20 12 0 30Z" fill="{col}"/>'
            f'<path d="M0 28L0-26" stroke="#B9CDBB" stroke-width="1.2" opacity=".7"/></g>')


def topf(cx, by, w, h):
    return (f'<path d="M{cx - w / 2} {by - h}h{w}l-{w * 0.08} {h}h-{w * 0.84}z" fill="#D5D8DC"/>'
            f'<rect x="{cx - w / 2 - 3}" y="{by - h}" width="{w + 6}" height="8" rx="2" fill="#C9CDD2"/>')


def foto(w, h, art="monstera", punkte=None, r=None, krank=False):
    rr = r if r is not None else "var(--radius-foto)"
    g = []
    if art == "monstera":
        cx, by = w * 0.5, h + 6
        g.append(f'<path d="M{cx} {by - 40}C{cx - 10} {h * 0.55} {cx - 50} {h * 0.42} {cx - 70} {h * 0.36}" stroke="{G1}" stroke-width="3" fill="none"/>')
        g.append(f'<path d="M{cx} {by - 40}C{cx + 6} {h * 0.5} {cx + 40} {h * 0.3} {cx + 58} {h * 0.26}" stroke="{G1}" stroke-width="3" fill="none"/>')
        g.append(monstera(cx - 72, h * 0.36, w / 520, -28, G2))
        g.append(monstera(cx + 62, h * 0.28, w / 430, 22, G1))
        g.append(monstera(cx - 4, h * 0.62, w / 600, -4, G3))
        g.append(topf(cx, by, w * 0.34, h * 0.22))
    elif art == "efeu":
        cx = w * 0.5
        for i, (dx, dy, rot, c) in enumerate([(-40, .30, -30, G1), (10, .22, 10, G2), (46, .40, 34, G1),
                                              (-18, .52, -12, G3), (30, .62, 20, G2), (-46, .70, -40, G1)]):
            g.append(herz(cx + dx * w / 240, h * dy, w / 260, rot, c))
        g.append(topf(cx, h + 6, w * 0.4, h * 0.24))
    elif art == "feige":
        cx = w * 0.5
        g.append(f'<path d="M{cx} {h}L{cx} {h * 0.18}" stroke="#8D9A8F" stroke-width="3"/>')
        for dy, side, c in [(.22, -1, G1), (.32, 1, G2), (.44, -1, G2), (.54, 1, G1), (.66, -1, G3)]:
            g.append(herz(cx + side * w * 0.12, h * dy, w / 300, side * 62, c))
        g.append(topf(cx, h + 6, w * 0.36, h * 0.22))
    elif art == "blatt":
        g.append(herz(w * 0.5, h * 0.52, w / 78, 18, G2))
        if krank:
            for (px, py, pr) in [(.42, .40, .07), (.58, .58, .05), (.47, .66, .04), (.36, .58, .03)]:
                g.append(f'<circle cx="{w * px}" cy="{h * py}" r="{w * pr}" fill="#C8B98A" opacity=".85"/>')
                g.append(f'<circle cx="{w * px}" cy="{h * py}" r="{w * pr * .45}" fill="#A99A6E" opacity=".7"/>')
    elif art == "erde":
        g.append(f'<rect x="0" y="{h * .55}" width="{w}" height="{h * .45}" fill="#C4C7C2"/>')
        g.append(f'<path d="M{w * .5} {h * .58}L{w * .5} {h * .2}" stroke="{G1}" stroke-width="3"/>')
        g.append(herz(w * .38, h * .3, w / 220, -50, "#A9B48F"))
        g.append(herz(w * .62, h * .26, w / 220, 50, G2))
    marks = ""
    for i, (px, py) in enumerate(punkte or []):
        marks += (f'<g transform="translate({w * px} {h * py})"><circle r="12" fill="#fff"/>'
                  f'<circle r="12" fill="none" stroke="var(--ac)" stroke-width="1.5"/>'
                  f'<text y="4.3" text-anchor="middle" font-size="12" font-weight="600" fill="var(--ac)" '
                  f'font-family="var(--font-num)">{i + 1}</text></g>')
    return (f'<svg class="foto" width="{w}" height="{h}" viewBox="0 0 {w} {h}" style="border-radius:{rr}">'
            f'<rect width="{w}" height="{h}" fill="{WAND}"/>{"".join(g)}{marks}</svg>')


# ---------------------------------------------------------------- Marken-Bausteine
def sicherheit(stufe, text):
    bars = "".join(f'<i class="{"an" if i < stufe else ""}"></i>' for i in range(3))
    return f'<div class="sicher"><span class="bars">{bars}</span><span>{text}</span></div>'


def giessstreifen(tage, heute=2):
    namen = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]
    daten = [14, 15, 16, 17, 18, 19, 20]
    out = []
    for i, t in enumerate(tage):
        punkt = {"g": '<b class="p voll"></b>', "p": '<b class="p ring"></b>', "-": '<b class="p leer"></b>'}[t]
        out.append(f'<div class="tag{" heute" if i == heute else ""}"><span class="tn">{namen[i]}</span>'
                   f'<span class="td">{daten[i]}</span>{punkt}</div>')
    return f'<div class="streifen">{"".join(out)}</div>'


def lichtbalken(stufe):
    namen = ["Dunkel", "Schatten", "Halbschatten", "Hell", "Sonne"]
    zeig = {0, len(namen) - 1}
    b = "".join(f'<div class="lb{" an" if i < stufe else ""}{" akt" if i == stufe - 1 else ""}{" re" if i == len(namen) - 1 else ""}">'
                f'<i></i><span>{n if i in zeig else "&nbsp;"}</span></div>' for i, n in enumerate(namen))
    return f'<div class="licht">{b}</div>'


def giftzeile(kurz=False):
    q = "" if kurz else '<div class="gq">Calciumoxalat im Saft · Quelle: ASPCA, Tox Info Suisse</div>'
    zell = "".join(f'<div><span class="gw">{w}</span><b class="{c}">{z}</b></div>'
                   for w, z, c in [("Katze", "giftig", "rot"), ("Hund", "giftig", "rot"), ("Kind", "Vorsicht", "org")])
    return f'<div class="gift"><div class="gz">{zell}</div>{q}</div>'


def statusleiste():
    return ('<div class="status"><span>9:41</span><span class="si">'
            '<svg width="17" height="11" viewBox="0 0 17 11"><rect x="0" y="7" width="3" height="4" rx="1"/><rect x="4.5" y="5" width="3" height="6" rx="1"/>'
            '<rect x="9" y="2.5" width="3" height="8.5" rx="1"/><rect x="13.5" y="0" width="3" height="11" rx="1"/></svg>'
            '<svg width="15" height="11" viewBox="0 0 15 11"><path d="M7.5 2.2c2.2 0 4.2.8 5.7 2.2l1.1-1.2A9.8 9.8 0 0 0 7.5.5 9.8 9.8 0 0 0 .7 3.2l1.1 1.2a8.3 8.3 0 0 1 5.7-2.2zm0 3.4c1.3 0 2.5.5 3.4 1.3l1.1-1.2a6.6 6.6 0 0 0-9 0l1.1 1.2c.9-.8 2.1-1.3 3.4-1.3zm0 3.3L9.4 7a2.8 2.8 0 0 0-3.8 0z"/></svg>'
            '<svg width="25" height="12" viewBox="0 0 25 12"><rect x=".5" y=".5" width="21" height="11" rx="3.5" fill="none" stroke="currentColor" opacity=".4"/>'
            '<rect x="2" y="2" width="18" height="8" rx="2"/><path d="M23 4v4c.8-.3 1.3-1.1 1.3-2S23.8 4.3 23 4z" opacity=".4"/></svg>'
            '</span></div>')


def tabbar(aktiv):
    items = [("entdecken", "Entdecken"), ("diagnose", "Diagnose"), ("bestimmen", "Bestimmen"),
             ("garten", "Mein Garten"), ("profil", "Profil")]
    out = []
    for key, name in items:
        if key == "bestimmen":
            out.append(f'<div class="tab mitte"><span class="mk">{ic(key, 22, sw=1.7)}</span><span>{name}</span></div>')
        else:
            out.append(f'<div class="tab{" an" if key == aktiv else ""}">{ic(key, 24)}<span>{name}</span></div>')
    return f'<nav class="tabbar">{"".join(out)}</nav>'


def nav(titel, rechts="teilen"):
    r = ic(rechts, 22) if rechts else "<span></span>"
    return f'<div class="nav">{ic("zurueck", 22)}<span class="nt">{titel}</span>{r}</div>'


def zeile(links, rechts="", sub="", thumb="", pfeil=True, cls=""):
    s = f'<span class="sub">{sub}</span>' if sub else ""
    p = ic("weiter", 18, "chev") if pfeil else ""
    return (f'<div class="zeile {cls}">{thumb}<div class="zt"><span>{links}</span>{s}</div>'
            f'<span class="zr">{rechts}</span>{p}</div>')


# ---------------------------------------------------------------- Bildschirme
def s_entdecken():
    slots = ['<div class="slot voll">' + foto(76, 76, "monstera", r="12px") + '<span>Blatt</span></div>']
    for n in ["Blüte", "Stamm", "Ganze Pflanze"]:
        slots.append(f'<div class="slot"><div class="leer">{ic("plus", 18)}</div><span>{n}</span></div>')
    return ('<div class="kopf"><div class="sub">Montag, 14. Dezember</div><h1>Entdecken</h1></div>'
            '<section class="card">'
            '<div class="h2">Pflanze bestimmen</div>'
            '<p class="sub mt4">Bis zu vier Fotos. Jedes weitere Foto macht das Ergebnis sicherer.</p>'
            f'<div class="slots">{"".join(slots)}</div>'
            '<div class="btn">Foto aufnehmen</div></section>'
            '<section class="card"><div class="kz"><span class="h2">Heute</span><span class="sub">2 Aufgaben</span></div>'
            + zeile("Fensterblatt", '<span class="ring"></span>', "Gießen, etwa 300 ml", foto(44, 44, "monstera", r="12px"), False)
            + zeile("Efeutute", '<span class="ring"></span>', "Erde mit dem Finger prüfen", foto(44, 44, "efeu", r="12px"), False)
            + '</section>'
            '<section class="card">'
            + zeile("Lichtmesser", '<span class="num m">2.400 <small>lx</small></span>', "Zuletzt gemessen: Küchenfenster")
            + '</section>')


def s_ergebnis():
    merkmale = [("Blattrand", "Tief eingeschnitten, mit Fenstern"),
                ("Adern", "Fiedrig vom Mittelnerv aus"),
                ("Luftwurzel", "Braun, am Stamm entlang")]
    m = "".join(f'<div class="mm"><b class="nr">{i + 1}</b><div><span>{a}</span><span class="sub">{b}</span></div></div>'
                for i, (a, b) in enumerate(merkmale))
    return (nav("Ergebnis") +
            giftzeile() +
            '<div class="fotobox">' + foto(358, 168, "monstera", [(.25, .30), (.66, .22), (.44, .64)]) + '</div>'
            '<div class="name"><h1 class="h1s">Fensterblatt</h1><div class="bot">Monstera deliciosa</div></div>'
            + sicherheit(3, "Sicher · alle drei Merkmale passen") +
            '<p class="alt sub">Auch möglich: Baumfreund, Schlitzblatt</p>'
            '<section class="card"><div class="h3">Erkannt an</div>' + m + '</section>'
            '<div class="unten"><div class="btn">In meinen Garten</div></div>')


def s_diagnose():
    th = "".join(f'<div class="th">{foto(78, 78, a, r="14px", krank=(a == "blatt"))}<span>{i + 1}</span></div>'
                 for i, a in enumerate(["blatt", "blatt", "erde", "efeu"]))
    ursachen = [("Staunässe", "wahrscheinlich", 3, "Erde nass, Blattränder gelb, Flecken weich"),
                ("Zu wenig Licht", "möglich", 2, "Lange Triebe, wenig neue Blätter"),
                ("Schädlinge", "unwahrscheinlich", 1, "Keine Gespinste, keine Punkte unten")]
    u = ""
    for n, w, st, b in ursachen:
        bars = "".join(f'<i class="{"an" if i < st else ""}"></i>' for i in range(3))
        u += (f'<div class="ur"><div class="urk"><span>{n}</span><span class="sicher kl"><span class="bars">{bars}</span>{w}</span></div>'
              f'<span class="sub">{b}</span></div>')
    schritte = ["Zwei Wochen nicht gießen, Übertopf leeren.",
                "Weiche, braune Wurzeln abschneiden.",
                "In frische, lockere Erde umtopfen."]
    s = "".join(f'<div class="mm"><b class="nr">{i + 1}</b><div><span>{t}</span></div></div>' for i, t in enumerate(schritte))
    return (nav("Diagnose") +
            f'<div class="ths">{th}</div>'
            '<div class="name"><div class="sub">Efeutute · 4 Fotos ausgewertet</div><h1 class="h1s">Wahrscheinlich Staunässe</h1></div>'
            f'<section class="card"><div class="h3">Mögliche Ursachen</div>{u}</section>'
            f'<section class="card"><div class="h3">Was Sie jetzt tun</div>{s}</section>'
            '<div class="unten"><div class="btn">Nachkontrolle in 7 Tagen</div></div>')


def s_garten():
    pfl = [("Fensterblatt", "Gießen heute", "monstera", True), ("Efeutute", "Erde prüfen morgen", "efeu", True),
           ("Geigenfeige", "Gießen am Freitag", "feige", False), ("Glücksfeder", "Gießen am Sonntag", "feige", False)]
    rows = ""
    for n, t, a, faellig in pfl:
        rows += zeile(n, '<span class="ring"></span>' if faellig else "", t, foto(44, 44, a, r="12px"), not faellig)
    return ('<div class="kopf row"><div><div class="sub">6 Pflanzen · 3 Räume</div><h1>Mein Garten</h1></div>'
            f'<span class="rund">{ic("plus", 22)}</span></div>'
            '<section class="card"><div class="kz"><span class="h3 m0">Diese Woche</span><span class="sub">4 von 9 gegossen</span></div>'
            + giessstreifen(["g", "g", "p", "-", "p", "-", "p"]) +
            '<div class="leg"><span><b class="p voll"></b>gegossen</span><span><b class="p ring"></b>geplant</span></div></section>'
            f'<section class="card"><div class="kz"><span class="h3 m0">Erinnerungen</span><span class="sub">Alle anzeigen</span></div>{rows}</section>')


def s_detail():
    pflege = [("Licht", "Halbschatten, kein Mittagslicht"), ("Wasser", "Alle 7 bis 10 Tage, wenn oben trocken"),
              ("Temperatur", "18 bis 27 °C"), ("Erde", "Locker, mit Rinde"), ("Luftfeuchte", "Mittel bis hoch")]
    p = "".join(f'<div class="dl"><span class="sub">{a}</span><span>{b}</span></div>' for a, b in pflege)
    return (nav("Wohnzimmer", "mehr") +
            '<div class="fotobox">' + foto(358, 148, "monstera") + '</div>'
            '<div class="name"><h1 class="h1s">Fensterblatt</h1><div class="bot">Monstera deliciosa · seit März bei Ihnen</div></div>'
            + giftzeile(kurz=True) +
            '<section class="card"><div class="kz"><span class="h3 m0">Gießen</span><span class="sub">nächstes Mal heute</span></div>'
            + giessstreifen(["-", "g", "p", "-", "-", "-", "-"], 2) + '</section>'
            f'<section class="card"><div class="h3">Pflege</div>{p}</section>'
            '<div class="unten"><div class="btn">Heute gegossen</div></div>')


def s_licht():
    return (nav("Lichtmesser", None) +
            '<div class="sucher"><svg width="358" height="210" viewBox="0 0 358 210" style="border-radius:var(--radius-foto)">'
            '<rect width="358" height="210" fill="#E4E6EA"/><rect x="40" y="26" width="120" height="150" rx="4" fill="#EEF0F3"/>'
            '<rect x="198" y="26" width="120" height="150" rx="4" fill="#EEF0F3"/>'
            '<circle cx="179" cy="105" r="30" fill="none" stroke="#fff" stroke-width="1.5"/>'
            '<path d="M179 67v10M179 133v10M141 105h10M207 105h10" stroke="#fff" stroke-width="1.5" stroke-linecap="round"/></svg>'
            '<span class="sub mt8">Halten Sie das iPhone an den Platz der Pflanze.</span></div>'
            '<div class="grosszahl"><span class="num xl">2.400</span><span class="einheit">lx</span></div>'
            '<div class="lt"><b>Halbschatten</b><span class="sub">11:20 Uhr · bedeckt</span></div>'
            + lichtbalken(3) +
            '<section class="card"><div class="h3">Passt hierher</div>'
            '<div class="passt"><span>Fensterblatt</span><span>Efeutute</span><span>Glücksfeder</span></div></section>'
            '<div class="unten"><div class="btn">Messung speichern</div></div>')


def s_profil():
    wer = "".join(f'<div class="wahl an">{ic("haken", 16, sw=1.8)}<span>{n}</span></div>' for n in ["Kind", "Hund", "Katze"])
    return ('<div class="kopf"><h1>Profil</h1></div>'
            '<section class="card"><div class="h3">Wer lebt bei Ihnen?</div>'
            f'<div class="wahlen">{wer}</div>'
            '<p class="sub mt12">Giftwarnungen für diese Mitbewohner stehen bei jeder Pflanze ganz oben.</p></section>'
            '<section class="card">'
            + zeile("Sprache", '<span class="sub">Deutsch</span>')
            + zeile("Erinnerungen", '<span class="sub">9:00 Uhr</span>')
            + zeile("Abo", '<span class="sub">Sepalio Plus</span>', "3,99 € im Monat · jederzeit kündbar")
            + zeile("Datenschutz", "", "Garten und Haushalt bleiben auf diesem iPhone")
            + '</section>'
            '<p class="fuss sub">Sepalio 1.0 · Fotos werden nur zur Auswertung gesendet und nicht gespeichert.</p>')


SCREENS = [
    ("1-entdecken", "Entdecken", s_entdecken, "entdecken"),
    ("2-ergebnis", "Ergebnis", s_ergebnis, "bestimmen"),
    ("3-diagnose", "Diagnose-Ergebnis", s_diagnose, "diagnose"),
    ("4-garten", "Mein Garten", s_garten, "garten"),
    ("5-detail", "Pflanzen-Detail", s_detail, "garten"),
    ("6-licht", "Lichtmesser", s_licht, "entdecken"),
    ("7-profil", "Profil", s_profil, "profil"),
]

# ---------------------------------------------------------------- CSS (Werte nur über Variablen)
CSS = """
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:390px;height:844px;overflow:hidden}
body{background:var(--bg);color:var(--ink);font-family:var(--font);font-size:15px;line-height:1.35;
 -webkit-font-smoothing:antialiased;position:relative;letter-spacing:-.01em}
.status{height:47px;display:flex;justify-content:space-between;align-items:center;padding:4px 28px 0 34px;
 font:600 16px/1 var(--font);letter-spacing:0}
.si{display:flex;gap:6px;align-items:center}.si svg{fill:var(--ink)}
.scr{position:absolute;top:47px;left:0;right:0;bottom:83px;overflow:hidden;padding:0 16px 96px}
.ic{display:block;flex:none}
h1{font-size:32px;font-weight:600;letter-spacing:-.025em;line-height:1.1}
.h1s{font-size:28px}
.h2{font-size:20px;font-weight:600;letter-spacing:-.02em}
.h3{font-size:17px;font-weight:600;letter-spacing:-.015em;margin-bottom:8px}
.m0{margin:0}
.sub{color:var(--sub);font-size:13px}
.mt4{margin-top:4px}.mt8{margin-top:8px}.mt12{margin-top:12px}
.num{font-family:var(--font-num);font-variant-numeric:tabular-nums;font-weight:400;letter-spacing:0}
.num.m{font-size:17px;color:var(--ink)}.num small{font-size:13px;color:var(--sub)}
.kopf{padding:16px 0 16px}.kopf .sub{margin-bottom:4px}
.kopf.row{display:flex;justify-content:space-between;align-items:flex-end}
.rund{width:40px;height:40px;border-radius:20px;border:1px solid var(--line);display:grid;place-items:center;
 margin-bottom:2px;background:var(--card-solid)}
.card{background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow);border:var(--cardline);
 padding:var(--pad);margin-bottom:var(--gap)}
.card + .card,.alt + .card{border-top:var(--sep)}
.nav{height:48px;display:flex;align-items:center;justify-content:space-between;margin:0 -4px}
.nt{font-size:17px;font-weight:600}
.btn{height:52px;border-radius:26px;background:var(--btn);color:#fff;display:grid;place-items:center;
 font-size:16px;font-weight:600;margin-top:16px;letter-spacing:-.01em}
.unten{position:fixed;left:0;right:0;bottom:83px;padding:12px 16px 16px;background:var(--bg)}.unten .btn{margin:0}
.slots{display:grid;grid-template-columns:repeat(4,1fr);gap:8px;margin-top:16px}
.slot{display:flex;flex-direction:column;align-items:center;gap:6px;font-size:12px;color:var(--sub)}
.slot .leer{width:76px;height:76px;border-radius:12px;border:1px dashed #D1D5DB;display:grid;place-items:center;color:#9CA3AF}
.slot.voll span{color:var(--ink)}
.foto{display:block}
.kz{display:flex;justify-content:space-between;align-items:baseline;margin-bottom:4px}
.zeile{display:flex;align-items:center;gap:12px;min-height:56px;padding:6px 0}
.zeile + .zeile{border-top:1px solid var(--line)}
.zt{flex:1;display:flex;flex-direction:column;gap:2px;font-size:16px}
.zr{display:flex;align-items:center}
.chev{color:#C4C8CF}
.ring{width:24px;height:24px;border-radius:12px;border:1.5px solid #CBD0D8;display:block}
/* Gift */
.gift{background:var(--warnbg);border-radius:14px;padding:10px 14px;margin:0 0 12px}
.gz{display:grid;grid-template-columns:repeat(3,1fr)}
.gz div{display:flex;flex-direction:column;gap:2px}
.gw{font-size:12px;color:var(--sub)}
.gz b{font-size:15px;font-weight:600}
.rot{color:var(--warn)}.org{color:#D97706}
.gq{font-size:12px;color:var(--sub);margin-top:8px;padding-top:8px;border-top:1px solid rgba(0,0,0,.05)}
/* Ergebnis */
.fotobox{position:relative}
.name{margin:12px 0 8px}.bot{font-style:italic;color:var(--sub);font-size:16px;margin-top:4px}
.sicher{display:flex;align-items:center;gap:10px;font-size:14px;margin-bottom:var(--gap)}
.bars{display:inline-flex;gap:3px}.bars i{width:14px;height:3px;border-radius:2px;background:var(--line2)}
.bars i.an{background:var(--ac)}
.sicher.kl{font-size:13px;color:var(--sub);margin:0;gap:8px}.sicher.kl .bars i{width:10px}
.mm{display:flex;gap:12px;align-items:flex-start;padding:5px 0}
.mm>div{display:flex;flex-direction:column;gap:2px;font-size:15px}
.nr{width:24px;height:24px;flex:none;border-radius:12px;border:1.5px solid var(--ac);color:var(--ac);display:grid;place-items:center;
 font:600 12px/1 var(--font-num)}
.alt{margin:-8px 0 var(--gap) 58px}
/* Diagnose */
.ths{display:flex;gap:8px;margin:4px 0 0}
.th{position:relative}.th span{position:absolute;left:6px;top:6px;width:20px;height:20px;border-radius:10px;background:#fff;
 font:600 11px/20px var(--font-num);text-align:center;color:var(--ink)}
.ur{padding:10px 0;display:flex;flex-direction:column;gap:2px}.ur + .ur{border-top:1px solid var(--line)}
.urk{display:flex;justify-content:space-between;align-items:center;font-size:16px}
/* Streifen */
.streifen{display:grid;grid-template-columns:repeat(7,1fr);margin:12px -4px 4px}
.tag{display:flex;flex-direction:column;align-items:center;gap:6px;padding:8px 0 10px;border-radius:14px}
.tag.heute{background:var(--tint)}
.tn{font-size:12px;color:var(--sub)}.td{font:400 17px/1 var(--font-num)}
.tag.heute .td,.tag.heute .tn{color:var(--ac);font-weight:600}
.p{width:8px;height:8px;border-radius:4px;display:block}
.p.voll{background:var(--ac)}.p.ring{border:1.5px solid var(--ac)}.p.leer{width:4px;height:4px;margin:2px;background:#D1D5DB}
.leg{display:flex;gap:16px;font-size:12px;color:var(--sub);margin-top:8px}.leg span{display:flex;align-items:center;gap:6px}
/* Detail */
.dl{display:grid;grid-template-columns:96px 1fr;padding:9px 0;font-size:15px;align-items:baseline}
.dl + .dl{border-top:1px solid var(--line)}
/* Licht */
.sucher{display:flex;flex-direction:column;align-items:center}
.grosszahl{display:flex;align-items:baseline;gap:6px;margin-top:16px}
.num.xl{font-size:56px;font-weight:300;line-height:1;letter-spacing:-.02em}
.einheit{font:400 20px var(--font-num);color:var(--sub)}
.lt{display:flex;align-items:baseline;gap:10px;margin:8px 0 16px;font-size:20px;letter-spacing:-.015em}.lt b{font-weight:600}
.licht{display:grid;grid-template-columns:repeat(5,1fr);gap:6px;margin-bottom:24px}
.lb i{display:block;height:4px;border-radius:2px;background:var(--line2)}.lb.an i{background:var(--ac)}
.lb span{display:block;font-size:12px;color:var(--sub);margin-top:8px;white-space:nowrap}.lb.re span{text-align:right}.lb.akt span{color:var(--ink);font-weight:600}
.passt{display:flex;gap:16px;font-size:15px}
/* Profil */
.wahlen{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin-top:4px}
.wahl{height:44px;border-radius:22px;display:flex;align-items:center;justify-content:center;gap:6px;font-size:15px;
 border:1px solid var(--line)}
.wahl.an{background:var(--tint);border-color:transparent;color:var(--ac);font-weight:600}
.fuss{text-align:center;margin-top:24px;padding:0 24px}
/* Tableiste */
.tabbar{position:absolute;bottom:0;left:0;right:0;height:83px;background:var(--bar);border-top:1px solid var(--line);
 display:grid;grid-template-columns:repeat(5,1fr);padding:7px 4px 0}
.tab{display:flex;flex-direction:column;align-items:center;gap:3px;font-size:10px;color:#9CA3AF;font-weight:500}
.tab.an{color:var(--ink)}
.tab.mitte{color:var(--ink)}
.mk{width:52px;height:32px;border-radius:16px;background:var(--ink);color:#fff;display:grid;place-items:center;margin-bottom:-1px;margin-top:-4px}
"""


def vars_css(st):
    v = st["vars"]
    return ":root{" + "".join(f"{k}:{val};" for k, val in v.items()) + "}"


def seite(st, key, titel, fn, tab):
    return (f'<!doctype html><html lang="de"><head><meta charset="utf-8">'
            f'<meta name="viewport" content="width=390,initial-scale=1"><title>Sepalio – {titel}</title>'
            f'<style>{vars_css(st)}{CSS}</style></head><body>{statusleiste()}<main class="scr">{fn()}</main>'
            f'{tabbar(tab)}</body></html>')


def index():
    teile = []
    for sid, st in STILE.items():
        bilder = "".join(f'<figure><iframe src="{sid}/{k}.html" width="390" height="844"></iframe><figcaption>{t}</figcaption></figure>'
                         for k, t, _, _ in SCREENS)
        teile.append(f'<h2>{st["name"]}</h2><p>{st["idee"]}</p><div class="reihe">{bilder}</div>')
    return ('<!doctype html><html lang="de"><head><meta charset="utf-8"><title>Sepalio Entwürfe</title><style>'
            'body{font-family:-apple-system,"SF Pro Text",Inter,system-ui,sans-serif;background:#F6F7F9;color:#111;margin:0;padding:40px}'
            'h1{font-weight:600;margin:0 0 8px}h2{font-weight:600;margin:48px 0 4px}p{color:#6B7280;margin:0 0 16px}'
            '.reihe{display:flex;gap:24px;overflow-x:auto;padding-bottom:16px}figure{margin:0}'
            'iframe{border:1px solid #ECEDF0;border-radius:28px;background:#fff}figcaption{font-size:13px;color:#6B7280;margin-top:8px}'
            '</style></head><body><h1>Sepalio · leichte Entwürfe</h1><p>Drei Grundstile, je sieben Bildschirme (390 × 844).</p>'
            + "".join(teile) + '</body></html>')


def main():
    for sid, st in STILE.items():
        d = os.path.join(HIER, sid)
        os.makedirs(d, exist_ok=True)
        for k, t, fn, tab in SCREENS:
            with open(os.path.join(d, f"{k}.html"), "w", encoding="utf-8") as f:
                f.write(seite(st, k, t, fn, tab))
    with open(os.path.join(HIER, "index.html"), "w", encoding="utf-8") as f:
        f.write(index())
    print(f"{len(STILE)} Stile × {len(SCREENS)} Bildschirme geschrieben.")


if __name__ == "__main__":
    main()
