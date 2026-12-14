#!/usr/bin/env python3
"""Erzeugt entwuerfe/auswahl.html: Entwurfsseite Paketlotse nach den Regeln des Inhabers (14.12.2026).

Oben 5 Grunddesigns (Farbwelt, Schrift, Ecken, Symbolstil) zum Anklicken, darunter 8 Bildschirme mit je 5 Varianten:
(1) Nachzeichnung des Marktführers pkge (nur zum Vergleich, wird nie gebaut), (2-5) eigene Varianten mit eigenem Aufbau.
Alle Handy-Ansichten sind echtes HTML mit CSS-Variablen; ein Klick auf ein Grunddesign färbt alle sofort um.
Eine Datei, keine externen Dateien. Beispieldaten erfunden. Paketdienste nur als neutrale Text-Kürzel, keine Logos.
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "auswahl.html")

# --------------------------------------------------------------------------------------------------------------------
# Grunddesigns
# --------------------------------------------------------------------------------------------------------------------
F_DEFAULT = '-apple-system,BlinkMacSystemFont,"SF Pro Text","Segoe UI",Roboto,"Helvetica Neue",Arial,sans-serif'
F_ROUNDED = 'ui-rounded,"SF Pro Rounded","Arial Rounded MT Bold","Nunito","Varela Round",-apple-system,system-ui,sans-serif'
F_SERIF = 'ui-serif,"New York",Georgia,"Times New Roman",serif'
F_MONO = 'ui-monospace,"SF Mono",Menlo,Consolas,"DejaVu Sans Mono",monospace'

DESIGNS = [
    dict(
        id="violett", name="Kontrast-Violett", empf=True,
        art="kräftig · kühl-hell · weiche Ecken",
        why="Fast schwarze Schrift auf hellem Grau und ein sattes Violett bleiben draußen in der Sonne an der Packstation gut "
            "lesbar, und Violett benutzt kein Paketdienst (DHL gelb/rot, Hermes blau, DPD rot, Amazon orange, UPS braun) und "
            "nicht pkge (vermutlich Blau/Weiß): so wirkt Paketlotse neutral über allen Diensten.",
        empf_why="Bester Kontrast bei Tageslicht, eindeutig eigene Farbe gegenüber allen Paketdiensten und pkge, freundlich "
                 "durch runde Schrift und weiche Ecken, ohne verspielt zu sein; hell und dunkel gleich gut lesbar.",
        style=dict(stil="rounded", radius=18, font=F_ROUNDED, fh=F_ROUNDED, num=F_ROUNDED, hw=800, hls="-0.5px", sw=2.2,
                   icf=0.18, cap="round", pill="999px", bw="1px", shadow="0 6px 18px rgba(30,15,80,.08)",
                   symbol="kräftige Linien mit leichter Füllung"),
        light=dict(bg="#F4F4F8", card="#FFFFFF", ink="#111118", sub="#55566A", line="#DCDCE6", acc="#5B2EE6",
                   acc2="#E8462A", warn="#A85800", ok="#18804F", bad="#C8283C", onacc="#FFFFFF", onacc2="#FFFFFF",
                   c1="#5B2EE6", c2="#E8462A", c3="#0E8A8A"),
        dark=dict(bg="#0F0E17", card="#1B1A26", ink="#F3F2FA", sub="#A6A4BC", line="#2E2C3F", acc="#A58CFF",
                  acc2="#FF8A6B", warn="#FFB547", ok="#4FD69A", bad="#FF6B7D", onacc="#140B33", onacc2="#2A0D05",
                  c1="#A58CFF", c2="#FF8A6B", c3="#4FD1D1"),
    ),
    dict(
        id="nacht", name="Nachtlicht", empf=False,
        art="dunkel · Neon-Limette · knappe Ecken",
        why="Dunkel zuerst, weil viele abends an der Packstation oder im Hausflur nachsehen: der leuchtende Limetten-Ton und "
            "Zahlen in Schreibmaschinenschrift machen Abholcodes und Sendungsnummern auf einen Blick lesbar.",
        style=dict(stil="monospaced", radius=8, font=F_DEFAULT, fh=F_MONO, num=F_MONO, hw=700, hls="-0.6px", sw=1.6,
                   icf=0, cap="square", pill="6px", bw="1px", shadow="none", symbol="dünne, eckige Linien"),
        light=dict(bg="#F2F3EE", card="#FFFFFF", ink="#101410", sub="#5A6058", line="#D9DCD2", acc="#3D6600",
                   acc2="#0A6E92", warn="#9A5600", ok="#2E7D32", bad="#C62828", onacc="#FFFFFF", onacc2="#FFFFFF",
                   c1="#3D6600", c2="#0A6E92", c3="#5A6058"),
        dark=dict(bg="#0B0D0C", card="#161A18", ink="#EEF2EA", sub="#9AA396", line="#29302B", acc="#C6F432",
                  acc2="#5ED3F3", warn="#FFC24B", ok="#7BE07F", bad="#FF6B6B", onacc="#0B0D0C", onacc2="#04161D",
                  c1="#C6F432", c2="#5ED3F3", c3="#9AA396"),
    ),
    dict(
        id="sand", name="Sand und Petrol", empf=False,
        art="warm · ruhig · Serifen-Titel",
        why="Die bisherige Farbwelt: warmes Papier, Petrol und Bernstein für Fristen wirken ruhig und vertrauenswürdig, wie ein "
            "ordentlicher Lieferschein; bei grellem Licht ist der Kontrast etwas schwächer als bei den kräftigen Welten.",
        style=dict(stil="serif", radius=14, font=F_DEFAULT, fh=F_SERIF, num=F_DEFAULT, hw=700, hls="0px", sw=1.8,
                   icf=0, cap="round", pill="999px", bw="1px", shadow="0 1px 2px rgba(60,40,10,.06)",
                   symbol="feine runde Linien"),
        light=dict(bg="#F5F1EA", card="#FFFFFF", ink="#1F2A30", sub="#5E6B70", line="#E2DBD0", acc="#0F6A6E",
                   acc2="#9A5B00", warn="#9A5B00", ok="#2F7D4A", bad="#B3261E", onacc="#FFFFFF", onacc2="#FFFFFF",
                   c1="#0F6A6E", c2="#9A5B00", c3="#5E6B70"),
        dark=dict(bg="#12181B", card="#1B2327", ink="#EEF1F2", sub="#A3AFB4", line="#2C3539", acc="#5CC2C4",
                  acc2="#E3A24A", warn="#F0B35A", ok="#6FCF8E", bad="#FF8A80", onacc="#082426", onacc2="#2A1A00",
                  c1="#5CC2C4", c2="#E3A24A", c3="#A3AFB4"),
    ),
    dict(
        id="bonbon", name="Bonbon", empf=False,
        art="bunt · verspielt · sehr runde Formen",
        why="Für Viel-Besteller, die Mode und Geschenke verfolgen: jede Sendung bekommt eine eigene Bonbon-Farbe, so findet "
            "das Auge „die Jacke“ sofort; fröhlich, aber bei vielen Paketen schnell unruhig.",
        style=dict(stil="rounded", radius=26, font=F_ROUNDED, fh=F_ROUNDED, num=F_ROUNDED, hw=900, hls="-0.3px", sw=2.4,
                   icf=0.35, cap="round", pill="999px", bw="0px", shadow="0 4px 0 rgba(80,20,60,.07)",
                   symbol="dicke, gefüllte Symbole"),
        light=dict(bg="#FFF6F0", card="#FFFFFF", ink="#2A1630", sub="#6E5A72", line="#F1DCE3", acc="#D62D73",
                   acc2="#FFB000", warn="#B45300", ok="#0F8A66", bad="#D7263D", onacc="#FFFFFF", onacc2="#2A1630",
                   c1="#D62D73", c2="#FFB000", c3="#00A3C4"),
        dark=dict(bg="#1A0F1E", card="#291A2F", ink="#FFF0F6", sub="#C3A9C8", line="#3D2A44", acc="#FF6FA8",
                  acc2="#FFC94D", warn="#FFB35C", ok="#4CE0B3", bad="#FF6B81", onacc="#2A0A18", onacc2="#2A1630",
                  c1="#FF6FA8", c2="#FFC94D", c3="#4FD8F0"),
    ),
    dict(
        id="polar", name="Polar", empf=False,
        art="kühl · hell · eckig und leicht",
        why="Eisgrau, Cyan und ein orangefarbener Fristen-Ton mit dünner, großer Schrift und fast eckigen Karten: sachlich wie ein "
            "Fahrplan, viel Weißraum für lange Sendungsnummern; Cyan statt Blau und die eckige Form halten Abstand zu pkge.",
        style=dict(stil="default", radius=4, font=F_DEFAULT, fh=F_DEFAULT, num=F_DEFAULT, hw=300, hls="-1px", sw=1.3,
                   icf=0, cap="butt", pill="3px", bw="1px", shadow="none", symbol="haarfeine Linien"),
        light=dict(bg="#EEF3F7", card="#FFFFFF", ink="#0B1B2B", sub="#4E6377", line="#D3DEE8", acc="#007C91",
                   acc2="#D9480F", warn="#B45309", ok="#15803D", bad="#B91C1C", onacc="#FFFFFF", onacc2="#FFFFFF",
                   c1="#007C91", c2="#D9480F", c3="#4E6377"),
        dark=dict(bg="#0A1520", card="#12212F", ink="#E6F1F8", sub="#93A9BC", line="#22374A", acc="#3CC8DE",
                  acc2="#FF8A4C", warn="#F5B14C", ok="#4ADE80", bad="#F87171", onacc="#04121A", onacc2="#2A0E00",
                  c1="#3CC8DE", c2="#FF8A4C", c3="#93A9BC"),
    ),
]
EMPF = next(d for d in DESIGNS if d["empf"])


def css_vars(d, mode):
    p = d[mode]
    s = d["style"]
    v = {**p, "radius": f'{s["radius"]}px', "font": s["font"], "fh": s["fh"], "num": s["num"], "hw": s["hw"],
         "hls": s["hls"], "sw": s["sw"], "icf": s["icf"], "cap": s["cap"], "pill": s["pill"], "bw": s["bw"],
         "shadow": s["shadow"]}
    return ";".join(f"--{k}:{val}" for k, val in v.items())


# --------------------------------------------------------------------------------------------------------------------
# Symbole (eigene, einfache Linien, 24er Raster)
# --------------------------------------------------------------------------------------------------------------------
IC = {
    "box": "M21 8 12 3 3 8v8l9 5 9-5V8z M3 8l9 5 9-5 M12 13v8",
    "pin": "M12 21s-7-6.2-7-11a7 7 0 0 1 14 0c0 4.8-7 11-7 11z M12 7.5a2.5 2.5 0 1 0 0 5 2.5 2.5 0 0 0 0-5z",
    "ret": "M9 14 4 9l5-5 M4 9h10a6 6 0 0 1 0 12h-3",
    "user": "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8z M4 21a8 8 0 0 1 16 0",
    "plus": "M12 5v14 M5 12h14",
    "search": "M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14z M20 20l-4-4",
    "scan": "M4 8V5a1 1 0 0 1 1-1h3 M16 4h3a1 1 0 0 1 1 1v3 M20 16v3a1 1 0 0 1-1 1h-3 M8 20H5a1 1 0 0 1-1-1v-3 M8 8v8 M11 8v8 M14 8v8 M17 8v8",
    "clip": "M9 3h6v4H9z M8 5H6a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V6a1 1 0 0 0-1-1h-2",
    "bell": "M6 16v-5a6 6 0 0 1 12 0v5l2 2H4z M10 21h4",
    "chev": "M9 6l6 6-6 6",
    "back": "M15 6l-6 6 6 6",
    "check": "M5 12l5 5 9-10",
    "clock": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z M12 7v5l3 2",
    "archive": "M3 5h18v4H3z M5 9v10h14V9 M10 13h4",
    "gear": "M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z M19 12a7 7 0 0 0-.1-1.2l2-1.6-2-3.4-2.4 1a7 7 0 0 0-2-1.2L14 3h-4l-.5 2.6a7 7 0 0 0-2 1.2l-2.4-1-2 3.4 2 1.6A7 7 0 0 0 5 12c0 .4 0 .8.1 1.2l-2 1.6 2 3.4 2.4-1a7 7 0 0 0 2 1.2L10 21h4l.5-2.6a7 7 0 0 0 2-1.2l2.4 1 2-3.4-2-1.6c.1-.4.1-.8.1-1.2z",
    "truck": "M3 6h11v10H3z M14 10h4l3 3v3h-7z M7 19a2 2 0 1 0 0-4 2 2 0 0 0 0 4z M17 19a2 2 0 1 0 0-4 2 2 0 0 0 0 4z",
    "cal": "M4 6h16v14H4z M4 10h16 M8 3v5 M16 3v5",
    "euro": "M17 6.5A6.5 6.5 0 1 0 17 17.5 M4 10h9 M4 14h9",
    "lock": "M6 11h12v9H6z M8 11V8a4 4 0 0 1 8 0v3",
    "ext": "M14 4h6v6 M20 4l-9 9 M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5",
    "copy": "M9 9h11v11H9z M5 15H4V4h11v1",
    "refresh": "M20 11a8 8 0 0 0-14.9-3 M4 4v4h4 M4 13a8 8 0 0 0 14.9 3 M20 20v-4h-4",
    "shield": "M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z M9 12l2 2 4-4",
    "x": "M6 6l12 12 M18 6 6 18",
    "sun": "M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8z M12 2v2 M12 20v2 M4.9 4.9l1.4 1.4 M17.7 17.7l1.4 1.4 M2 12h2 M20 12h2 M4.9 19.1l1.4-1.4 M17.7 6.3l1.4-1.4",
    "globe": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z M3 12h18 M12 3a14 14 0 0 1 0 18 M12 3a14 14 0 0 0 0 18",
    "down": "M12 4v11 M7 10l5 5 5-5 M5 20h14",
    "trash": "M4 7h16 M9 7V4h6v3 M6 7l1 13h10l1-13",
    "help": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z M9.5 9a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .8-1 1.5v.7 M12 17h.01",
    "star": "M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z",
    "flash": "M13 3 5 14h6l-1 7 8-11h-6z",
    "list": "M8 6h12 M8 12h12 M8 18h12 M4 6h.01 M4 12h.01 M4 18h.01",
    "store": "M4 9l1.5-5h13L20 9 M4 9h16v11H4z M9 20v-6h6v6",
    "home": "M4 11l8-7 8 7v9H4z M10 20v-5h4v5",
    "kbd": "M3 6h18v12H3z M7 10h.01 M11 10h.01 M15 10h.01 M8 14h8",
    "dots": "M5 12h.01 M12 12h.01 M19 12h.01",
    "card": "M3 6h18v12H3z M3 10h18",
}


def ic(name, size=22, cls=""):
    return (f'<svg class="ic {cls}" width="{size}" height="{size}" viewBox="0 0 24 24" aria-hidden="true">'
            f'<path d="{IC[name]}"/></svg>')


# --------------------------------------------------------------------------------------------------------------------
# Bausteine der Handy-Ansichten
# --------------------------------------------------------------------------------------------------------------------
def sb(dark=False):
    c = ' style="color:#fff"' if dark else ""
    return (f'<div class="sb"{c}><b>9:41</b><span class="sbi"><i></i><i></i><i></i><i></i>'
            f'<em></em></span></div>')


def svc(code, k=1, big=False):
    return f'<span class="svc k{k}{" big" if big else ""}">{code}</span>'


def pill(text, kind="acc"):
    return f'<span class="pl p-{kind}">{text}</span>'


def rib():
    return '<div class="rib">Nachzeichnung zum Vergleich · wird nie gebaut</div>'


def ad():
    return ('<div class="ad"><b>Werbefläche</b><span>Banner in der Gratis-Fassung (laut Bewertungen)</span></div>')


TABS = [("box", "Sendungen"), ("pin", "Abholen"), None, ("ret", "Rücksendungen"), ("user", "Ich")]


def bar(kind="float", active=0):
    if kind == "none":
        return '<div class="hi"></div>'
    if kind == "pk":
        tabs = [("list", "Sendungen"), ("archive", "Archiv"), ("gear", "Einstellungen")]
        h = "".join(f'<div class="t{" on" if i == active else ""}">{ic(n, 24)}<span>{l}</span></div>'
                    for i, (n, l) in enumerate(tabs))
        return f'<div class="pkbar">{h}</div><div class="hi"></div>'
    if kind == "caps":
        out = []
        for i, t in enumerate(TABS):
            if t is None:
                out.append(f'<div class="cplus">{ic("plus", 26)}</div>')
            elif i == active:
                out.append(f'<div class="ct on">{ic(t[0], 20)}<span>{t[1]}</span></div>')
            else:
                out.append(f'<div class="ct">{ic(t[0], 22)}</div>')
        return f'<div class="capsbar">{"".join(out)}</div><div class="hi"></div>'
    counts = {1: "2", 3: "2"} if kind == "count" else {}
    out = []
    for i, t in enumerate(TABS):
        if t is None:
            cls = "plus flat" if kind == "count" else "plus"
            out.append(f'<div class="{cls}">{ic("plus", 28)}</div>')
        else:
            b = f'<i class="bd">{counts[i]}</i>' if i in counts else ""
            out.append(f'<div class="t{" on" if i == active else ""}">{ic(t[0], 23)}{b}<span>{t[1]}</span></div>')
    return f'<div class="fb">{"".join(out)}</div><div class="hi"></div>'


def phone(inner, barhtml="", cls=""):
    return f'<div class="dev"><div class="ph {cls}">{inner}{barhtml}</div></div>'


def title(t, sub=None, right=""):
    s = f'<div class="hsub">{sub}</div>' if sub else ""
    return f'<div class="hd"><div>{s}<h3 class="h1">{t}</h3></div><div class="hr">{right}</div></div>'


def kb():
    rows = ["qwertzuiopü", "asdfghjklöä", "⇧yxcvbnm⌫"]
    h = "".join('<div class="kr">' + "".join(f"<i>{c}</i>" for c in r) + "</div>" for r in rows)
    h += '<div class="kr"><i class="w">123</i><i class="sp">Leerzeichen</i><i class="w">Fertig</i></div>'
    return f'<div class="kb">{h}</div>'


def toggle(on=True):
    return f'<span class="tg{" on" if on else ""}"></span>'


def ship_card(k, code, name, shop, status, when, kind="acc"):
    return (f'<div class="card sc">{svc(code, k)}<div class="grow"><div class="nm">{name}</div>'
            f'<div class="sub sm">{shop} · {status}</div></div>{pill(when, kind)}</div>')


# --------------------------------------------------------------------------------------------------------------------
# Bildschirme: je 5 Varianten (pk = Marktführer-Nachzeichnung)
# --------------------------------------------------------------------------------------------------------------------
def start_pk():
    rows = [("Sneaker", "DHL", "In Zustellung", "2 Tage"), ("Küchenwaage", "Amazon", "Unterwegs", "1 Tag"),
            ("Winterjacke", "Hermes", "Im Paketzentrum", "4 Tage"), ("Kopfhörer", "DPD", "Daten übermittelt", "1 Tag"),
            ("Fahrradschloss", "GLS", "Ausstehend", "9 Tage"), ("Handyhülle", "DHL", "Abholbereit", "3 Tage")]
    li = "".join(f'<div class="lr"><div class="grow"><div class="nm">{n}</div><div class="sub sm">{s} · {st}</div></div>'
                 f'<span class="sub sm">{d}</span>{ic("chev", 16, "mut")}</div>' for n, s, st, d in rows)
    inner = (sb() + rib() + title("Meine Sendungen", None, f'<span class="acc">{ic("plus", 28)}</span>') +
             f'<div class="pad"><div class="field">{ic("search", 18, "mut")}<span class="sub grow">Sendungsnummer eingeben</span>'
             f'{ic("scan", 20, "acc")}</div><div class="card lst">{li}</div>{ad()}</div>')
    return phone(inner, bar("pk", 0))


def start_v2():
    inner = (sb() + title("Sendungen", "Montag, 14. Dezember", f'<span class="ibtn">{ic("search", 20)}</span>') +
             '<div class="pad"><div class="tiles">'
             f'<div class="tile t-acc"><b class="num">2</b><span>heute erwartet</span></div>'
             f'<div class="tile t-acc2"><b class="num">2</b><span>abholen</span></div>'
             f'<div class="tile t-warn"><b class="num">84,90 €</b><span>Geld offen</span></div></div>'
             '<div class="chips"><span class="ch on">Alle 7</span><span class="ch">Heute</span><span class="ch">Unterwegs</span>'
             '<span class="ch">Abholen</span></div>'
             '<div class="sec">Heute erwartet</div>' +
             ship_card(1, "DHL", "Sneaker", "Zalando", "In Zustellung", "heute") +
             ship_card(2, "AMZ", "Küchenwaage", "Amazon", "Unterwegs", "heute") +
             '<div class="sec">Unterwegs</div>' +
             ship_card(3, "HER", "Winterjacke", "OTTO", "Im Paketzentrum", "Mi 16.12.", "soft") +
             ship_card(1, "DPD", "Kopfhörer", "MediaMarkt", "Beim Dienst abgegeben", "Do 17.12.", "soft") +
             ship_card(2, "GLS", "Fahrradschloss", "Bike24", "Unterwegs (von dir)", "ohne Termin", "soft") +
             '</div>')
    return phone(inner, bar("float", 0))


def start_v3():
    def big(k, code, shop, name, st, when, kind):
        return (f'<div class="card bc"><div class="row">{svc(code, k)}<span class="sub sm grow">{shop}</span>'
                f'{ic("chev", 16, "mut")}</div><div class="bnm">{name}</div>'
                f'<div class="row">{pill(st, kind)}<span class="grow"></span><span class="sm"><b>{when}</b></span></div></div>')
    inner = (sb() + title("Sendungen", "7 unterwegs · 2 zum Abholen") + '<div class="pad">' +
             big(1, "DHL", "Zalando", "Sneaker", "In Zustellung", "heute erwartet", "acc") +
             big(2, "AMZ", "Amazon", "Küchenwaage", "Unterwegs", "heute erwartet", "acc") +
             big(3, "HER", "OTTO", "Winterjacke", "Im Paketzentrum", "Mi 16.12. erwartet", "soft") +
             big(1, "DHL", "eBay", "Handyhülle", "Abholbereit", "Code 483 921", "acc2") + '</div>')
    return phone(inner, bar("float", 0))


def start_v4():
    rows = [("acc", "DHL", "Sneaker", "In Zustellung", "heute"), ("acc", "AMZ", "Küchenwaage", "Unterwegs", "heute"),
            ("sub", "HER", "Winterjacke", "Im Paketzentrum", "Mi 16.12."), ("sub", "DPD", "Kopfhörer", "Abgegeben", "Do 17.12."),
            ("sub", "GLS", "Fahrradschloss", "Unterwegs · von dir", "—"), ("acc2", "DHL", "Handyhülle", "Abholbereit", "bis 18.12."),
            ("acc2", "HER", "Bücher", "Abholbereit", "bis 23.12."), ("bad", "UPS", "Ladekabel", "Problem: Adresse prüfen", "—")]
    li = "".join(f'<div class="dr"><i class="stripe s-{c}"></i><span class="num mono3">{s}</span><div class="grow">'
                 f'<div class="nm sm2">{n}</div><div class="sub xs">{st}</div></div><span class="num sm">{w}</span></div>'
                 for c, s, n, st, w in rows)
    inner = (sb() + title("Pakete", None, f'<span class="ibtn">{ic("search", 20)}</span>') +
             '<div class="pad"><div class="seg"><span class="on">Aktiv 6</span><span>Abholen 2</span><span>Archiv</span></div>'
             f'<div class="card lst dense">{li}</div><div class="sub xs ctr">8 Sendungen · Stand vom Dienst oder von dir</div></div>')
    return phone(inner, bar("float", 0))


def start_v5():
    days = [("Mo", "14", True, 2), ("Di", "15", False, 0), ("Mi", "16", False, 1), ("Do", "17", False, 1), ("Fr", "18", False, 1),
            ("Sa", "19", False, 1)]
    ds = "".join(f'<div class="day{" on" if on else ""}"><span>{a}</span><b class="num">{b}</b>'
                 f'<i>{"•" * n if n else "&nbsp;"}</i></div>' for a, b, on, n in days)

    def ag(icn, kind, t, s):
        return f'<div class="ag"><span class="agi a-{kind}">{ic(icn, 18)}</span><div class="grow"><div class="nm sm2">{t}</div><div class="sub xs">{s}</div></div></div>'
    inner = (sb() + title("Diese Woche", "Was wann kommt und wann etwas fällig ist") +
             f'<div class="pad"><div class="week">{ds}</div>'
             '<div class="sec">Heute · Mo 14.12.</div><div class="card agl">' +
             ag("truck", "acc", "Sneaker kommt", "DHL · In Zustellung · erwartet laut DHL") +
             ag("truck", "acc", "Küchenwaage kommt", "Amazon · Unterwegs") + '</div>'
             '<div class="sec">Mi 16.12.</div><div class="card agl">' +
             ag("truck", "sub", "Winterjacke erwartet", "Hermes · Im Paketzentrum") + '</div>'
             '<div class="sec">Fr 18.12.</div><div class="card agl">' +
             ag("pin", "acc2", "Handyhülle abholen – letzter Tag", "Packstation 157 · Code 483 921") + '</div>'
             '<div class="sec">Sa 19.12.</div><div class="card agl">' +
             ag("ret", "warn", "Jeans zurückschicken – Frist", "About You · 24,95 €") + '</div></div>')
    return phone(inner, bar("float", 0))


def add_pk():
    inner = (sb() + rib() + '<div class="nav"><span class="acc">Abbrechen</span><b>Sendung hinzufügen</b><span class="acc">Speichern</span></div>'
             '<div class="pad"><div class="lbl">Sendungsnummer</div>'
             f'<div class="field"><span class="num grow">00340434161234567890</span>{ic("scan", 20, "acc")}</div>'
             f'<div class="lbl">Paketdienst</div><div class="field"><span class="grow">Automatisch erkennen</span>{ic("chev", 16, "mut")}</div>'
             '<div class="lbl">Name (optional)</div><div class="field"><span class="sub grow">z. B. Schuhe</span></div>'
             f'<div class="field"><span class="grow">Mitteilungen</span><span class="pl p-soft">{ic("lock", 13)} Premium</span>{toggle(False)}</div>'
             '<div class="btn">Sendung verfolgen</div><div class="sub xs ctr">3–4 Tipps plus Eintippen (geschätzt)</div></div>' + kb())
    return phone(inner, bar("none"))


def steps(n):
    lab = ["Scannen", "Prüfen", "Speichern"]
    return '<div class="steps">' + "".join(
        f'<span class="st{" on" if i < n else ""}"><b>{i + 1}</b>{lab[i]}</span>' for i in range(3)) + "</div>"


def cam(h=230, full=False):
    bars = "".join(f'<i style="width:{w}px"></i>' for w in [3, 1, 2, 1, 3, 1, 1, 2, 3, 1, 2, 1, 1, 3, 2, 1, 3, 1, 2, 2, 1, 3])
    cls = "cam full" if full else "cam"
    return (f'<div class="{cls}" style="height:{h}px"><div class="lbl8">DHL Paket</div><div class="bcw"><div class="bcd">{bars}</div>'
            f'<div class="num bcn">00340434161234567890</div></div><div class="frm"></div><div class="laser"></div></div>')


def add_v2():
    inner = (sb() + '<div class="nav"><span class="acc">Abbrechen</span><b>Neue Sendung</b><span></span></div>' +
             '<div class="pad">' + steps(2) + cam(210) +
             f'<div class="row2"><div class="btn2">{ic("clip", 18)} Einfügen</div><div class="btn2">{ic("kbd", 18)} Eintippen</div></div>'
             f'<div class="card det"><div class="row">{svc("DHL", 1)}<div class="grow"><div class="num sm2">0034 0434 1612 3456 7890</div>'
             f'<div class="okt">{ic("check", 14)} DHL erkannt</div></div><span class="acc sm"><b>Ändern</b></span></div></div>'
             '<div class="card fl"><div class="fr"><span class="sub sm">Name</span><b>Sneaker</b></div>'
             '<div class="fr"><span class="sub sm">Händler</span><b>Zalando</b></div>'
             '<div class="fr"><span class="sub sm">Erwartet</span><span class="sub">vom Dienst, sobald bekannt</span></div></div>'
             '<div class="btn">Speichern</div></div>')
    return phone(inner, bar("none"))


def add_v3():
    inner = (sb() + title("Neue Sendung", "In drei Schritten") + '<div class="pad">'
             f'<div class="card stp"><div class="row"><b class="sn">1</b><b>Nummer holen</b></div>'
             f'<div class="row2"><div class="btn">{ic("scan", 18)} Scannen</div><div class="btn2">{ic("clip", 18)} Einfügen</div></div>'
             '<div class="sub xs">Zwischenablage: 0034 0434 1612 3456 7890</div></div>'
             '<div class="card stp"><div class="row"><b class="sn">2</b><b>Paketdienst prüfen</b></div>'
             f'<div class="opt on">{svc("DHL", 1)}<span class="grow">DHL Paket</span>{pill("erkannt", "ok")}</div>'
             f'<div class="opt">{svc("POST", 3)}<span class="grow">Deutsche Post</span></div>'
             f'<div class="opt">{svc("…", 2)}<span class="grow">Anderer Dienst wählen</span>{ic("chev", 16, "mut")}</div></div>'
             '<div class="card stp"><div class="row"><b class="sn">3</b><b>Benennen und speichern</b></div>'
             '<div class="field"><span class="grow">Sneaker</span><span class="sub sm">Zalando</span></div>'
             '<div class="btn">Speichern</div></div></div>')
    return phone(inner, bar("none"))


def add_v4():
    inner = ('<div class="camfull">' + sb(True) +
             f'<div class="camtop"><span class="cbtn">{ic("x", 20)}</span><span class="cbtn">{ic("flash", 20)}</span></div>'
             + cam(470, True) + '<div class="camhint">Etikett ins Feld halten – erkennt Strichcode und Nummer</div></div>'
             '<div class="sheet"><div class="grab"></div>'
             f'<div class="row">{svc("DHL", 1, True)}<div class="grow"><div class="okt">{ic("check", 14)} Erkannt: DHL</div>'
             '<div class="num sm2">0034 0434 1612 3456 7890</div></div><span class="acc sm"><b>Ändern</b></span></div>'
             '<div class="field"><span class="sub grow">Name, z. B. Sneaker</span></div>'
             '<div class="btn">Speichern</div><div class="sub xs ctr">Kein Etikett zur Hand? <span class="acc">Nummer einfügen</span></div></div>')
    return phone(inner, bar("none"), "dk")


def add_v5():
    inner = (sb() + '<div class="nav"><span class="acc">Abbrechen</span><b>Neue Sendung</b><span></span></div>'
             '<div class="pad"><div class="card sug"><div class="row">' + ic("clip", 20, "acc") +
             '<b class="grow">In der Zwischenablage gefunden</b></div>'
             '<div class="num big2">1Z 999 AA1 01 2345 6784</div>'
             f'<div class="row">{svc("UPS", 2)}<span class="grow sm">UPS erkannt · aus deiner Versandmail</span></div>'
             '<div class="btn">Übernehmen und speichern</div></div>'
             '<div class="lbl">Oder Nummer eintippen</div><div class="field big"><span class="num grow">JJD00</span><i class="caret"></i></div>'
             f'<div class="btn2 wide">{ic("scan", 18)} Etikett scannen</div></div>' + kb())
    return phone(inner, bar("none"))


def mini_list():
    return ('<div class="pad">' + ship_card(1, "DHL", "Sneaker", "Zalando", "In Zustellung", "heute") +
            ship_card(2, "AMZ", "Küchenwaage", "Amazon", "Unterwegs", "heute") +
            ship_card(3, "HER", "Winterjacke", "OTTO", "Im Paketzentrum", "Mi 16.12.", "soft") +
            ship_card(1, "DPD", "Kopfhörer", "MediaMarkt", "Abgegeben", "Do 17.12.", "soft") +
            ship_card(2, "GLS", "Fahrradschloss", "Bike24", "Unterwegs", "ohne Termin", "soft") + '</div>')


def note(t):
    return f'<div class="note">{t}</div>'


def bar_pk():
    inner = (sb() + rib() + title("Meine Sendungen", None, f'<span class="acc">{ic("plus", 28)}</span>') + mini_list() +
             note("Drei Reiter: Sendungen · Archiv · Einstellungen. Hinzufügen über ＋ oben rechts, außer Reichweite des Daumens. "
                  "Abholen und Rücksendungen gibt es nicht."))
    return phone(inner, bar("pk", 0))


def bar_v2():
    inner = (sb() + title("Sendungen", "Montag, 14. Dezember") + mini_list() +
             note("Alle fünf Ziele beschriftet, ＋ erhöht in der Mitte: mit dem Daumen erreichbar, schwebt über dem Inhalt."))
    return phone(inner, bar("float", 0))


def bar_v3():
    inner = (sb() + title("Sendungen", "Montag, 14. Dezember") + mini_list() +
             note("Zähler zeigen, wo etwas wartet: 2 zum Abholen, 2 offene Rücksendungen. ＋ bündig in der Leiste."))
    return phone(inner, bar("count", 0))


def bar_v4():
    inner = (sb() + title("Sendungen", "Montag, 14. Dezember") + mini_list() +
             '<div class="dim"></div><div class="pop">'
             f'<div class="pi">{ic("scan", 20)}<span>Etikett scannen</span></div>'
             f'<div class="pi">{ic("clip", 20)}<span>Nummer einfügen</span></div>'
             f'<div class="pi">{ic("ret", 20)}<span>Rücksendung anlegen</span></div></div>')
    return phone(inner, bar("caps", 0))


def bar_v5():
    inner = (sb() + title("Paketlotse", None, f'<span class="av">{ic("user", 20)}</span>') +
             '<div class="pad"><div class="seg"><span class="on">Sendungen</span><span>Abholen ·2</span><span>Rücksend. ·2</span></div></div>'
             + mini_list() + f'<div class="fab">{ic("plus", 24)}<b>Sendung</b></div>')
    return phone(inner, '<div class="hi"></div>')


def tl(items):
    h = ""
    for i, (t, s, src, kind) in enumerate(items):
        h += (f'<div class="tli{" first" if i == 0 else ""}"><i class="dot d-{kind}"></i><div class="grow">'
              f'<div class="nm sm2">{t}</div><div class="sub xs">{s}</div></div>'
              + (f'<span class="src s{src[0]}">{src[1]}</span>' if src else "") + '</div>')
    return f'<div class="tl">{h}</div>'


def det_pk():
    ev = [("In Zustellung", "Mo 14.12. 08:14 · Köln", None, "acc"), ("Im Zustellzentrum angekommen", "Mo 14.12. 05:02 · Köln", None, "sub"),
          ("Im Paketzentrum bearbeitet", "So 13.12. 22:40 · Hagen", None, "sub"),
          ("Elektronisch angekündigt", "Sa 12.12. 16:31", None, "sub")]
    inner = (sb() + rib() + f'<div class="nav"><span class="acc">{ic("back", 20)} Zurück</span><b>Sneaker</b><span class="acc">{ic("refresh", 20)}</span></div>'
             f'<div class="pad"><div class="card stc"><div class="big3">In Zustellung</div><div class="row sm">'
             f'<span class="sub grow">DHL · 00340434161234567890</span>{ic("copy", 16, "mut")}</div><div class="sub sm">2 Tage unterwegs</div></div>'
             '<div class="map">Karte mit Stationen<br><span class="xs">(bei pkge umstritten)</span></div>' + tl(ev) + ad() + '</div>')
    return phone(inner, bar("pk", 0))


def det_v2():
    ev = [("In Zustellung", "Mo 14.12. · 08:14 · Köln", ("d", "vom Dienst"), "acc"),
          ("Im Zustellzentrum", "Mo 14.12. · 05:02", ("d", "vom Dienst"), "sub"),
          ("Unterwegs", "Sa 12.12. · 18:20", ("u", "von dir"), "sub"),
          ("Angelegt durch Scan", "Sa 12.12. · 16:35", ("u", "von dir"), "sub")]
    inner = (sb() + f'<div class="nav"><span class="acc">{ic("back", 20)}</span><b></b><span class="acc">{ic("dots", 22)}</span></div>'
             f'<div class="pad"><div class="row">{svc("DHL", 1, True)}<div class="grow"><h3 class="h2">Sneaker</h3>'
             '<div class="sub sm">Zalando · DHL · 89,95 €</div></div></div>'
             '<div class="card hero"><div class="sub xs up">Stand</div><div class="big3 acc">In Zustellung</div>'
             '<div class="sm"><b>heute erwartet</b> <span class="sub">(laut DHL)</span></div>'
             f'<div class="srcn">{ic("shield", 14)} Stand vom Paketdienst, abgefragt 9:12. Keine Ortung, keine erfundenen Zeiten.</div></div>'
             '<div class="sec">Verlauf</div><div class="card">' + tl(ev) + '</div>'
             '<div class="sec">Stand selbst setzen</div><div class="chips wrap"><span class="ch">Unterwegs</span><span class="ch on">In Zustellung</span>'
             '<span class="ch">Abholbereit</span><span class="ch">Zugestellt</span><span class="ch">Problem</span></div>'
             f'<div class="btn2 wide">Bei DHL ansehen {ic("ext", 16)}</div></div>')
    return phone(inner, bar("float", 0))


def det_v3():
    ev = [("In Zustellung", "heute 08:14", ("d", "Dienst"), "acc"), ("Im Zustellzentrum", "heute 05:02", ("d", "Dienst"), "sub"),
          ("Angelegt", "Sa 16:35", ("u", "du"), "sub")]
    inner = (sb() + f'<div class="nav"><span class="acc">{ic("back", 20)} Sendungen</span><b></b><span></span></div>'
             '<div class="pad"><div class="card bigstat"><div class="row">' + svc("DHL", 1) +
             '<span class="sub sm grow">Zalando</span>' + pill("heute erwartet", "acc") + '</div>'
             '<div class="bnm">Sneaker</div><div class="big3">In Zustellung</div>'
             '<div class="num sub sm">0034 0434 1612 3456 7890</div></div>'
             f'<div class="btn">Beim Paketdienst ansehen {ic("ext", 16)}</div>'
             '<div class="sub xs ctr">Dort kannst du umleiten oder einen Ablageort wählen.</div>'
             '<div class="sec">Letzte Meldungen</div><div class="card">' + tl(ev) +
             '<div class="more acc">Alle 6 Meldungen</div></div></div>')
    return phone(inner, bar("float", 0))


def det_v4():
    ev = [("Mo 08:14", "In Zustellung · Köln", "D"), ("Mo 05:02", "Zustellzentrum Köln", "D"), ("So 22:40", "Paketzentrum Hagen", "D"),
          ("Sa 18:20", "Unterwegs gesetzt", "Du"), ("Sa 16:35", "Angelegt durch Scan", "Du"), ("Sa 16:31", "Daten übermittelt", "D")]
    li = "".join(f'<div class="pr"><span class="num tcol">{a}</span><span class="grow sm2">{b}</span><span class="src s{"d" if c == "D" else "u"}">{c}</span></div>'
                 for a, b, c in ev)
    inner = (sb() + f'<div class="nav"><span class="acc">{ic("back", 20)}</span><b>Sneaker · DHL</b><span class="acc">{ic("ext", 20)}</span></div>'
             '<div class="pad"><div class="row"><div class="big3 grow">In Zustellung</div>' + pill("heute erwartet", "acc") + '</div>'
             '<div class="sec">Protokoll</div>'
             f'<div class="card lst">{li}</div></div>'
             '<div class="thumb"><div class="sub xs">Stand setzen</div><div class="seg five"><span>Unterw.</span><span class="on">Zustell.</span>'
             '<span>Abholb.</span><span>Zugest.</span><span>Problem</span></div>'
             '<div class="row2"><div class="btn2">Archivieren</div><div class="btn">Zugestellt ✓</div></div></div>')
    return phone(inner, '<div class="hi"></div>')


def det_v5():
    inner = (sb() + f'<div class="nav"><span class="acc">{ic("back", 20)}</span><b>Sneaker</b><span class="acc">Fertig</span></div>'
             f'<div class="pad"><div class="card mini"><div class="row">{svc("DHL", 1)}<div class="grow"><b>In Zustellung</b>'
             '<div class="sub xs">heute erwartet · laut DHL</div></div></div></div>'
             '<div class="seg"><span>Verlauf</span><span class="on">Angaben</span><span>Erinnern</span></div>'
             '<div class="card fl">'
             f'<div class="fr"><span class="sub sm">Nummer</span><span class="num sm2">0034 0434 1612 3456 7890</span>{ic("copy", 14, "mut")}</div>'
             '<div class="fr"><span class="sub sm">Paketdienst</span><b>DHL Paket</b></div>'
             '<div class="fr"><span class="sub sm">Händler</span><b>Zalando</b></div>'
             '<div class="fr"><span class="sub sm">Betrag</span><b>89,95 €</b></div>'
             '<div class="fr"><span class="sub sm">Notiz</span><span>Größe 43, ggf. zurück</span></div></div>'
             '<div class="card fl">'
             f'<div class="fr"><span class="grow">Erinnern am Liefertag</span>{toggle(True)}</div>'
             f'<div class="fr"><span class="grow">Als Rücksendung vormerken</span>{toggle(False)}</div></div>'
             f'<div class="btn2 wide">Bei DHL ansehen {ic("ext", 16)}</div><div class="del">Sendung löschen</div></div>')
    return phone(inner, bar("float", 0))


def pick_pk():
    ev = [("Bereit zur Abholung", "Fr 11.12. 14:05 · Packstation", None, "acc"), ("In Zustellung", "Fr 11.12. 08:10", None, "sub"),
          ("Im Paketzentrum bearbeitet", "Do 10.12. 23:12", None, "sub")]
    inner = (sb() + rib() + f'<div class="nav"><span class="acc">{ic("back", 20)} Zurück</span><b>Handyhülle</b><span class="acc">{ic("refresh", 20)}</span></div>'
             '<div class="pad"><div class="card stc"><div class="big3">Bereit zur Abholung</div>'
             '<div class="sub sm">DHL · 00340434169876543210</div><div class="sub sm">3 Tage unterwegs</div></div>' + tl(ev) +
             note("Kein eigener Bereich „Abholen“: kein Abholcode zum Vorzeigen, keine Frist, keine Erinnerung. "
                  "Den Code zeigt die App des Paketdienstes oder die Mitteilung.") + ad() + '</div>')
    return phone(inner, bar("pk", 0))


def pick_v2():
    inner = (sb() + title("Abholen", "2 Pakete warten auf dich") + '<div class="pad">'
             f'<div class="card codec"><div class="row">{svc("DHL", 1)}<div class="grow"><b>Handyhülle</b><div class="sub xs">eBay</div></div>'
             f'{pill("noch 4 Tage", "warn")}</div><div class="sub xs up ctr">Abholcode zum Vorzeigen</div>'
             f'<div class="code num">483 921</div><div class="sub xs ctr">{ic("sun", 14)} Bildschirm wird beim Öffnen heller</div></div>'
             f'<div class="card fl"><div class="fr">{ic("pin", 18, "acc")}<div class="grow"><b>Packstation 157</b>'
             '<div class="sub xs">Venloer Str. 389, 50825 Köln · rund um die Uhr</div></div></div>'
             f'<div class="fr">{ic("cal", 18, "warn")}<div class="grow"><b>Abholen bis Fr, 18.12.</b><div class="sub xs">danach geht es zurück an eBay</div></div></div>'
             f'<div class="fr">{ic("bell", 18, "acc")}<span class="grow">Erinnerung Do 17.12., 18:00</span>{toggle(True)}</div></div>'
             '<div class="btn">Abgeholt</div>'
             f'<div class="sec">Auch abholbereit</div><div class="card sc">{svc("HER", 3)}<div class="grow"><div class="nm">Bücher</div>'
             '<div class="sub sm">Paketshop Kiosk am Ring</div></div>' + pill("bis Mi 23.12.", "soft") + '</div></div>')
    return phone(inner, bar("float", 1))


def pick_v3():
    digits = "".join(f'<i class="num">{d}</i>' for d in "483921")
    inner = (sb() + title("Abholen") + '<div class="pad"><div class="seg"><span class="on">Handyhülle · DHL</span><span>Bücher · Hermes</span></div>'
             f'<div class="digits">{digits}</div><div class="sub sm ctr">Code für Packstation 157 · Venloer Str. 389</div>'
             '<div class="card fl"><div class="fr"><span class="sub sm grow">Frist</span><b class="warn">Fr 18.12. · noch 4 Tage</b></div>'
             '<div class="fr"><span class="sub sm grow">Erinnerung</span><b>Do 17.12., 18:00</b></div></div>'
             '<div class="btn huge">Abgeholt ✓</div><div class="sub xs ctr">Verschiebt die Sendung ins Archiv.</div></div>')
    return phone(inner, bar("float", 1))


def pick_v4():
    inner = (sb() + title("Abholen", "Zum Vorzeigen bereit") +
             '<div class="glow"><div class="row"><b class="grow">Handyhülle · DHL</b><span>Packstation 157</span></div>'
             '<div class="gcode num">483<br>921</div><div class="gs">Halte das Handy an den Bildschirm der Packstation</div></div>'
             '<div class="pad"><div class="card fl">'
             '<div class="fr"><span class="sub sm grow">Abholen bis</span><b class="warn">Fr 18.12.</b></div>'
             '<div class="fr"><span class="sub sm grow">Ort</span><b>Venloer Str. 389, Köln</b></div></div>'
             f'<div class="card sc">{svc("HER", 3)}<div class="grow"><div class="nm">Bücher</div><div class="sub sm">Kiosk am Ring · Code 77 41</div></div>'
             + pill("bis 23.12.", "soft") + '</div></div>')
    return phone(inner, bar("float", 1))


def pick_v5():
    def place(icn, name, addr, hours, items, deadline, kind):
        it = "".join(f'<div class="fr">{svc(c, k)}<span class="grow">{n}</span><span class="acc sm"><b>Code zeigen</b></span></div>'
                     for c, k, n in items)
        return (f'<div class="card pc"><div class="row"><span class="agi a-acc">{ic(icn, 20)}</span><div class="grow"><b>{name}</b>'
                f'<div class="sub xs">{addr}</div></div>{pill(deadline, kind)}</div><div class="sub xs">{hours}</div>{it}</div>')
    inner = (sb() + title("Abholen", "Nach Ort sortiert, dringendstes zuerst") + '<div class="pad">' +
             place("pin", "Packstation 157", "Venloer Str. 389, Köln · 650 m", "rund um die Uhr",
                   [("DHL", 1, "Handyhülle · eBay"), ("DHL", 1, "Kaffeefilter · Amazon")], "bis Fr 18.12.", "warn") +
             place("store", "Kiosk am Ring", "Hohenzollernring 12, Köln", "Mo–Sa 7–22 Uhr",
                   [("HER", 3, "Bücher · Thalia")], "bis Mi 23.12.", "soft") +
             place("store", "Postfiliale Ehrenfeld", "Venloer Str. 210, Köln", "Mo–Fr 9–18, Sa 9–13 Uhr",
                   [("POST", 2, "Einschreiben")], "bis Mo 21.12.", "soft") +
             f'<div class="btn2 wide">{ic("plus", 18)} Abholschein abfotografieren</div></div>')
    return phone(inner, bar("float", 1))


def ret_pk():
    rows = [("Buch „Der Schwarm“", "DHL", "Zugestellt 14.12."), ("Ladegerät", "Amazon", "Zugestellt 11.12."),
            ("Pullover", "Hermes", "Zugestellt 09.12."), ("Lampe", "DPD", "Zugestellt 02.12."), ("Teekanne", "GLS", "Zugestellt 28.11.")]
    li = "".join(f'<div class="lr"><div class="grow"><div class="nm">{n}</div><div class="sub sm">{s} · {st}</div></div>{ic("chev", 16, "mut")}</div>'
                 for n, s, st in rows)
    inner = (sb() + rib() + title("Archiv") + f'<div class="pad"><div class="card lst">{li}</div>' +
             note("Kein Bereich für Rücksendungen: keine Frist, kein „abgeschickt am“, keine Erstattung, keine Summe. "
                  "Eine Rücksendung ist nur eine weitere Sendungsnummer.") + ad() + '</div>')
    return phone(inner, bar("pk", 1))


def ret_v2():
    def r(name, shop, amt, f1, f2, f3, st, kind, btn=""):
        return (f'<div class="card rc"><div class="row"><div class="grow"><b>{name}</b><div class="sub xs">{shop}</div></div>'
                f'<b class="num">{amt}</b></div><div class="tri"><div><span class="sub xs">Frist</span><b>{f1}</b></div>'
                f'<div><span class="sub xs">abgeschickt</span><b>{f2}</b></div><div><span class="sub xs">Erstattung</span><b>{f3}</b></div></div>'
                f'<div class="row">{pill(st, kind)}<span class="grow"></span>{btn}</div></div>')
    inner = (sb() + title("Rücksendungen", None, f'<span class="ibtn">{ic("plus", 20)}</span>') + '<div class="pad">'
             '<div class="sum"><span>Noch offen</span><b class="num">84,90 €</b><span class="xs">aus 2 Rücksendungen</span></div>' +
             r("Kleid", "Zalando · Hermes", "59,95 €", "23.12. ✓", "10.12.", "erw. bis 24.12.", "Unterwegs zum Händler", "soft") +
             r("Jeans", "About You", "24,95 €", "19.12.", "–", "–", "Frist: noch 5 Tage", "warn",
               '<span class="acc sm"><b>Abgeschickt</b></span>') +
             '<div class="card rc done"><div class="row"><div class="grow"><b>Lampe</b><div class="sub xs">IKEA</div></div>'
             '<b class="num">39,00 €</b></div>' + pill("Geld zurück am 08.12.", "ok") + '</div></div>')
    return phone(inner, bar("float", 3))


def ret_v3():
    def stg(n):
        lab = ["Frist", "Abgeschickt", "Angekommen", "Geld da"]
        return '<div class="stg">' + "".join(f'<div class="sg{" on" if i < n else ""}"><i></i><span>{l}</span></div>'
                                             for i, l in enumerate(lab)) + '</div>'
    inner = (sb() + title("Rücksendungen", "Bis das Geld zurück ist") + '<div class="pad">'
             '<div class="row sumline"><span class="grow">Noch offen</span><b class="num">84,90 €</b></div>'
             '<div class="card rc"><div class="row"><b class="grow">Kleid · Zalando</b><b class="num">59,95 €</b></div>' + stg(2) +
             '<div class="sub xs">Erstattung erwartet bis Do 24.12. (14 Tage nach Absenden)</div></div>'
             '<div class="card rc"><div class="row"><b class="grow">Jeans · About You</b><b class="num">24,95 €</b></div>' + stg(1) +
             '<div class="warn xs"><b>Bis Sa 19.12. abschicken</b> · Retourenschein liegt bei</div></div>'
             '<div class="card rc"><div class="row"><b class="grow">Lampe · IKEA</b><b class="num">39,00 €</b></div>' + stg(4) +
             '<div class="sub xs">Erstattet am 08.12.</div></div></div>')
    return phone(inner, bar("float", 3))


def ret_v4():
    rows = [("Kleid", "Zalando", "59,95 €", "Geld erwartet bis 24.12.", "acc"), ("Jeans", "About You", "24,95 €", "Abschicken bis 19.12.", "warn"),
            ("Lampe", "IKEA", "39,00 €", "Erstattet 08.12.", "ok"), ("Bluse", "H&M", "29,99 €", "Erstattet 30.11.", "ok")]
    li = "".join(f'<div class="dr"><i class="stripe s-{k}"></i><div class="grow"><div class="nm sm2">{n} · {s}</div>'
                 f'<div class="xs {k}">{t}</div></div><b class="num">{a}</b></div>' for n, s, a, t, k in rows)
    inner = (sb() + title("Rücksendungen") + '<div class="pad"><div class="huge2"><span class="sub sm">Noch offen</span>'
             '<b class="num">84,90 €</b><span class="sub xs">2 Rücksendungen · nächste Frist Sa 19.12.</span></div>'
             f'<div class="card lst dense">{li}</div>'
             f'<div class="btn2 wide">{ic("plus", 18)} Rücksendung anlegen</div></div>')
    return phone(inner, bar("float", 3))


def ret_v5():
    def ag(icn, kind, t, s, d):
        return (f'<div class="ag"><span class="agi a-{kind}">{ic(icn, 18)}</span><div class="grow"><div class="nm sm2">{t}</div>'
                f'<div class="sub xs">{s}</div></div><b class="sm {kind}">{d}</b></div>')
    inner = (sb() + title("Rücksendungen", "Fristen der Reihe nach") + '<div class="pad">'
             '<div class="card sumrow"><span class="grow">Noch offen</span><b class="num">84,90 €</b></div>'
             '<div class="sec">Diese Woche</div><div class="card agl">' +
             ag("ret", "warn", "Jeans zurückschicken", "About You · 24,95 € · Retourenschein in der Mail", "Sa 19.12.") + '</div>'
             '<div class="sec">Nächste Woche</div><div class="card agl">' +
             ag("euro", "acc", "Erstattung Kleid prüfen", "Zalando · 59,95 € · abgeschickt 10.12.", "Do 24.12.") + '</div>'
             '<div class="sec">Erledigt</div><div class="card agl">' +
             ag("check", "ok", "Lampe erstattet", "IKEA · 39,00 €", "08.12.") +
             ag("check", "ok", "Bluse erstattet", "H&M · 29,99 €", "30.11.") + '</div>'
             f'<div class="btn2 wide">{ic("plus", 18)} Rücksendung anlegen</div></div>')
    return phone(inner, bar("float", 3))


def prof_pk():
    def g(items):
        return '<div class="card lst">' + "".join(
            f'<div class="lr">{ic(i, 20, "acc")}<span class="grow">{t}</span>{ic("chev", 16, "mut")}</div>' for i, t in items) + '</div>'
    inner = (sb() + rib() + title("Einstellungen") + '<div class="pad">'
             f'<div class="card prem"><b>Premium</b><div class="sm">Ohne Werbung · Mitteilungen · unbegrenzt viele Sendungen</div>'
             '<div class="btn">7 Tage gratis testen</div></div>' +
             g([("user", "Anmelden / Konto"), ("refresh", "Abgleich mit Web und Browser")]) +
             g([("bell", "Mitteilungen"), ("globe", "Sprache"), ("sun", "Darstellung")]) +
             g([("star", "App bewerten"), ("help", "Hilfe und Kontakt")]) + ad() + '</div>')
    return phone(inner, bar("pk", 2))


def prof_v2():
    inner = (sb() + title("Ich") + '<div class="pad">'
             '<div class="card plus2"><div class="row"><b class="grow">Paketlotse Plus</b>' + pill("7 Tage gratis", "acc") + '</div>'
             '<div class="sm">Unbegrenzt viele Sendungen, Rücksende-Wächter mit Summe</div>'
             '<div class="row2"><div class="pz on"><b class="num">9,99 €</b><span class="xs">pro Jahr</span></div>'
             '<div class="pz"><b class="num">1,99 €</b><span class="xs">pro Monat</span></div></div>'
             '<div class="sub xs">Gratis: 5 offene Sendungen (3 belegt). Kündigen jederzeit in den iPhone-Einstellungen, kein Wochenabo.</div></div>'
             '<div class="sec">Erinnerungen</div><div class="card fl">'
             f'<div class="fr"><span class="grow">Am erwarteten Liefertag</span>{toggle(True)}</div>'
             f'<div class="fr"><span class="grow">Abholfrist (Vortag 18 Uhr)</span>{toggle(True)}</div>'
             f'<div class="fr"><span class="grow">Rücksendefrist und Erstattung</span>{toggle(True)}</div></div>'
             '<div class="sec">Datenblatt</div><div class="card twocol"><div><b class="sm">Bleibt auf dem iPhone</b>'
             '<div class="xs sub">Sendungen, Namen, Abholcodes, Beträge, Notizen</div></div>'
             '<div><b class="sm">Geht hinaus</b><div class="xs sub">nur Nummer + Dienst zur Abfrage, nichts gespeichert</div></div></div>'
             f'<div class="row2"><div class="btn2">{ic("down", 16)} Sichern</div><div class="btn2 badt">{ic("trash", 16)} Alles löschen</div></div></div>')
    return phone(inner, bar("float", 4))


def prof_v3():
    inner = (sb() + '<div class="pad"><div class="offer"><div class="xs up">Paketlotse Plus</div><div class="big3">Alle Pakete, ohne Grenze</div>'
             '<div class="sm">Unbegrenzt Sendungen · Rücksende-Wächter · später Abfrage und Mitteilungen</div>'
             '<div class="opt on"><b class="grow">Jahr</b><b class="num">9,99 €</b></div>'
             '<div class="opt"><b class="grow">Monat</b><b class="num">1,99 €</b></div>'
             '<div class="btn inv">7 Tage gratis testen</div><div class="xs">Danach 9,99 €/Jahr · jederzeit kündbar</div></div>'
             '<div class="card lst">' + "".join(
                 f'<div class="lr">{ic(i, 20, "acc")}<span class="grow">{t}</span><span class="sub sm">{v}</span>{ic("chev", 16, "mut")}</div>'
                 for i, t, v in [("bell", "Erinnerungen", "4 an"), ("globe", "Sprache", "Deutsch"), ("sun", "Darstellung", "System"),
                                 ("shield", "Datenblatt", ""), ("down", "Sichern", "")]) + '</div>'
             '<div class="del">Alle Daten löschen</div></div>')
    return phone(inner, bar("float", 4))


def prof_v4():
    inner = (sb() + title("Ich") + '<div class="pad"><div class="card dsb">'
             f'<div class="row">{ic("shield", 22, "ok")}<b class="grow">Deine Daten bleiben hier</b></div>'
             '<div class="dsr"><span>Sendungen, Namen, Beträge</span><b class="ok">auf dem iPhone</b></div>'
             '<div class="dsr"><span>Abholcodes, Notizen</span><b class="ok">auf dem iPhone</b></div>'
             '<div class="dsr"><span>Sendungsnummer + Dienst</span><b class="warn">nur zur Abfrage</b></div>'
             '<div class="dsr"><span>Kamera-Bild beim Scannen</span><b class="ok">nie gespeichert</b></div>'
             '<div class="dsr"><span>Konto, Werbung, Postfach</span><b>gibt es nicht</b></div></div>'
             '<div class="card lst">' + "".join(
                 f'<div class="lr">{ic(i, 20, "acc")}<span class="grow">{t}</span><span class="sub sm">{v}</span>{ic("chev", 16, "mut")}</div>'
                 for i, t, v in [("bell", "Erinnerungen", "4 an"), ("globe", "Sprache", "Deutsch"), ("down", "Sichern", ""),
                                 ("trash", "Alles löschen", "")]) + '</div>'
             '<div class="card sc"><div class="grow"><b>Plus</b><div class="sub xs">9,99 €/Jahr oder 1,99 €/Monat</div></div>' +
             pill("ansehen", "acc") + '</div></div>')
    return phone(inner, bar("float", 4))


def prof_v5():
    tiles = [("star", "Plus", "9,99 €/Jahr", "acc"), ("bell", "Erinnerungen", "4 an", "acc2"), ("shield", "Datenblatt", "alles lokal", "ok"),
             ("globe", "Sprache", "Deutsch", "c3"), ("down", "Sichern", "zuletzt 01.12.", "c3"), ("archive", "Archiv", "23 Sendungen", "c3"),
             ("help", "Hilfe", "Fragen", "c3"), ("trash", "Löschen", "alles", "bad")]
    t = "".join(f'<div class="gt"><span class="agi a-{k}">{ic(i, 22)}</span><b>{n}</b><span class="sub xs">{v}</span></div>'
                for i, n, v, k in tiles)
    inner = (sb() + title("Ich", "Gratis · 3 von 5 Sendungen") + f'<div class="pad"><div class="grid">{t}</div></div>')
    return phone(inner, bar("float", 4))


def logo(size=88):
    return (f'<div class="logo" style="width:{size}px;height:{size}px">{ic("box", int(size * .5))}'
            '<i class="w1"></i><i class="w2"></i><i class="w3"></i></div>')


def wel_pk():
    inner = (sb() + rib() + f'<div class="pad"><div class="row"><span class="grow"></span><span class="sub">{ic("x", 20)}</span></div>'
             f'<div class="ill">{ic("truck", 64)}</div><h3 class="h1 ctr">Premium freischalten</h3>'
             '<div class="sub ctr sm">Verfolge Pakete von über 600 Diensten</div><div class="card lst">' + "".join(
                 f'<div class="lr">{ic("check", 18, "ok")}<span class="grow">{t}</span></div>'
                 for t in ["Keine Werbung", "Mitteilungen bei jedem neuen Stand", "Unbegrenzt viele Sendungen", "Abgleich mit Web"]) +
             '</div><div class="opt on"><b class="grow">Jahr</b><b class="num">Preis je Land</b></div>'
             '<div class="opt"><b class="grow">Monat</b><b class="num">Preis je Land</b></div>'
             '<div class="btn">7 Tage gratis testen</div><div class="sub xs ctr">Bewertungen: Kündigung nur über den Store, Abo-Ärger. '
             'Aufbau vermutet, Video-Auswertung steht aus.</div></div>')
    return phone(inner, bar("none"))


def wel_v2():
    def pr(i, t, s):
        return f'<div class="prm"><span class="agi a-acc">{ic(i, 22)}</span><div class="grow"><b>{t}</b><div class="sub sm">{s}</div></div></div>'
    inner = (sb() + '<div class="pad wel">' + logo() + '<h3 class="h1 ctr">Paketlotse</h3>'
             '<div class="ctr sm sub">Alle Pakete in einer Liste – was heute kommt, was du abholen musst, wo noch Geld aussteht.</div>' +
             pr("scan", "Etikett scannen", "Der Paketdienst wird erkannt, in höchstens drei Tipps.") +
             pr("pin", "Abholcode immer griffbereit", "Groß zum Vorzeigen, mit Frist und Erinnerung.") +
             pr("ret", "Rücksendung bis das Geld da ist", "Fristen und offene Summe im Blick.") +
             f'<div class="trust">{ic("shield", 16)} Keine Werbung, kein Konto. Deine Daten bleiben auf dem iPhone.</div>'
             '<div class="btn">Los geht’s</div><div class="sub xs ctr">Gratis bis 5 Sendungen · Plus 9,99 €/Jahr oder 1,99 €/Monat</div></div>')
    return phone(inner, bar("none"))


def wel_v3():
    route = ('<svg class="route" viewBox="0 0 340 170"><path d="M20 140 C 90 140, 80 40, 170 60 S 270 150, 320 30" '
             'fill="none" stroke="var(--acc)" stroke-width="4" stroke-dasharray="2 12" stroke-linecap="round"/>'
             '<circle cx="20" cy="140" r="10" fill="var(--acc2)"/><circle cx="170" cy="60" r="10" fill="var(--acc)"/>'
             '<circle cx="320" cy="30" r="12" fill="var(--ok)"/></svg>')
    inner = (sb() + '<div class="pad">' + route + '<h3 class="h1">Willkommen an Bord.</h3>'
             '<div class="sub sm">Paketlotse begleitet jede Bestellung vom Versand bis zur Haustür – und zurück.</div>'
             '<div class="cards3">' + "".join(
                 f'<div class="card c3">{ic(i, 22, "acc")}<b>{t}</b><span class="sub xs">{s}</span></div>'
                 for i, t, s in [("box", "Sendungen", "alle Dienste in einer Liste"), ("pin", "Abholen", "Code zum Vorzeigen"),
                                 ("ret", "Rücksendungen", "bis das Geld da ist")]) + '</div>'
             '<div class="btn">Los geht’s</div><div class="sub xs ctr">Ohne Konto · ohne Werbung · gratis bis 5 Sendungen</div></div>')
    return phone(inner, bar("none"))


def wel_v4():
    inner = (sb() + '<div class="pad wel4"><h3 class="mega">Hallo.</h3><div class="big3">Drei Dinge,<br>die Paketlotse für dich tut:</div>'
             '<ol class="nl"><li><span><b>Pakete</b> aller Dienste in einer Liste</span></li><li><span><b>Abholcodes</b> groß zum Vorzeigen</span></li>'
             '<li><span><b>Rücksendungen</b> bis das Geld zurück ist</span></li></ol><div class="grow"></div>'
             '<div class="sub xs">Kein Konto. Keine Werbung. Alles bleibt auf diesem iPhone.</div><div class="btn">Weiter</div></div>')
    return phone(inner, bar("none"))


def wel_v5():
    inner = (sb() + '<div class="pad"><div class="stack">' +
             ship_card(1, "DHL", "Sneaker", "Zalando", "In Zustellung", "heute") +
             f'<div class="card sc tilt">{svc("DHL", 1)}<div class="grow"><div class="nm">Handyhülle</div><div class="sub sm">Packstation 157</div></div>'
             '<b class="num acc">483 921</b></div>'
             '<div class="card sc tilt2"><div class="grow"><div class="nm">Kleid · Zalando</div><div class="sub sm">Erstattung erwartet bis 24.12.</div></div>'
             '<b class="num warn">59,95 €</b></div></div>'
             '<h3 class="h1">So sieht dein Paket-Alltag gleich aus.</h3>'
             '<div class="sub sm">Lege jetzt deine erste Sendung an – Etikett scannen oder Nummer aus der Versandmail einfügen.</div>'
             f'<div class="btn">{ic("scan", 18)} Erste Sendung scannen</div><div class="btn2 wide">Nummer einfügen</div>'
             '<div class="sub xs ctr">Später · gratis bis 5 Sendungen</div></div>')
    return phone(inner, bar("none"))


# --------------------------------------------------------------------------------------------------------------------
# Inhalt der Seite: 8 Bildschirme × 5 Varianten (Index 0 = Marktführer, genau eine Empfehlung)
# --------------------------------------------------------------------------------------------------------------------
PK = "Nachzeichnung zum Vergleich, wird nie gebaut"
SCREENS = [
    dict(id="start", nr=1, name="Startseite „Sendungen“", empf=1, vars=[
        (start_pk, "So macht es der Marktführer (pkge)",
         "Titel „Meine Sendungen“, Feld „Sendungsnummer eingeben“, flache Liste mit Dienst, letztem Stand und Tagen unterwegs, Werbebanner, ＋ oben rechts."),
        (start_v2, "Überblick oben",
         "Statt einer flachen Liste zuerst drei Zahlen (heute, abholen, Geld offen), dann Filter und Gruppen „Heute erwartet“ / „Unterwegs“ mit „erwartet“-Datum.",
         "Beantwortet die drei Fragen des Soll (was kommt heute, was abholen, wo fehlt Geld) ohne Tippen und bleibt trotzdem eine gut lesbare Liste."),
        (start_v3, "Ruhige große Karten",
         "Eine große Karte je Sendung mit Name in groß und Datum rechts, keine Gruppen; schön ruhig, aber nur vier Sendungen pro Blick."),
        (start_v4, "Dichte Zeilen mit Reitern",
         "Reiter Aktiv · Abholen · Archiv und schmale Zeilen mit Farbstreifen je Stand: acht Sendungen auf einen Blick, wenig Luft."),
        (start_v5, "Wochen-Plan",
         "Kein Listenaufbau, sondern ein Wochenplan: Lieferungen, Abholfristen und Rücksendefristen nach Tag sortiert."),
    ]),
    dict(id="add", nr=2, name="Sendung hinzufügen (höchstens 3 Tipps)", empf=1, vars=[
        (add_pk, "So macht es der Marktführer (pkge)",
         "Formular: Nummer eintippen, Dienst „automatisch erkennen“, Name, Mitteilungen nur Premium, „Sendung verfolgen“; Tastatur offen."),
        (add_v2, "Alles auf einer Seite",
         "Kamera, Einfügen, „DHL erkannt“ mit Ändern, Name und Speichern auf einer Seite mit Schritten 1–3 statt eines Formulars.",
         "Genau der Ablauf aus dem Soll in drei Tipps, Erkennung sichtbar und änderbar, nichts muss getippt werden."),
        (add_v3, "Drei nummerierte Karten",
         "Jeder Schritt eine eigene Karte, der Dienst wird als Auswahl mit „erkannt“ gezeigt; sehr klar, aber ohne Kamera-Sucher."),
        (add_v4, "Vollbild-Scanner",
         "Kamera bildschirmfüllend, Ergebnis im Blatt darunter: fühlt sich wie Scannen an der Kasse an, Einfügen ist nur ein Link."),
        (add_v5, "Einfügen zuerst",
         "Erkennt die Nummer aus der Zwischenablage (Versandmail kopiert) und speichert mit einem Tipp; Scannen ist zweitrangig."),
    ]),
    dict(id="bar", nr=3, name="Menüleiste", empf=1, vars=[
        (bar_pk, "So macht es der Marktführer (pkge)",
         "Feste Leiste mit drei Reitern (Sendungen, Archiv, Einstellungen), ＋ oben rechts; Abholen und Rücksendungen fehlen (Aufbau vermutet)."),
        (bar_v2, "Schwebend, fünf Ziele beschriftet",
         "Schwebende Leiste mit Sendungen · Abholen · ＋ · Rücksendungen · Ich, ＋ erhöht in der Mitte statt oben rechts.",
         "Alle Ziele lesbar, ＋ im Daumenbereich, entspricht der Pflicht P1 und der gebauten App."),
        (bar_v3, "Schwebend mit Zählern",
         "Gleiche Ziele, dazu Zähler an Abholen und Rücksendungen; ＋ bündig, dadurch flacher und unruhiger."),
        (bar_v4, "Kapsel mit Schnell-Auswahl",
         "Dunkle Kapsel, nur das aktive Ziel beschriftet; ＋ öffnet eine Auswahl Scannen · Einfügen · Rücksendung."),
        (bar_v5, "Reiter oben, ＋-Knopf unten rechts",
         "Kein Menü unten: drei Reiter oben, Profil als Kreis oben rechts, ein großer „＋ Sendung“-Knopf schwebt unten rechts."),
    ]),
    dict(id="detail", nr=4, name="Sendungsdetail mit Zeitleiste", empf=1, vars=[
        (det_pk, "So macht es der Marktführer (pkge)",
         "Stand und Tage unterwegs oben, Kartenfeld (umstritten), Meldungen des Dienstes als Liste, Aktualisieren-Knopf, Werbung."),
        (det_v2, "Stand groß, Herkunft sichtbar",
         "Stand groß mit „erwartet (laut DHL)“, jeder Eintrag zeigt „vom Dienst“ oder „von dir“, Stand per Fingertipp, „Bei DHL ansehen“; keine Karte, keine Tage-Zählung.",
         "Ehrlich (P4, keine erfundenen Zeiten), beantwortet „wann kommt es“ sofort und erlaubt Stand und offizielle Seite ohne Umweg."),
        (det_v3, "Statuskarte und großer Dienst-Knopf",
         "Große Statuskarte, darunter sofort „Beim Paketdienst ansehen“ zum Umleiten; Verlauf nur gekürzt."),
        (det_v4, "Protokoll mit Daumen-Leiste",
         "Meldungen als Tabelle mit Zeitspalte, Stand-Knöpfe fest unten im Daumenbereich; viel Inhalt, kleine Knöpfe."),
        (det_v5, "Reiter Verlauf · Angaben · Erinnern",
         "Detail in drei Reitern, gezeigt „Angaben“ mit Nummer, Händler, Betrag, Notiz und Schaltern; Verlauf ist einen Tipp entfernt."),
    ]),
    dict(id="pickup", nr=5, name="Abholen (Code zum Vorzeigen)", empf=1, vars=[
        (pick_pk, "So macht es der Marktführer (pkge)",
         "Kein eigener Bereich: „Bereit zur Abholung“ ist nur eine Meldung in der Zeitleiste, ohne Code, Frist oder Erinnerung."),
        (pick_v2, "Code riesig, alles in einer Ansicht",
         "Eigener Bereich: Code groß zum Vorzeigen, Ort, Frist, Erinnerung und „Abgeholt“, weitere Abholungen darunter.",
         "An der Packstation zählt nur der Code: er ist das Größte auf dem Bildschirm, Frist und Ort stehen direkt darunter."),
        (pick_v3, "Ziffern in Kästen, Reiter je Paket",
         "Jede Ziffer in einem Kasten, Pakete über Reiter, sehr großer „Abgeholt“-Knopf; Ort nur als Textzeile."),
        (pick_v4, "Leuchtkarte für die Sonne",
         "Code auf vollflächiger Akzentfarbe, zweizeilig riesig – draußen bei Sonne am besten lesbar, Details klein darunter."),
        (pick_v5, "Nach Ort sortiert",
         "Abholungen nach Packstation/Paketshop gruppiert mit Öffnungszeiten und Frist, Code erst auf Tippen; gut bei vielen Paketen."),
    ]),
    dict(id="returns", nr=6, name="Rücksendungen (Rücksende-Wächter)", empf=1, vars=[
        (ret_pk, "So macht es der Marktführer (pkge)",
         "Kein eigener Bereich: an dieser Stelle steht das Archiv zugestellter Sendungen; eine Rücksendung ist nur eine weitere Nummer."),
        (ret_v2, "Summe und drei Felder je Rücksendung",
         "Summe „Noch offen 84,90 €“ oben, je Rücksendung Frist · abgeschickt · Erstattung und ein nächster Schritt.",
         "Der Rücksende-Wächter vollständig (V1): man sieht Geld, Frist und nächsten Schritt ohne Rechnen."),
        (ret_v3, "Vier Stufen bis „Geld da“",
         "Jede Rücksendung als Stufenleiste Frist → Abgeschickt → Angekommen → Geld da; sehr anschaulich, braucht viel Höhe."),
        (ret_v4, "Riesige Summe, schmale Zeilen",
         "Summe als Blickfang, darunter schlanke Zeilen mit dem jeweils nächsten Datum; gut für viele Rücksendungen."),
        (ret_v5, "Fristen der Reihe nach",
         "Nach Woche sortierte Aufgaben („Jeans zurückschicken bis Sa“) statt nach Händler; Erledigtes unten."),
    ]),
    dict(id="profile", nr=7, name="Profil „Ich“", empf=1, vars=[
        (prof_pk, "So macht es der Marktführer (pkge)",
         "„Einstellungen“ mit Premium-Werbung oben, Konto und Web-Abgleich, Mitteilungen, Sprache, Bewerten, Werbebanner."),
        (prof_v2, "Plus ehrlich, Erinnerungen, Datenblatt",
         "Kein Konto: Plus mit beiden Preisen und Kündigungsweg, Erinnerungs-Schalter, Datenblatt in zwei Spalten, Sichern und Löschen.",
         "Vollständig und ehrlich (P6, P7, V3): Preis, Kündigung und Datenweg stehen offen da, nichts ist versteckt."),
        (prof_v3, "Plus-Angebot zuerst",
         "Großes Plus-Angebot mit Jahr/Monat oben, darunter knappe Liste; klar, wirkt aber werblich."),
        (prof_v4, "Datenblatt zuerst",
         "Ganz oben, welche Daten wo bleiben; Plus rückt als kleine Zeile nach unten."),
        (prof_v5, "Kachel-Raster",
         "Acht Kacheln statt einer Liste (Plus, Erinnerungen, Datenblatt, Sprache …); schnell, aber weniger Erklärung."),
    ]),
    dict(id="welcome", nr=8, name="Gesamtbild (Begrüßung)", empf=1, vars=[
        (wel_pk, "So macht es der Marktführer (pkge)",
         "Begrüßung mündet in Premium-Angebot mit Probezeit (vermutet, laut Bewertungen Abo-Ärger); Hauptversprechen „600+ Dienste“."),
        (wel_v2, "Symbol, drei Versprechen, Preis offen",
         "Eigenes Symbol und drei Versprechen (Scannen, Abholcode, Rücksendung), Preis offen unter „Los geht’s“ statt Abo-Angebot.",
         "Zeigt in einem Blick den eigenen Nutzen und ist ehrlich zum Preis, ohne Druck und ohne Konto."),
        (wel_v3, "Routen-Zeichnung und drei Karten",
         "Freundliche Zeichnung eines Weges, die drei Bereiche als Karten; einladend, die Zeichnung braucht Platz."),
        (wel_v4, "Große Schrift, nummeriert",
         "„Hallo.“ in sehr großer Schrift und drei nummerierte Sätze; sehr ruhig, wenig Bild."),
        (wel_v5, "Beispiel-Karten und gleich scannen",
         "Zeigt fertige Beispiel-Karten und führt direkt zur ersten Sendung statt zu einer Erklärung."),
    ]),
]

# --------------------------------------------------------------------------------------------------------------------
# CSS
# --------------------------------------------------------------------------------------------------------------------
PAGE_CSS = r"""
:root{--pbg:#F6F6F9;--pcard:#FFFFFF;--pink:#15151C;--psub:#5B5C6E;--pline:#DEDEE8;--pacc:#4B23D6;--pmark:#B4530A;--pbez:#1A1A22}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--pbg:#101016;--pcard:#1A1A23;--pink:#F1F1F7;--psub:#A7A8BA;--pline:#2D2D3B;--pacc:#A893FF;--pmark:#FFB46B;--pbez:#000}}
:root[data-theme="dark"]{--pbg:#101016;--pcard:#1A1A23;--pink:#F1F1F7;--psub:#A7A8BA;--pline:#2D2D3B;--pacc:#A893FF;--pmark:#FFB46B;--pbez:#000}
*{box-sizing:border-box}
html,body{margin:0;overflow-x:hidden}
body{background:var(--pbg);color:var(--pink);font:15px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;padding:20px 16px 60px}
.wrap{max-width:1400px;margin:0 auto}
h1{font-size:28px;line-height:1.2;margin:0 0 6px;letter-spacing:-.4px}
h2{font-size:21px;margin:0 0 4px;letter-spacing:-.2px}
.lead{color:var(--psub);max-width:820px;margin:0 0 8px}
.marks{max-width:820px;font-size:14px;color:var(--psub);border-left:3px solid var(--pacc);padding:2px 0 2px 10px;margin:10px 0 0}
.bx{display:inline-block;font-size:11px;font-weight:800;letter-spacing:.04em;text-transform:uppercase;padding:2px 8px;border-radius:6px;white-space:nowrap}
.bx.e{background:var(--pacc);color:var(--pcard)}
.bx.m{background:transparent;color:var(--pmark);border:1.5px solid var(--pmark)}
.bx.n{background:var(--pline);color:var(--pink)}
section{margin-top:34px}
.toolbar{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin:12px 0 4px;font-size:14px;color:var(--psub)}
.toolbar button{font:inherit;font-weight:600;color:var(--pink);background:var(--pcard);border:1px solid var(--pline);border-radius:8px;padding:6px 12px;cursor:pointer;min-height:36px}
.toolbar button[aria-pressed="true"]{border-color:var(--pacc);color:var(--pacc);box-shadow:inset 0 0 0 1px var(--pacc)}
.gds{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:12px;margin-top:12px}
.gd{all:unset;box-sizing:border-box;display:flex;flex-direction:column;gap:8px;background:var(--pcard);border:1px solid var(--pline);border-radius:14px;padding:12px;cursor:pointer;color:var(--pink)}
.gd:focus-visible{outline:3px solid var(--pacc);outline-offset:2px}
.gd[aria-pressed="true"]{border-color:var(--pacc);box-shadow:0 0 0 2px var(--pacc)}
.gd .t{display:flex;gap:8px;align-items:center;flex-wrap:wrap}
.gd .t b{font-size:16px}
.gd .art{font-size:12px;color:var(--psub)}
.gd p{margin:0;font-size:13.5px;line-height:1.45}
.gd .ew{font-size:13px;color:var(--pink);border-top:1px dashed var(--pline);padding-top:6px}
.gd .sel{font-size:12px;font-weight:700;color:var(--pacc)}
.gp{border-radius:10px;padding:10px;background:var(--bg);color:var(--ink);font-family:var(--font);border:1px solid var(--line)}
.gp .gpt{font-family:var(--fh);font-weight:var(--hw);letter-spacing:var(--hls);font-size:19px;line-height:1.1}
.gp .sw{display:flex;gap:4px;margin:8px 0}
.gp .sw i{flex:1;height:18px;border-radius:4px;border:1px solid var(--line)}
.gp .gr{display:flex;gap:6px;align-items:center}
.gp .gb{background:var(--acc);color:var(--onacc);border-radius:var(--radius);padding:5px 10px;font-size:12px;font-weight:700}
.gp .gc{background:var(--card);border:var(--bw) solid var(--line);border-radius:var(--radius);padding:5px 8px;font-size:12px;display:flex;gap:6px;align-items:center;flex:1;box-shadow:var(--shadow)}
.gp .gc .ic{stroke:var(--acc);fill:var(--acc);fill-opacity:var(--icf);stroke-width:var(--sw);stroke-linecap:var(--cap);stroke-linejoin:round}
.gp .gn{font-family:var(--num);font-weight:700}
.scr-h{display:flex;flex-wrap:wrap;align-items:baseline;gap:4px 12px}
.scr-h .hint{font-size:13px;color:var(--psub)}
.vrow{display:flex;gap:14px;overflow-x:auto;padding:10px 2px 14px;scroll-snap-type:x proximity;-webkit-overflow-scrolling:touch}
.v{flex:0 0 268px;scroll-snap-align:start;display:flex;flex-direction:column;gap:6px;background:var(--pcard);border:1px solid var(--pline);border-radius:16px;padding:12px}
.v.is-e{border-color:var(--pacc);box-shadow:0 0 0 2px var(--pacc)}
.v.is-m{border-style:dashed;border-color:var(--pmark)}
.v .vt{display:flex;gap:6px;flex-wrap:wrap;align-items:center}
.v h4{margin:0;font-size:15px;line-height:1.3}
.v p{margin:0;font-size:13px;line-height:1.45;color:var(--psub)}
.v p.ew{color:var(--pink)}
.v .dev{margin-top:auto}
.dev{width:244px;height:514px;padding:6px;overflow:hidden;background:var(--pbez);border-radius:34px;align-self:center;flex:none}
.dev .ph{transform:scale(.594);transform-origin:0 0}
footer{margin-top:40px;font-size:13px;color:var(--psub);max-width:820px}
@media (max-width:520px){h1{font-size:24px}.v{flex-basis:262px}}
"""

PH_CSS = r"""
.ph{width:390px;height:844px;position:relative;overflow:hidden;border-radius:46px;background:var(--bg);color:var(--ink);font-family:var(--font);font-size:15px;line-height:1.35;text-align:left}
.ph *{box-sizing:border-box}
.ph .ic{fill:currentColor;fill-opacity:var(--icf);stroke:currentColor;stroke-width:var(--sw);stroke-linecap:var(--cap);stroke-linejoin:round;flex:none;vertical-align:middle}
.ph .ic.mut{color:var(--sub);fill-opacity:0}
.ph .ic.acc,.ph .acc{color:var(--acc)} .ph .warn{color:var(--warn)} .ph .ok{color:var(--ok)} .ph .bad{color:var(--bad)}
.ph .ic.ok{color:var(--ok)} .ph .ic.warn{color:var(--warn)}
.ph .sub{color:var(--sub)} .ph .sm{font-size:13px} .ph .sm2{font-size:14px} .ph .xs{font-size:12px} .ph .up{text-transform:uppercase;letter-spacing:.08em;font-weight:700}
.ph .ctr{text-align:center} .ph .grow{flex:1;min-width:0} .ph .num{font-family:var(--num);font-variant-numeric:tabular-nums}
.ph .row{display:flex;align-items:center;gap:10px} .ph .row2{display:flex;gap:10px} .ph .row2>*{flex:1}
.ph .sb{height:50px;display:flex;justify-content:space-between;align-items:center;padding:14px 32px 0 36px;font-size:16px;position:relative;z-index:3}
.ph .sbi{display:flex;align-items:flex-end;gap:2px} .ph .sbi i{width:3.5px;background:currentColor;border-radius:1px}
.ph .sbi i:nth-child(1){height:5px}.ph .sbi i:nth-child(2){height:7px}.ph .sbi i:nth-child(3){height:9px}.ph .sbi i:nth-child(4){height:11px}
.ph .sbi em{width:24px;height:11px;border:1.5px solid currentColor;border-radius:3px;margin-left:6px;position:relative}
.ph .sbi em::after{content:"";position:absolute;inset:1.5px 5px 1.5px 1.5px;background:currentColor;border-radius:1px}
.ph .rib{margin:2px 16px 0;padding:5px 10px;border:1.5px dashed var(--warn);color:var(--warn);font-size:12px;font-weight:700;border-radius:8px;text-align:center}
.ph .hd{display:flex;justify-content:space-between;align-items:flex-end;padding:10px 20px 8px;gap:10px}
.ph .hsub{color:var(--sub);font-size:13px;font-weight:600}
.ph .h1{font-family:var(--fh);font-weight:var(--hw);letter-spacing:var(--hls);font-size:32px;line-height:1.1;margin:0}
.ph .h2{font-family:var(--fh);font-weight:var(--hw);letter-spacing:var(--hls);font-size:24px;line-height:1.1;margin:0}
.ph .big3{font-family:var(--fh);font-weight:var(--hw);letter-spacing:var(--hls);font-size:24px;line-height:1.15}
.ph .hr{display:flex;gap:8px;align-items:center}
.ph .ibtn,.ph .av{width:38px;height:38px;border-radius:var(--pill);background:var(--card);border:var(--bw) solid var(--line);display:flex;align-items:center;justify-content:center;color:var(--ink)}
.ph .av{background:color-mix(in srgb,var(--acc) 16%,var(--card));color:var(--acc)}
.ph .pad{padding:0 16px;display:flex;flex-direction:column;gap:10px}
.ph .card{background:var(--card);border:var(--bw) solid var(--line);border-radius:var(--radius);box-shadow:var(--shadow)}
.ph .sc{display:flex;align-items:center;gap:12px;padding:12px}
.ph .nm{font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.ph .svc{display:inline-flex;align-items:center;justify-content:center;min-width:42px;height:42px;padding:0 4px;border-radius:calc(var(--radius) * .6);font:800 11.5px var(--num);letter-spacing:.02em;flex:none}
.ph .svc.big{min-width:52px;height:52px;font-size:13px}
.ph .svc.k1{background:color-mix(in srgb,var(--c1) 16%,var(--card));color:var(--c1)}
.ph .svc.k2{background:color-mix(in srgb,var(--c2) 18%,var(--card));color:color-mix(in srgb,var(--c2) 70%,var(--ink))}
.ph .svc.k3{background:color-mix(in srgb,var(--c3) 16%,var(--card));color:var(--c3)}
.ph .pl{display:inline-flex;align-items:center;gap:4px;padding:5px 10px;border-radius:var(--pill);font-size:12.5px;font-weight:700;white-space:nowrap;flex:none}
.ph .p-acc{background:color-mix(in srgb,var(--acc) 15%,var(--card));color:var(--acc)}
.ph .p-acc2{background:color-mix(in srgb,var(--acc2) 18%,var(--card));color:color-mix(in srgb,var(--acc2) 75%,var(--ink))}
.ph .p-warn{background:color-mix(in srgb,var(--warn) 16%,var(--card));color:var(--warn)}
.ph .p-ok{background:color-mix(in srgb,var(--ok) 15%,var(--card));color:var(--ok)}
.ph .p-soft{background:color-mix(in srgb,var(--sub) 13%,var(--card));color:var(--ink)}
.ph .tiles{display:grid;grid-template-columns:1fr 1fr 1.35fr;gap:8px}
.ph .tile{border-radius:var(--radius);padding:10px 12px;display:flex;flex-direction:column;gap:2px;font-size:12.5px;font-weight:600}
.ph .tile b{font-size:24px;font-weight:800;line-height:1.1;white-space:nowrap}
.ph .t-acc{background:var(--acc);color:var(--onacc)} .ph .t-acc2{background:var(--acc2);color:var(--onacc2)}
.ph .t-warn{background:color-mix(in srgb,var(--warn) 15%,var(--card));color:var(--warn);border:var(--bw) solid color-mix(in srgb,var(--warn) 30%,var(--card))}
.ph .chips{display:flex;gap:6px;overflow:hidden} .ph .chips.wrap{flex-wrap:wrap}
.ph .ch{padding:7px 13px;border-radius:var(--pill);background:var(--card);border:1px solid var(--line);font-size:13px;font-weight:600;white-space:nowrap}
.ph .ch.on{background:var(--ink);color:var(--bg);border-color:var(--ink)}
.ph .sec{font-size:12.5px;font-weight:800;color:var(--sub);text-transform:uppercase;letter-spacing:.07em;margin:6px 4px -2px}
.ph .bc{padding:14px;display:flex;flex-direction:column;gap:8px}
.ph .bnm{font-family:var(--fh);font-weight:var(--hw);letter-spacing:var(--hls);font-size:26px;line-height:1.1}
.ph .lst{overflow:hidden} .ph .lr{display:flex;align-items:center;gap:10px;padding:12px 14px;border-top:1px solid var(--line)} .ph .lr:first-child{border-top:0}
.ph .dense .dr{display:flex;align-items:center;gap:10px;padding:9px 12px 9px 0;border-top:1px solid var(--line)} .ph .dense .dr:first-child{border-top:0}
.ph .stripe{width:4px;align-self:stretch;border-radius:0 3px 3px 0}
.ph .s-acc{background:var(--acc)} .ph .s-acc2{background:var(--acc2)} .ph .s-sub{background:var(--line)} .ph .s-bad{background:var(--bad)} .ph .s-warn{background:var(--warn)} .ph .s-ok{background:var(--ok)}
.ph .mono3{font-size:11px;font-weight:800;width:34px;color:var(--sub)}
.ph .seg{display:flex;background:color-mix(in srgb,var(--sub) 14%,var(--bg));border-radius:calc(var(--radius) * .7);padding:3px;gap:3px}
.ph .seg span{flex:1;text-align:center;font-size:13px;font-weight:700;padding:8px 2px;border-radius:calc(var(--radius) * .55);color:var(--sub);white-space:nowrap}
.ph .seg span.on{background:var(--card);color:var(--ink);box-shadow:0 1px 3px rgba(0,0,0,.15)}
.ph .seg.five span{font-size:11.5px}
.ph .week{display:flex;gap:6px}
.ph .day{flex:1;display:flex;flex-direction:column;align-items:center;padding:8px 0;border-radius:var(--radius);background:var(--card);border:var(--bw) solid var(--line);font-size:12px;color:var(--sub)}
.ph .day b{font-size:18px;color:var(--ink)} .ph .day i{font-style:normal;color:var(--acc);font-size:14px;line-height:1}
.ph .day.on{background:var(--acc);border-color:var(--acc);color:var(--onacc)} .ph .day.on b,.ph .day.on i{color:var(--onacc)}
.ph .agl{padding:2px 12px} .ph .ag{display:flex;align-items:center;gap:10px;padding:9px 0;border-top:1px solid var(--line)} .ph .ag:first-child{border-top:0}
.ph .agi{width:36px;height:36px;border-radius:calc(var(--radius) * .6);display:flex;align-items:center;justify-content:center;flex:none}
.ph .a-acc{background:color-mix(in srgb,var(--acc) 15%,var(--card));color:var(--acc)}
.ph .a-acc2{background:color-mix(in srgb,var(--acc2) 18%,var(--card));color:color-mix(in srgb,var(--acc2) 75%,var(--ink))}
.ph .a-warn{background:color-mix(in srgb,var(--warn) 16%,var(--card));color:var(--warn)}
.ph .a-ok{background:color-mix(in srgb,var(--ok) 15%,var(--card));color:var(--ok)}
.ph .a-sub,.ph .a-c3{background:color-mix(in srgb,var(--sub) 14%,var(--card));color:var(--ink)}
.ph .a-bad{background:color-mix(in srgb,var(--bad) 14%,var(--card));color:var(--bad)}
.ph .field{display:flex;align-items:center;gap:10px;background:var(--card);border:1px solid var(--line);border-radius:calc(var(--radius) * .75);padding:12px 14px;min-height:48px}
.ph .field.big{font-size:22px;border-color:var(--acc);box-shadow:0 0 0 3px color-mix(in srgb,var(--acc) 20%,transparent)}
.ph .caret{width:2px;height:26px;background:var(--acc)}
.ph .lbl{font-size:13px;font-weight:700;color:var(--sub);margin:4px 4px -4px}
.ph .nav{display:flex;justify-content:space-between;align-items:center;padding:8px 18px 10px;font-size:16px;gap:10px}
.ph .nav>span{display:flex;align-items:center;gap:2px;min-width:60px} .ph .nav>span:last-child{justify-content:flex-end}
.ph .btn{background:var(--acc);color:var(--onacc);border-radius:var(--radius);padding:15px;text-align:center;font-weight:800;font-size:16px;display:flex;justify-content:center;align-items:center;gap:8px}
.ph .btn.huge{padding:22px;font-size:20px}
.ph .btn2{background:color-mix(in srgb,var(--acc) 12%,var(--card));color:var(--acc);border-radius:var(--radius);padding:13px;text-align:center;font-weight:700;font-size:15px;display:flex;justify-content:center;align-items:center;gap:6px}
.ph .btn2.badt{color:var(--bad);background:color-mix(in srgb,var(--bad) 10%,var(--card))}
.ph .tg{width:46px;height:28px;border-radius:14px;background:var(--line);position:relative;flex:none}
.ph .tg::after{content:"";position:absolute;left:2px;top:2px;width:24px;height:24px;border-radius:12px;background:#fff;box-shadow:0 1px 2px rgba(0,0,0,.25)}
.ph .tg.on{background:var(--ok)} .ph .tg.on::after{left:auto;right:2px}
.ph .kb{position:absolute;left:0;right:0;bottom:0;background:color-mix(in srgb,var(--sub) 22%,var(--bg));padding:8px 4px 40px;display:flex;flex-direction:column;gap:9px}
.ph .kr{display:flex;gap:5px;justify-content:center} .ph .kr i{font-style:normal;flex:0 0 31px;height:42px;background:var(--card);border-radius:6px;display:flex;align-items:center;justify-content:center;font-size:17px;box-shadow:0 1px 0 rgba(0,0,0,.25)}
.ph .kr i.w{flex:0 0 80px;font-size:14px} .ph .kr i.sp{flex:0 0 190px;font-size:14px}
.ph .steps{display:flex;gap:6px} .ph .st{flex:1;display:flex;align-items:center;gap:6px;font-size:12.5px;font-weight:700;color:var(--sub)}
.ph .st b{width:22px;height:22px;border-radius:11px;display:flex;align-items:center;justify-content:center;background:var(--line);color:var(--ink);font-size:12px}
.ph .st.on{color:var(--ink)} .ph .st.on b{background:var(--acc);color:var(--onacc)}
.ph .cam{position:relative;background:#15181B;border-radius:var(--radius);overflow:hidden;display:flex;align-items:center;justify-content:center}
.ph .cam.full{border-radius:0} .ph .cam.full .lbl8{top:120px}
.ph .bcw{background:#F4F1EA;padding:10px 14px 6px;border-radius:4px;transform:rotate(-3deg);box-shadow:0 8px 24px rgba(0,0,0,.5)}
.ph .lbl8{position:absolute;top:14px;left:16px;color:#cfd3d6;font-size:12px;font-weight:700}
.ph .bcd{display:flex;gap:2px;height:54px} .ph .bcd i{background:#111;display:block}
.ph .bcn{font-size:11px;color:#111;text-align:center;margin-top:3px}
.ph .frm{position:absolute;inset:22% 9%;border:3px solid var(--acc);border-radius:calc(var(--radius) * .8)}
.ph .laser{position:absolute;left:12%;right:12%;top:50%;height:2px;background:var(--acc2);box-shadow:0 0 10px var(--acc2)}
.ph .det{padding:12px} .ph .okt{color:var(--ok);font-weight:800;font-size:13px;display:flex;align-items:center;gap:4px}
.ph .fl{padding:2px 14px} .ph .fr{display:flex;align-items:center;gap:10px;padding:11px 0;border-top:1px solid var(--line)} .ph .fr:first-child{border-top:0}
.ph .fr>.sub.sm:first-child{width:92px;flex:none}
.ph .stp{padding:14px;display:flex;flex-direction:column;gap:10px}
.ph .sn{width:28px;height:28px;border-radius:var(--pill);background:var(--acc);color:var(--onacc);display:flex;align-items:center;justify-content:center;font-size:14px}
.ph .opt{display:flex;align-items:center;gap:10px;padding:8px 10px;border:1.5px solid var(--line);border-radius:calc(var(--radius) * .7)}
.ph .opt.on{border-color:var(--acc);background:color-mix(in srgb,var(--acc) 7%,var(--card))}
.ph.dk{background:#0D0F11;color:#fff}
.ph .camfull{position:absolute;inset:0 0 auto 0;height:560px;background:#15181B;color:#fff}
.ph .camfull .cam{position:absolute;inset:0}
.ph .camfull .sb{position:relative;z-index:3}
.ph .camtop{position:relative;z-index:3;display:flex;justify-content:space-between;padding:4px 18px}
.ph .cbtn{width:40px;height:40px;border-radius:20px;background:rgba(255,255,255,.18);display:flex;align-items:center;justify-content:center;color:#fff}
.ph .cbtn .ic{fill-opacity:0}
.ph .camhint{position:absolute;bottom:80px;left:0;right:0;text-align:center;color:#e8eaec;font-size:13px;z-index:3}
.ph .sheet{position:absolute;left:0;right:0;bottom:0;height:330px;background:var(--bg);color:var(--ink);border-radius:calc(var(--radius) + 12px) calc(var(--radius) + 12px) 0 0;padding:10px 18px;display:flex;flex-direction:column;gap:12px}
.ph .grab{width:40px;height:5px;border-radius:3px;background:var(--line);margin:0 auto}
.ph .sug{padding:14px;display:flex;flex-direction:column;gap:10px;border:2px solid var(--acc)}
.ph .big2{font-size:22px;font-weight:700;letter-spacing:.02em}
.ph .wide{width:100%}
.ph .note{margin:12px 16px 0;padding:10px 12px;border-radius:calc(var(--radius) * .7);background:color-mix(in srgb,var(--warn) 12%,var(--card));color:var(--ink);font-size:13px;border:1px dashed var(--warn)}
.ph .ad{margin-top:4px;border:1.5px dashed var(--sub);border-radius:8px;padding:12px;text-align:center;display:flex;flex-direction:column;color:var(--sub);font-size:12px;background:repeating-linear-gradient(45deg,transparent 0 8px,color-mix(in srgb,var(--sub) 8%,transparent) 8px 16px)}
.ph .ad b{font-size:14px;color:var(--ink)}
.ph .fb{position:absolute;left:14px;right:14px;bottom:24px;height:70px;background:color-mix(in srgb,var(--card) 92%,transparent);border:1px solid var(--line);border-radius:calc(var(--radius) + 8px);box-shadow:0 10px 30px rgba(0,0,0,.18);display:flex;align-items:center;padding:0 4px;z-index:5;backdrop-filter:blur(10px)}
.ph .fb .t{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;font-size:10.5px;font-weight:600;color:var(--sub);position:relative}
.ph .fb .t.on{color:var(--acc)} .ph .fb .t.on .ic{fill-opacity:calc(var(--icf) + .25)}
.ph .fb .plus{width:60px;height:60px;border-radius:calc(var(--radius) + 2px);background:var(--acc);color:var(--onacc);display:flex;align-items:center;justify-content:center;margin:-34px 4px 0;box-shadow:0 8px 18px color-mix(in srgb,var(--acc) 40%,transparent);flex:none}
.ph .fb .plus.flat{margin:0 4px;width:52px;height:52px;box-shadow:none}
.ph .bd{position:absolute;top:-6px;right:14px;min-width:18px;height:18px;border-radius:9px;background:var(--acc2);color:var(--onacc2);font-style:normal;font-size:11px;font-weight:800;display:flex;align-items:center;justify-content:center}
.ph .pkbar{position:absolute;left:0;right:0;bottom:0;height:86px;background:var(--card);border-top:1px solid var(--line);display:flex;padding:8px 10px 0;z-index:5}
.ph .pkbar .t{flex:1;display:flex;flex-direction:column;align-items:center;gap:2px;font-size:10.5px;color:var(--sub)} .ph .pkbar .t.on{color:var(--acc)}
.ph .capsbar{position:absolute;left:40px;right:40px;bottom:26px;height:62px;background:var(--ink);color:var(--bg);border-radius:31px;display:flex;align-items:center;justify-content:space-between;padding:0 8px;z-index:5}
.ph .ct{display:flex;align-items:center;gap:6px;padding:0 10px;height:44px;border-radius:22px;opacity:.75}
.ph .ct.on{background:var(--acc);color:var(--onacc);opacity:1;font-size:13px;font-weight:700}
.ph .cplus{width:44px;height:44px;transform:rotate(45deg);border-radius:12px;background:var(--acc2);color:var(--onacc2);display:flex;align-items:center;justify-content:center}
.ph .cplus .ic{transform:rotate(45deg)}
.ph .dim{position:absolute;inset:0;background:rgba(0,0,0,.35);z-index:4}
.ph .pop{position:absolute;left:70px;right:70px;bottom:104px;background:var(--card);border-radius:var(--radius);z-index:6;padding:6px;box-shadow:0 14px 40px rgba(0,0,0,.3)}
.ph .pi{display:flex;align-items:center;gap:10px;padding:12px;font-weight:700;color:var(--ink)} .ph .pi .ic{color:var(--acc)}
.ph .fab{position:absolute;right:20px;bottom:40px;background:var(--acc);color:var(--onacc);border-radius:var(--pill);padding:16px 22px;display:flex;gap:8px;align-items:center;font-size:17px;box-shadow:0 10px 24px color-mix(in srgb,var(--acc) 45%,transparent);z-index:5}
.ph .hi{position:absolute;left:50%;bottom:8px;width:134px;height:5px;margin-left:-67px;border-radius:3px;background:var(--ink);opacity:.85;z-index:7}
.ph.dk .hi{background:#fff}
.ph .tl{padding:4px 14px}
.ph .tli{display:flex;gap:12px;align-items:flex-start;padding:9px 0;position:relative}
.ph .tli::before{content:"";position:absolute;left:5px;top:0;bottom:0;width:2px;background:var(--line)}
.ph .tli.first::before{top:16px}
.ph .dot{width:12px;height:12px;border-radius:6px;flex:none;margin-top:4px;position:relative;z-index:1;border:2px solid var(--card)}
.ph .d-acc{background:var(--acc);box-shadow:0 0 0 3px color-mix(in srgb,var(--acc) 25%,transparent)} .ph .d-sub{background:var(--sub)}
.ph .src{font-size:11px;font-weight:700;padding:3px 7px;border-radius:var(--pill);white-space:nowrap}
.ph .sd{background:color-mix(in srgb,var(--sub) 14%,var(--card));color:var(--sub)}
.ph .su{background:color-mix(in srgb,var(--acc2) 16%,var(--card));color:color-mix(in srgb,var(--acc2) 75%,var(--ink))}
.ph .stc{padding:14px;display:flex;flex-direction:column;gap:4px}
.ph .map{height:120px;border:1.5px dashed var(--line);border-radius:var(--radius);display:flex;flex-direction:column;align-items:center;justify-content:center;color:var(--sub);font-size:14px;text-align:center;background:color-mix(in srgb,var(--sub) 6%,var(--bg))}
.ph .hero{padding:14px;display:flex;flex-direction:column;gap:4px}
.ph .srcn{display:flex;gap:6px;align-items:flex-start;font-size:12px;color:var(--sub);margin-top:6px;border-top:1px solid var(--line);padding-top:8px}
.ph .bigstat{padding:16px;display:flex;flex-direction:column;gap:6px;border:2px solid var(--acc)}
.ph .more{padding:10px 14px;border-top:1px solid var(--line);font-weight:700;font-size:14px}
.ph .pr{display:flex;gap:10px;align-items:center;padding:10px 12px;border-top:1px solid var(--line)} .ph .pr:first-child{border-top:0}
.ph .tcol{font-size:12px;color:var(--sub);width:62px;flex:none}
.ph .thumb{position:absolute;left:0;right:0;bottom:0;background:var(--card);border-top:1px solid var(--line);padding:12px 16px 36px;display:flex;flex-direction:column;gap:10px;border-radius:calc(var(--radius) + 8px) calc(var(--radius) + 8px) 0 0}
.ph .mini{padding:10px 12px}
.ph .del{color:var(--bad);text-align:center;font-weight:700;font-size:14px;padding:6px}
.ph .codec{padding:14px;display:flex;flex-direction:column;gap:6px;border:2px solid var(--acc)}
.ph .code{font-size:58px;font-weight:800;letter-spacing:.06em;text-align:center;line-height:1.05;color:var(--ink)}
.ph .digits{display:flex;gap:8px;justify-content:center;margin-top:8px}
.ph .digits i{font-style:normal;width:48px;height:66px;border-radius:calc(var(--radius) * .6);background:var(--card);border:2px solid var(--acc);display:flex;align-items:center;justify-content:center;font-size:36px;font-weight:800}
.ph .glow{margin:4px 16px 12px;background:var(--acc);color:var(--onacc);border-radius:calc(var(--radius) + 6px);padding:16px 18px;display:flex;flex-direction:column;gap:6px;font-size:14px}
.ph .gcode{font-size:88px;font-weight:900;line-height:.98;letter-spacing:.05em;text-align:center}
.ph .gs{font-size:13px;text-align:center;opacity:.9}
.ph .pc{padding:12px 14px;display:flex;flex-direction:column;gap:4px} .ph .pc .fr{padding:8px 0}
.ph .sum{background:var(--ink);color:var(--bg);border-radius:var(--radius);padding:14px 16px;display:flex;flex-direction:column}
.ph .sum b{font-size:34px;font-weight:800;line-height:1.1}
.ph .rc{padding:12px 14px;display:flex;flex-direction:column;gap:8px} .ph .rc.done{opacity:.75}
.ph .tri{display:grid;grid-template-columns:repeat(3,1fr);gap:6px}
.ph .tri>div{background:color-mix(in srgb,var(--sub) 9%,var(--card));border-radius:calc(var(--radius) * .5);padding:6px 8px;display:flex;flex-direction:column;font-size:13px}
.ph .sumline{font-size:16px;padding:4px 4px} .ph .sumline b{font-size:26px;color:var(--warn)}
.ph .stg{display:flex;gap:4px} .ph .sg{flex:1;display:flex;flex-direction:column;gap:4px;font-size:11px;color:var(--sub);font-weight:600}
.ph .sg i{height:8px;border-radius:4px;background:var(--line)} .ph .sg.on{color:var(--ink)} .ph .sg.on i{background:var(--acc)}
.ph .huge2{display:flex;flex-direction:column;align-items:center;padding:14px 0 6px} .ph .huge2 b{font-size:58px;font-weight:800;line-height:1.05;color:var(--acc)}
.ph .sumrow{display:flex;align-items:center;padding:14px} .ph .sumrow b{font-size:26px}
.ph .plus2{padding:14px;display:flex;flex-direction:column;gap:10px;border:2px solid var(--acc)}
.ph .pz{border:1.5px solid var(--line);border-radius:calc(var(--radius) * .7);padding:8px 10px;display:flex;flex-direction:column}
.ph .pz.on{border-color:var(--acc);background:color-mix(in srgb,var(--acc) 8%,var(--card))} .ph .pz b{font-size:20px}
.ph .twocol{display:grid;grid-template-columns:1fr 1fr;gap:10px;padding:12px 14px}
.ph .offer{margin-top:8px;background:var(--acc);color:var(--onacc);border-radius:calc(var(--radius) + 6px);padding:18px;display:flex;flex-direction:column;gap:10px}
.ph .offer .opt{border-color:color-mix(in srgb,var(--onacc) 40%,transparent);color:var(--onacc)} .ph .offer .opt.on{background:color-mix(in srgb,var(--onacc) 18%,transparent);border-color:var(--onacc)}
.ph .btn.inv{background:var(--onacc);color:var(--acc)}
.ph .dsb{padding:14px;display:flex;flex-direction:column;gap:2px;border:2px solid var(--ok)}
.ph .dsr{display:flex;justify-content:space-between;gap:10px;font-size:13px;padding:7px 0;border-top:1px solid var(--line)}
.ph .grid{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:6px}
.ph .gt{background:var(--card);border:var(--bw) solid var(--line);border-radius:var(--radius);padding:14px;display:flex;flex-direction:column;gap:6px;min-height:118px;box-shadow:var(--shadow)}
.ph .logo{border-radius:calc(var(--radius) * 1.4);background:var(--acc);color:var(--onacc);display:flex;align-items:center;justify-content:center;position:relative;margin:30px auto 6px}
.ph .logo i{position:absolute;width:10px;height:10px;border-radius:5px;background:var(--acc2);border:2px solid var(--onacc)}
.ph .logo .w1{left:-6px;bottom:14px}.ph .logo .w2{right:-5px;top:12px}.ph .logo .w3{right:16px;bottom:-5px}
.ph .wel{gap:14px}
.ph .prm{display:flex;gap:12px;align-items:flex-start}
.ph .trust{display:flex;gap:8px;align-items:flex-start;font-size:13px;padding:10px 12px;border-radius:calc(var(--radius) * .7);background:color-mix(in srgb,var(--ok) 12%,var(--card));color:var(--ink)}
.ph .trust .ic{color:var(--ok)}
.ph .route{width:100%;height:auto;margin:20px 0 10px}
.ph .cards3{display:grid;grid-template-columns:repeat(3,1fr);gap:8px}
.ph .c3{padding:12px 10px;display:flex;flex-direction:column;gap:4px;font-size:13px}
.ph .wel4{height:740px;padding-top:40px}
.ph .mega{font-family:var(--fh);font-weight:var(--hw);letter-spacing:var(--hls);font-size:84px;line-height:1;margin:0;color:var(--acc)}
.ph .nl{margin:10px 0 0;padding:0;list-style:none;counter-reset:n;display:flex;flex-direction:column;gap:14px}
.ph .nl li{counter-increment:n;display:flex;gap:12px;align-items:center;font-size:18px}
.ph .nl li::before{content:counter(n);width:36px;height:36px;border-radius:var(--pill);background:var(--acc);color:var(--onacc);display:flex;align-items:center;justify-content:center;font-weight:800;flex:none;font-family:var(--num)}
.ph .stack{position:relative;margin:30px 0 20px;display:flex;flex-direction:column;gap:10px}
.ph .tilt{transform:rotate(-2deg) translateX(8px)} .ph .tilt2{transform:rotate(1.5deg) translateX(-6px)}
.ph .ill{height:170px;display:flex;align-items:center;justify-content:center;color:var(--acc);background:color-mix(in srgb,var(--acc) 10%,var(--bg));border-radius:var(--radius);margin:6px 0 4px}
.ph .prem{padding:14px;display:flex;flex-direction:column;gap:8px}
"""


# --------------------------------------------------------------------------------------------------------------------
# Seite zusammensetzen
# --------------------------------------------------------------------------------------------------------------------
def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace('"', "&quot;")


def design_cards():
    out = []
    for d in DESIGNS:
        s = d["style"]
        badge = '<span class="bx e">Empfehlung</span>' if d["empf"] else ""
        ew = f'<p class="ew"><b>Warum Empfehlung:</b> {d["empf_why"]}</p>' if d["empf"] else ""
        sw = "".join(f'<i style="background:var(--{k})"></i>' for k in ["bg", "card", "acc", "acc2", "warn", "ok", "ink"])
        out.append(
            f'<button class="gd" type="button" data-gd="{d["id"]}" aria-pressed="false">'
            f'<div class="gp" data-gp="{d["id"]}"><div class="gpt">{d["name"]}</div><div class="sw">{sw}</div>'
            f'<div class="gr"><span class="gb">Speichern</span><span class="gc">{ic("box", 16)}<span class="gn">483 921</span></span></div></div>'
            f'<div class="t"><b>{d["name"]}</b>{badge}</div><div class="art">{d["art"]} · Schrift: {s["stil"]} · Ecken {s["radius"]} px · '
            f'Symbole: {s["symbol"]}</div><p>{d["why"]}</p>{ew}<span class="sel">Ausgewählt</span></button>')
    return "".join(out)


def screens_html():
    out = []
    for sc in SCREENS:
        cards = []
        for i, var in enumerate(sc["vars"]):
            fn, name, txt = var[0], var[1], var[2]
            ewhy = var[3] if len(var) > 3 else None
            if i == 0:
                badges = '<span class="bx m">Marktführer · Nachzeichnung</span>'
                cls = "v is-m"
                body = f'<p>{txt}</p><p><b>{PK}.</b> Aufbau aus LEITBILD.md, teils vermutet; keine fremden Logos.</p>'
            else:
                is_e = (i == sc["empf"])
                badges = f'<span class="bx n">Variante {i + 1}</span>' + ('<span class="bx e">Empfehlung</span>' if is_e else "")
                cls = "v is-e" if is_e else "v"
                body = f'<p><b>Anders als pkge:</b> {txt}</p>'
                if is_e:
                    body += f'<p class="ew"><b>Warum Empfehlung:</b> {ewhy}</p>'
            cards.append(f'<article class="{cls}"><div class="vt">{badges}</div><h4>{name}</h4>{body}{fn()}</article>')
        out.append(f'<section id="s-{sc["id"]}"><div class="scr-h"><h2>{sc["nr"]} · {sc["name"]}</h2>'
                   f'<span class="hint">5 Varianten, waagerecht wischen</span></div><div class="vrow">{"".join(cards)}</div></section>')
    return "".join(out)


def build():
    data = {d["id"]: {"light": css_vars(d, "light"), "dark": css_vars(d, "dark")} for d in DESIGNS}
    init = (f'.ph,.gp{{{css_vars(EMPF, "light")}}}'
            f'@media (prefers-color-scheme:dark){{.ph,.gp{{{css_vars(EMPF, "dark")}}}}}')
    js = """
(function(){
var GD=%s, cur='%s', mode='system', mq=window.matchMedia('(prefers-color-scheme: dark)');
try{var s=localStorage.getItem('pl-gd'); if(s&&GD[s])cur=s; var m=localStorage.getItem('pl-mode'); if(m)mode=m;}catch(e){}
function dark(){return mode==='dark'||(mode==='system'&&mq.matches);}
function apply(){
  var k=dark()?'dark':'light', css='.ph{'+GD[cur][k]+'}';
  Object.keys(GD).forEach(function(id){css+='.gp[data-gp="'+id+'"]{'+GD[id][k]+'}';});
  document.getElementById('phvars').textContent=css;
  document.querySelectorAll('.gd').forEach(function(b){b.setAttribute('aria-pressed',b.dataset.gd===cur?'true':'false');});
  document.querySelectorAll('[data-mode]').forEach(function(b){b.setAttribute('aria-pressed',b.dataset.mode===mode?'true':'false');});
  document.documentElement.setAttribute('data-gd',cur);
}
document.querySelectorAll('.gd').forEach(function(b){b.addEventListener('click',function(){cur=b.dataset.gd;try{localStorage.setItem('pl-gd',cur);}catch(e){}apply();});});
document.querySelectorAll('[data-mode]').forEach(function(b){b.addEventListener('click',function(){mode=b.dataset.mode;try{localStorage.setItem('pl-mode',mode);}catch(e){}apply();});});
if(mq.addEventListener)mq.addEventListener('change',apply);
apply();
})();
""" % (json.dumps(data, ensure_ascii=False), EMPF["id"])

    html = f"""<!doctype html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Paketlotse Entwürfe</title>
<style>{PAGE_CSS}{PH_CSS}</style>
<style id="phvars">{init}</style>
</head><body><div class="wrap">
<h1>Paketlotse – Entwürfe</h1>
<p class="lead">Erst ein Grunddesign wählen (Farben, Schrift, Ecken, Symbole), dann je Bildschirm eine Variante. Ein Klick auf ein
Grunddesign färbt sofort alle Handy-Ansichten unten um, auch die des Marktführers. Alle Namen, Nummern und Beträge sind erfunden.</p>
<p class="marks"><span class="bx e">Empfehlung</span> ist unser Vorschlag, <span class="bx m">Marktführer · Nachzeichnung</span> zeigt zum
Vergleich, wie pkge es macht (wird nie gebaut), <span class="bx n">Variante</span> sind eigene Vorschläge; Paketdienste erscheinen nur als
neutrale Kürzel wie „DHL“ in den Farben des Grunddesigns, nie mit Logo oder Firmenfarbe.</p>

<section id="grunddesign"><h2>Grunddesign wählen</h2>
<div class="toolbar"><span>Handys zeigen:</span><button type="button" data-mode="system" aria-pressed="true">wie mein Gerät</button>
<button type="button" data-mode="light" aria-pressed="false">hell</button><button type="button" data-mode="dark" aria-pressed="false">dunkel</button></div>
<div class="gds">{design_cards()}</div></section>

{screens_html()}

<footer>Grundsätze in allen Varianten: keine Werbung, keine Live-Ortung, Termine heißen „erwartet“ und stammen vom Paketdienst oder von dir,
kein Konto. Preise nach SOLL.md Abschnitt 9 (Vorschlag). Erzeugt von <code>gen_auswahl.py</code>, Stand 14.12.2026.</footer>
</div>
<script>{js}</script>
</body></html>"""
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(html)
    print(f"{OUT}: {len(html.encode('utf-8')) / 1024:.0f} KB")


if __name__ == "__main__":
    build()
