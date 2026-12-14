# Erzeugt stil.json und bildschirme.json (Entwurfsstand v3, neuer Projektstandard "leicht").
# Aufruf: python3 bauen.py  – danach python3 render.py
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))

STIL = {
    "name": "Zyklusbuch hell (v3)",
    "text": "Weiß und kühles Hellgrau, feine Karten, eine Akzentfarbe Koralle, Systemschrift, Zahlen gerundet und leicht.",
    "vars": {
        "--bg": "#F6F7F9", "--surface": "#FFFFFF", "--fg": "#111114", "--mute": "#6B7280",
        "--line": "#ECEDF0", "--ac": "#F2655A", "--ac-tint": "#FDEDEB", "--on-ac": "#FFFFFF",
        "--shadow": "0 4px 16px rgba(0,0,0,.05)", "--radius": "20px",
        "--font": "-apple-system, \"SF Pro Text\", \"SF Pro Display\", Inter, system-ui, sans-serif",
        "--font-num": "ui-rounded, \"SF Pro Rounded\", -apple-system, \"SF Pro Display\", Inter, system-ui, sans-serif",
    },
    "dark": {
        "--bg": "#0B0B0F", "--surface": "#16171C", "--fg": "#F4F4F6", "--mute": "#9298A3",
        "--line": "#26272E", "--ac": "#F2655A", "--ac-tint": "#3A2120", "--on-ac": "#FFFFFF",
        "--shadow": "0 0 0 1px #1F2026",
    },
}

I = {
    "drop": '<path d="M12 3.5c3.3 4.1 5.6 7.2 5.6 10.1a5.6 5.6 0 0 1-11.2 0c0-2.9 2.3-6 5.6-10.1z"/>',
    "cal": '<rect x="3.5" y="5" width="17" height="15.5" rx="3.5"/><path d="M3.5 10h17M8 3v4M16 3v4"/>',
    "plus": '<path d="M12 6.5v11M6.5 12h11"/>',
    "bars": '<path d="M5.5 19.5v-7M10 19.5V6M14.5 19.5v-9M19 19.5v-5"/>',
    "me": '<circle cx="12" cy="8.5" r="3.8"/><path d="M4.8 20.2c1.3-3.5 4-5.3 7.2-5.3s5.9 1.8 7.2 5.3"/>',
    "r": '<path d="M9.5 6l6 6-6 6"/>', "l": '<path d="M14.5 6l-6 6 6 6"/>', "d": '<path d="M6 9.5l6 6 6-6"/>',
    "doc": '<path d="M7 3.5h6.5l4.5 4.5v12.5H7z"/><path d="M13.5 3.5V8H18M9.8 13h5.4M9.8 16.5h5.4"/>',
    "lock": '<rect x="5" y="10.5" width="14" height="10" rx="3"/><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"/>',
    "bell": '<path d="M6.5 16.5V11a5.5 5.5 0 0 1 11 0v5.5l1.5 1.5H5z"/><path d="M10 20.5h4"/>',
    "globe": '<circle cx="12" cy="12" r="8.5"/><path d="M3.5 12h17M12 3.5c2.5 2.6 3.6 5.4 3.6 8.5s-1.1 5.9-3.6 8.5c-2.5-2.6-3.6-5.4-3.6-8.5S9.5 6.1 12 3.5z"/>',
    "target": '<circle cx="12" cy="12" r="8.5"/><circle cx="12" cy="12" r="4"/>',
    "sync": '<path d="M4.5 12a7.5 7.5 0 0 1 12.8-5.3L19.5 9M19.5 4.5V9H15M19.5 12a7.5 7.5 0 0 1-12.8 5.3L4.5 15M4.5 19.5V15H9"/>',
    "trash": '<path d="M4.5 7h15M9.5 7V4.5h5V7M6.5 7l1 13h9l1-13"/>',
    "check": '<path d="M5.5 12.5l4 4 9-9"/>',
    "x": '<path d="M7 7l10 10M17 7L7 17"/>',
    "therm": '<path d="M10 14.5V5a2 2 0 0 1 4 0v9.5a4 4 0 1 1-4 0z"/><path d="M12 9v7"/>',
    "spark": '<path d="M12 4.5l6.5 7.5-6.5 7.5-6.5-7.5z"/>',
}


def ic(n, s=22, st=""):
    return '<svg class=i width=%d height=%d viewBox="0 0 24 24"%s>%s</svg>' % (s, s, ' style="%s"' % st if st else "", I[n])


BASE = ("*{box-sizing:border-box;margin:0;padding:0}"
        ".s{position:relative;width:390px;height:844px;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.4 var(--font);letter-spacing:-.01em;-webkit-font-smoothing:antialiased}"
        ".sb{height:50px;display:flex;justify-content:space-between;align-items:center;padding:8px 26px 0 40px;font-weight:600;font-size:16px}"
        ".i{fill:none;stroke:currentColor;stroke-width:1.6;stroke-linecap:round;stroke-linejoin:round;flex:none}"
        ".m{color:var(--mute)}.n{font-family:var(--font-num)}"
        ".c{background:var(--surface);border-radius:var(--radius);box-shadow:var(--shadow)}"
        ".h1{font-size:32px;font-weight:600;letter-spacing:-.025em;line-height:1.1}"
        ".row{display:flex;align-items:center;gap:12px}"
        ".tb{position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--surface);border-top:1px solid var(--line);display:flex;padding:7px 4px 0}"
        ".tb>div{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;font-size:10px;font-weight:500;color:var(--mute)}"
        ".tb svg{width:26px;height:26px}.tb .on{color:var(--fg)}.tb .pl svg{width:32px;height:32px;margin:-3px 0;border-radius:16px;background:var(--fg);color:var(--bg);padding:6px}"
        ".hi{position:absolute;bottom:8px;left:128px;width:134px;height:5px;border-radius:3px;background:var(--fg)}"
        ".btn{display:flex;align-items:center;justify-content:center;gap:8px;height:54px;border-radius:27px;background:var(--fg);color:var(--bg);font-weight:600;font-size:17px}")

SB = ('<div class=sb><span>9:41</span><svg width=68 height=12 viewBox="0 0 68 12" style="fill:currentColor">'
      '<rect x=0 y=8 width=3 height=4 rx=1 /><rect x=5 y=5.5 width=3 height=6.5 rx=1 /><rect x=10 y=3 width=3 height=9 rx=1 />'
      '<rect x=15 y=0 width=3 height=12 rx=1 /><path d="M30 3.2a10 10 0 0 1 13 0l-1.4 1.5a8 8 0 0 0-10.2 0zM32.6 6a6 6 0 0 1 7.8 0L39 7.5a4 4 0 0 0-5 0zM36.5 11.5l-1.8-1.9a2.6 2.6 0 0 1 3.6 0z"/>'
      '<rect x=46.5 y=.5 width=19 height=11 rx=3.2 style="fill:none;stroke:currentColor;opacity:.4"/><rect x=48.5 y=2.5 width=15 height=7 rx=1.6 /><rect x=66.5 y=4 width=1.5 height=4 rx=.7 style="opacity:.4"/></svg></div>')


def tabbar(on):
    items = [("drop", "Heute"), ("cal", "Kalender"), ("plus", "Eintragen"), ("bars", "Verlauf"), ("me", "Ich")]
    h = ""
    for n, t in items:
        cls = "pl" if n == "plus" else ("on" if t == on else "")
        h += '<div class="%s"><svg class=i viewBox="0 0 24 24">%s</svg><span>%s</span></div>' % (cls, I[n], t)
    return '<div class=tb>%s</div><div class=hi></div>' % h


def page(css, body):
    return "<style>%s%s</style><div class=s>%s</div>" % (BASE, css, body)


HATCH = "repeating-linear-gradient(-45deg,var(--ac) 0 1.3px,transparent 1.3px 4.2px)"
# gemeinsame Bausteine für Band-Symbole (gemessen = gefüllt, erwartet = schraffiert, fruchtbar = feine Linie, Eisprung = Raute)
SYM = (".pf{background:var(--ac);border-radius:6px}"
       ".pp{background:" + HATCH + ";border:1.2px solid var(--ac);border-radius:6px}"
       ".fl{height:2px;background:var(--ac);border-radius:1px}"
       ".dm{width:9px;height:9px;transform:rotate(45deg);border:1.6px solid var(--ac);background:var(--surface)}"
       ".lg{display:flex;flex-wrap:wrap;gap:6px 16px;font-size:12px;color:var(--mute)}.lg span{display:flex;align-items:center;gap:6px}")


# ---------------------------------------------------------------- Heute
def ribbon(W=318, days=34):
    dw = W / days
    x = lambda d: (d - 1) * dw
    t = x(24) + dw / 2
    return ('<div style="position:relative;height:78px;margin-top:28px">'
            '<div style="position:absolute;left:%.0fpx;top:0;font-size:12px;font-weight:600;transform:translateX(-50%%)">heute</div>'
            '<div style="position:absolute;left:0;right:0;top:32px;height:2px;background:var(--line)"></div>'
            '<div class=pf style="position:absolute;left:0;width:%.0fpx;top:27px;height:12px"></div>'
            '<div class=fl style="position:absolute;left:%.0fpx;width:%.0fpx;top:32px"></div>'
            '<div class=dm style="position:absolute;left:%.0fpx;top:28.5px"></div>'
            '<div class=pp style="position:absolute;left:%.0fpx;width:%.0fpx;top:27px;height:12px"></div>'
            '<div style="position:absolute;left:%.1fpx;top:20px;width:1.5px;height:26px;background:var(--fg);border-radius:1px"></div>'
            '<div class=m style="position:absolute;left:0;right:0;top:54px;font-size:12px">'
            '<span style="position:absolute;left:0">21. Nov</span>'
            '<span style="position:absolute;left:%.0fpx;transform:translateX(-50%%);color:var(--ac)">fruchtbar (geschätzt)</span>'
            '<span style="position:absolute;left:%.0fpx;transform:translateX(-50%%)">14. Dez</span>'
            '<span style="position:absolute;right:0">ca. 18. Dez</span></div></div>') % (
        t, 5 * dw - 2, x(12), 6 * dw, x(16) + dw / 2 - 4.5, x(28), W - x(28), t - .75, x(15), t)


def heute_a():
    css = SYM + ".tag{padding:6px 12px;border-radius:16px;background:var(--ac-tint);color:var(--ac);font-size:13px;font-weight:600}.e{padding:14px 0;border-top:1px solid var(--line)}"
    body = SB + (
        '<div style="padding:12px 24px 0;display:flex;justify-content:space-between;align-items:flex-end">'
        '<div><div class=m>Montag, 14. Dezember</div><div class=h1 style="margin-top:2px">Heute</div></div><div class=tag>Zyklustag 24</div></div>'
        '<div class=c style="margin:20px 16px 0;padding:22px 20px 18px">'
        '<div style="font-size:17px;font-weight:500">Periode voraussichtlich</div>'
        '<div style="display:flex;align-items:baseline;gap:8px;margin-top:4px;font-size:26px;font-weight:400"><span>in</span>'
        '<span class=n style="font-size:56px;font-weight:300;line-height:1;letter-spacing:-.02em">4</span><span>Tagen</span></div>'
        '<div style="font-size:17px;font-weight:500;margin-top:10px">Beginn etwa 18.–20. Dez.</div>'
        '<div class=m style="font-size:13px;margin-top:4px">Geschätzt aus deinen letzten 6 Zyklen (27–30 Tage). Nicht zur Verhütung.</div>'
        + ribbon() +
        '<div class=lg style="margin-top:14px"><span><i class=pf style="width:16px;height:8px"></i>Periode</span>'
        '<span><i class=pp style="width:16px;height:8px"></i>erwartet</span><span><i class=dm style="width:8px;height:8px"></i>Eisprung (geschätzt)</span></div></div>'
        '<div class=c style="margin:16px 16px 0;padding:16px 20px 2px">'
        '<div style="display:flex;justify-content:space-between;align-items:baseline;margin-bottom:12px"><b style="font-size:17px;font-weight:600">Letzte Einträge</b><span style="font-size:15px;color:var(--ac);font-weight:500">Alle</span></div>'
        '<div class="row e"><span style="width:96px">Heute</span><span class=m style="flex:1">Kopfschmerz, gereizt +4</span>' + ic("r", 18, "color:var(--mute)") + '</div>'
        '<div class="row e"><span style="width:96px">So, 13. Dez</span><span class=m style="flex:1">Brustspannen · 36,61 °C</span>' + ic("r", 18, "color:var(--mute)") + '</div></div>'
        '<div class=btn style="position:absolute;left:24px;right:24px;bottom:104px">' + ic("drop", 20) + 'Periode hat heute begonnen</div>'
        + tabbar("Heute"))
    return page(css, body)


def heute_b():
    css = (".wk{display:flex;justify-content:space-between;padding:0 16px;margin-top:18px}"
           ".wk div{width:46px;height:64px;border-radius:16px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;font-size:12px;color:var(--mute)}"
           ".wk b{font:500 17px var(--font-num);color:var(--fg)}.wk .t{background:var(--surface);box-shadow:var(--shadow)}"
           ".wk i{width:5px;height:5px;border-radius:3px;border:1.2px solid var(--ac)}.wk i.f{background:var(--ac)}"
           ".pb{display:flex;align-items:flex-end;gap:10px;height:90px;margin-top:16px}.pb div{flex:1;display:flex;flex-direction:column;align-items:center;gap:8px;font-size:12px;color:var(--mute)}"
           ".pb i{display:block;width:28px;border-radius:8px;background:var(--ac-tint)}.pb .x i{background:var(--ac)}.pb em{font-style:normal;font-size:11px}"
           ".st{flex:1;padding:16px 18px}")
    wk = ""
    for d, n, mark in [("Mo", 14, "t"), ("Di", 15, ""), ("Mi", 16, ""), ("Do", 17, ""), ("Fr", 18, "e"), ("Sa", 19, "e"), ("So", 20, "e")]:
        wk += '<div class="%s">%s<b>%d</b>%s</div>' % ("t" if mark == "t" else "", d, n, "<i></i>" if mark == "e" else '<i style="border:0"></i>')
    pb = ""
    for d, k, x in [("17.", 0, ""), ("18.", 2, "x"), ("19.", 2, "x"), ("20.", 1, ""), ("21.", 1, "")]:
        pb += '<div class="%s"><em>%s</em><i style="height:%dpx"></i>%s</div>' % (x, "%d×" % k if k else "–", max(4, k * 28), d)
    body = SB + (
        '<div style="padding:12px 24px 0"><div class=m>Montag, 14. Dezember</div><div class=h1 style="margin-top:2px">Zyklustag 24</div></div>'
        '<div class=wk>' + wk + '</div>'
        '<div class=c style="margin:20px 16px 0;padding:24px 22px 20px">'
        '<div class=m style="font-size:15px">Periode voraussichtlich in</div>'
        '<div style="display:flex;align-items:baseline;gap:8px;margin-top:2px"><span class=n style="font-size:56px;font-weight:300;line-height:1.05">4</span><span style="font-size:24px">Tagen</span></div>'
        '<div style="font-size:15px;margin-top:6px">Beginn etwa 18.–21. Dez., am ehesten am 18. oder 19.</div>'
        '<div class=pb>' + pb + '</div>'
        '<div class=m style="font-size:13px;margin-top:14px">So oft begann die Periode an diesem Tag, gemessen an deinen letzten 6 Zyklen.</div></div>'
        '<div style="display:flex;gap:12px;margin:12px 16px 0">'
        '<div class="c st"><div class=m style="font-size:13px">Fruchtbare Tage</div><div style="font-size:17px;font-weight:500;margin-top:4px">vorbei</div><div class=m style="font-size:12px;margin-top:2px">geschätzt 2.–7. Dez.</div></div>'
        '<div class="c st"><div class=m style="font-size:13px">Heute eingetragen</div><div style="font-size:17px;font-weight:500;margin-top:4px">6 Angaben</div><div class=m style="font-size:12px;margin-top:2px">Kopfschmerz, gereizt …</div></div></div>'
        '<div class=btn style="position:absolute;left:24px;right:24px;bottom:104px">' + ic("drop", 20) + 'Periode hat heute begonnen</div>'
        + tabbar("Heute"))
    return page(css, body)


# ---------------------------------------------------------------- Eintragen
def chips(items, on=(), eq=False):
    return '<div class="cs%s">' % (" eq" if eq else "") + "".join('<span class="ch%s">%s</span>' % (" on" if t in on else "", t) for t in items) + '</div>'


ECSS = (".s{background:var(--surface)}.cs{display:flex;flex-wrap:wrap;gap:8px;margin-top:10px}"
        ".ch{display:inline-flex;align-items:center;height:44px;padding:0 12px;border-radius:22px;border:1px solid var(--line);font-size:15px}"
        ".ch.on{background:var(--ac-tint);border-color:var(--ac);font-weight:600}.eq{gap:6px}.eq .ch{flex:1;justify-content:center;padding:0}"
        ".g{padding:0 20px;margin-top:18px}.gl{display:flex;justify-content:space-between;align-items:baseline;font-size:17px;font-weight:600}.gl span{font-size:13px;font-weight:400;color:var(--mute)}"
        ".nav{width:36px;height:36px;border-radius:18px;background:var(--bg);display:flex;align-items:center;justify-content:center}"
        ".foot{position:absolute;left:0;right:0;bottom:0;height:120px;padding:20px 24px 0;background:linear-gradient(to bottom,transparent,var(--surface) 30%)}")


def sheet_head():
    return (SB + '<div style="width:36px;height:5px;border-radius:3px;background:var(--line);margin:2px auto 0"></div>'
            '<div class=row style="padding:14px 20px 0;justify-content:space-between">'
            '<div class=nav>' + ic("l", 18) + '</div><div style="text-align:center"><div style="font-size:17px;font-weight:600">Montag, 14. Dezember</div>'
            '<div class=m style="font-size:13px">Zyklustag 24</div></div><div class=nav>' + ic("r", 18) + '</div></div>')


def eintragen_a():
    body = sheet_head() + (
        '<div class=m style="font-size:13px;text-align:center;margin-top:12px">Nichts gewählt heißt: nicht erfasst.</div>'
        '<div class=g style="margin-top:10px"><div class=gl>Blutung<span>eine Angabe</span></div>' + chips(["keine", "Schmier", "leicht", "mittel", "stark"], ["keine"], True) + '</div>'
        '<div class=g><div class=gl>Schmerzen<span>mehrere möglich</span></div>' + chips(["keine", "Bauch", "Kopf", "Rücken", "Brust"], ["Kopf"], True) + '</div>'
        '<div class=g><div class=gl>Stimmung</div>' + chips(["ruhig", "gereizt", "traurig", "ängstlich"], ["gereizt"]) + '</div>'
        '<div class=g><div class=gl>Ausfluss<span>„trocken“ heißt keiner</span></div>' + chips(["trocken", "cremig", "wässrig", "spinnbar"], ["cremig"]) + '</div>'
        '<div style="margin:20px 16px 0;padding:14px 16px;border-radius:var(--radius);background:var(--bg)">'
        '<div class=gl style="font-size:15px">Kinderwunsch</div><div class=m style="font-size:13px">Sichtbar, weil dein Ziel „schwanger werden“ ist.</div>'
        '<div class=row style="margin-top:12px;justify-content:space-between"><span class=row style="gap:8px">' + ic("therm", 20) + 'Temperatur beim Aufwachen</span>'
        '<span><b class=n style="font-size:22px;font-weight:500">36,58</b> <span class=m>°C</span></span></div>'
        '<div class=row style="margin-top:12px;justify-content:space-between"><span>LH-Test<br><span class=m style="font-size:13px">Eisprung-Test</span></span>'
        '<span class=row style="gap:6px"><span class=ch style="height:36px;padding:0 12px;background:var(--surface)">positiv</span><span class="ch on" style="height:36px;padding:0 12px">negativ</span></span></div></div>'
        '<div class=foot><div class=btn style="background:var(--ac);color:var(--on-ac)">' + ic("check", 20) + 'Speichern · 6 Angaben</div></div><div class=hi></div>')
    return page(ECSS, body)


def eintragen_b():
    css = ECSS + (".bl{display:flex;justify-content:space-between;margin-top:14px}"
                  ".bl div{width:62px;display:flex;flex-direction:column;align-items:center;gap:6px;font-size:13px;color:var(--mute)}"
                  ".bl i{width:56px;height:56px;border-radius:28px;border:1px solid var(--line);display:flex;align-items:center;justify-content:center;color:var(--ac)}"
                  ".bl .on i{background:var(--ac-tint);border-color:var(--ac)}.bl .on{color:var(--fg);font-weight:600}"
                  ".tl{display:grid;grid-template-columns:1fr 1fr;gap:10px;padding:0 16px;margin-top:12px}"
                  ".tl div{height:76px;border-radius:18px;background:var(--bg);padding:14px 16px;display:flex;flex-direction:column;justify-content:space-between}"
                  ".tl span{font-size:13px;color:var(--mute)}.tl b{font-weight:500;font-size:16px}.tl .on{background:var(--ac-tint)}")
    drops = ""
    for k, t in enumerate(["keine", "Schmier", "leicht", "mittel", "stark"]):
        inner = ic("x", 20, "color:var(--mute)") if k == 0 else "".join(ic("drop", 13, "fill:currentColor" if k > 1 else "") for _ in range(max(1, k - 1)))
        drops += '<div class="%s"><i>%s</i>%s</div>' % ("on" if k == 0 else "", inner, t)
    tiles = [("Schmerzen", "Kopf", 1), ("Stimmung", "gereizt", 1), ("Ausfluss", "cremig", 1), ("Schlaf", "nicht erfasst", 0),
             ("Temperatur", "36,58 °C", 1), ("LH-Test", "negativ", 1)]
    tl = "".join('<div class="%s"><span>%s</span><b%s>%s</b></div>' % ("on" if o else "", a, "" if o else ' class=m style="font-weight:400"', b) for a, b, o in tiles)
    body = sheet_head() + (
        '<div class=g style="margin-top:28px"><div class=gl>Blutung</div><div class=bl>' + drops + '</div></div>'
        '<div class=g style="margin-top:30px"><div class=gl>Weitere Angaben<span>tippen zum Ändern</span></div></div>'
        '<div class=tl>' + tl + '</div>'
        '<div class=m style="font-size:13px;padding:14px 24px 0">Temperatur und LH-Test erscheinen nur beim Ziel „schwanger werden“. Leere Felder gelten als nicht erfasst, nicht als „nein“.</div>'
        '<div class=foot><div class=btn>Speichern · 6 Angaben</div></div><div class=hi></div>')
    return page(css, body)


# ---------------------------------------------------------------- Kalender
def kalender_a():
    cw = 358 / 7
    css = SYM + (".wd{display:grid;grid-template-columns:repeat(7,1fr);padding:0 16px;margin-top:20px;font-size:12px;color:var(--mute);text-align:center}"
                 ".wr{position:relative;height:50px;margin:0 16px;display:grid;grid-template-columns:repeat(7,1fr);justify-items:center}.wr>i{position:absolute}.wr b{position:relative;margin-top:2px;width:34px;height:34px;border-radius:17px;display:flex;align-items:center;justify-content:center;font:400 17px var(--font-num)}"
                 ".o{color:var(--mute);opacity:.6}.t{background:var(--fg);color:var(--bg);font-weight:600}"
                 ".e:after{content:'';position:absolute;top:34px;left:15px;width:4px;height:4px;border-radius:2px;background:var(--mute)}.wr .dm{top:38px}.wr .fl{top:42px}.wr .pp{top:38px;height:10px}"
                 ".nav{width:36px;height:36px;border-radius:18px;background:var(--surface);box-shadow:var(--shadow);display:flex;align-items:center;justify-content:center}"
                 ".wk{display:flex;justify-content:space-between;align-items:center;padding:11px 0;border-top:1px solid var(--line)}.wk>span{display:flex;align-items:center;gap:10px}")
    weeks = [[30, 1, 2, 3, 4, 5, 6], [7, 8, 9, 10, 11, 12, 13], [14, 15, 16, 17, 18, 19, 20], [21, 22, 23, 24, 25, 26, 27], [28, 29, 30, 31, 1, 2, 3]]
    dots = {2, 8, 12, 13}
    bands = {0: [("fl", 2, 6), ("dm", 5)], 1: [("fl", 0, 0)], 2: [("pp", 4, 6)], 3: [("pp", 0, 1)], 4: [("fl", 2, 6), ("dm", 6)]}
    h = ""
    for r, wk in enumerate(weeks):
        cells = ""
        for c, d in enumerate(wk):
            out = (r == 0 and c == 0) or (r == 4 and c > 3)
            cls = "o" if out else ("t" if d == 14 else ("e" if d in dots else ""))
            cells += ('<b class=%s>%d</b>' % (cls, d)) if cls else '<b>%d</b>' % d
        for b in bands.get(r, []):
            if b[0] == "dm":
                cells += '<i class=dm style="left:%dpx"></i>' % (b[1] * cw + cw / 2 - 4.5)
            else:
                pad = 6 if b[0] == "fl" else 4
                cells += '<i class=%s style="left:%dpx;width:%dpx"></i>' % (b[0], b[1] * cw + pad, (b[2] - b[1] + 1) * cw - 2 * pad)
        h += '<div class=wr>' + cells + '</div>'
    body = SB + (
        '<div class=row style="padding:12px 20px 0 24px;justify-content:space-between"><div class=h1>Dezember <span class=m style="font-weight:400">2026</span></div>'
        '<div class=row style="gap:8px"><div class=nav>' + ic("l", 18) + '</div><div class=nav>' + ic("r", 18) + '</div></div></div>'
        '<div class=wd>' + "".join("<span>%s</span>" % d for d in ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]) + '</div>'
        '<div style="margin-top:6px;font-weight:400">' + h + '</div>'
        '<div class=lg style="padding:6px 24px 0"><span><i class=pf style="width:16px;height:8px"></i>Periode</span><span><i class=pp style="width:16px;height:8px"></i>erwartet</span>'
        '<span><i class=fl style="width:16px"></i>fruchtbar (geschätzt)</span><span><i class=dm style="width:8px;height:8px"></i>Eisprung (geschätzt)</span>'
        '<span><i style="width:4px;height:4px;border-radius:2px;background:var(--mute)"></i>Eintrag</span></div>'
        '<div class=c style="margin:16px 16px 0;padding:16px 20px">'
        '<div class=row style="justify-content:space-between"><b style="font-size:17px;font-weight:600">Montag, 14. Dezember</b><span class=m style="font-size:13px">Zyklustag 24</span></div>'
        '<div class=m style="margin-top:4px">Kopfschmerz · gereizt · 36,58 °C · LH negativ</div>'
        '<div class=row style="gap:4px;margin-top:10px;color:var(--ac);font-weight:600">Eintrag bearbeiten' + ic("r", 16) + '</div></div>'
        '<div style="margin:18px 24px 0"><div class=row style="justify-content:space-between;margin-bottom:6px"><b style="font-weight:600;font-size:17px">Was kommt</b><span class=m style="font-size:13px">geschätzt</span></div>'
        '<div class=wk><span><i class=pp style="width:16px;height:8px"></i>Periode</span><span class=m>ca. 18.–20. Dez.</span></div>'
        '<div class=wk><span><i class=fl style="width:16px"></i>fruchtbar</span><span class=m>ca. 30. Dez. – 4. Jan.</span></div>'
        '<div class=wk><span><i class=dm style="width:8px;height:8px;margin:0 4px"></i>Eisprung</span><span class=m>ca. 3. Jan.</span></div></div>'
        + tabbar("Kalender"))
    return page(css, body)


def kalender_b():
    W, n = 250, 34
    dw = W / n
    css = SYM + (".gr{margin:0 16px;padding:14px 18px 12px}.cy{display:flex;align-items:center;height:34px}.cy>span{width:68px;font-size:13px;color:var(--mute)}"
                 ".cy>div{position:relative;width:%dpx;height:34px}.cy>div>*{position:absolute}.tk{left:0;top:16px;height:2px;background:var(--line);border-radius:1px}"
                 ".cy .pf,.cy .pp{top:12px;height:10px}.cy .fl{top:16px}.cy .dm{top:12.5px}.nw{left:%dpx;top:4px;width:1.5px;height:26px;background:var(--fg)}"
                 ".ax{display:flex;justify-content:space-between;margin:6px 0 0 68px;width:%dpx;font-size:11px;color:var(--mute)}") % (W, 23 * dw, W)
    rows = [("21. Nov", 0, 5), ("24. Okt", 28, 5), ("27. Sep", 27, 5), ("28. Aug", 30, 6), ("30. Jul", 29, 4), ("3. Jul", 27, 5), ("5. Jun", 28, 5)]
    x = lambda d: (d - 1) * dw
    h = ""
    for k, (lab, L, p) in enumerate(rows):
        if L == 0:  # laufender Zyklus
            seg = ('<i class=tk style="width:%dpx"></i><i class=pf style="left:0;width:%dpx"></i><i class=fl style="left:%dpx;width:%dpx"></i>'
                   '<i class=dm style="left:%dpx"></i><i class=pp style="left:%dpx;width:%dpx"></i><i class=nw></i>') % (
                W, p * dw - 2, x(12), 6 * dw, x(16) + dw / 2 - 4.5, x(28), W - x(28))
        else:
            ov = L - 14
            seg = '<i class=tk style="width:%dpx"></i><i class=pf style="left:0;width:%dpx"></i><i class=fl style="left:%dpx;width:%dpx"></i><i class=dm style="left:%dpx"></i>' % (
                x(L + 1), p * dw - 2, x(ov - 4), 6 * dw, x(ov) + dw / 2 - 4.5)
        h += '<div class=cy><span%s>%s</span><div>%s</div></div>' % (' style="color:var(--fg);font-weight:600"' if k == 0 else "", lab, seg)
    body = SB + (
        '<div style="padding:12px 24px 0"><div class=h1>Kalender</div><div class=m style="margin-top:4px">Jeder Zyklus eine Zeile, ab dem ersten Tag.</div></div>'
        '<div class=row style="margin:18px 16px 14px;padding:3px;gap:0;border-radius:12px;background:var(--line);font-size:14px;font-weight:500">'
        '<span class=m style="flex:1;text-align:center;padding:7px">Monat</span><span class=c style="flex:1;text-align:center;padding:7px;border-radius:9px">Zyklen</span></div>'
        '<div class="c gr">' + h + '<div class=ax><span>Tag 1</span><span>Tag 14</span><span>Tag 28</span></div></div>'
        '<div class=lg style="padding:14px 24px 0"><span><i class=pf style="width:16px;height:8px"></i>Periode</span><span><i class=pp style="width:16px;height:8px"></i>erwartet</span>'
        '<span><i class=fl style="width:16px"></i>fruchtbar (geschätzt)</span><span><i class=dm style="width:8px;height:8px"></i>Eisprung (geschätzt)</span></div>'
        '<div class=c style="margin:18px 16px 0;padding:16px 20px">'
        '<div class=row style="justify-content:space-between"><b style="font-size:17px;font-weight:600">Laufender Zyklus</b><span class=m style="font-size:13px">seit 21. Nov.</span></div>'
        '<div class=m style="margin-top:4px">Heute Zyklustag 24. Periode etwa ab 18.–20. Dez.</div>'
        '<div class=row style="gap:4px;margin-top:10px;color:var(--ac);font-weight:600">Tag 24 ansehen' + ic("r", 16) + '</div></div>'
        + tabbar("Kalender"))
    return page(css, body)


# ---------------------------------------------------------------- Verlauf
def verlauf_a():
    css = (".r{display:grid;grid-template-columns:76px 64px 64px 1fr;padding:10px 0;border-top:1px solid var(--line);align-items:center}"
           ".r.h{border:0;padding:0 0 6px;font-size:12px;color:var(--mute)}.r .n{font-size:16px}"
           ".mb{display:flex;align-items:flex-end;gap:6px;height:40px}.mb i{width:6px;border-radius:3px;background:var(--ac);opacity:.35}"
           ".dd{display:flex;gap:3px}.dd i{width:7px;height:7px;border-radius:4px;border:1.2px solid var(--ac)}.dd i.f{background:var(--ac)}")
    tbl = ('<div class="r h"><span>Beginn</span><span>Länge</span><span>Periode</span><span>Notiz</span></div>'
           '<div class=r style="grid-template-columns:76px 1fr"><span>21. Nov</span><span class=m>läuft, Tag 24 · zählt nicht mit</span></div>')
    for a, b, c, d in [("24. Okt", 28, 5, "Kopfschmerz"), ("27. Sep", 27, 5, "–"), ("28. Aug", 30, 6, "starke Krämpfe")]:
        tbl += '<div class=r><span>%s</span><span class=n>%d</span><span class=n>%d</span><span class=m>%s</span></div>' % (a, b, c, d)
    mb = "".join('<i style="height:%dpx"></i>' % ((L - 25) * 8) for L in [28, 27, 29, 30, 27, 28])

    def dd(k):
        return '<span class=dd>' + "".join('<i class="%s"></i>' % ("f" if j < k else "") for j in range(6)) + '</span>'
    body = SB + (
        '<div style="padding:12px 24px 0"><div class=h1>Verlauf</div></div>'
        '<div class=c style="margin:18px 16px 0;padding:18px 20px">'
        '<div class=row style="justify-content:space-between;align-items:flex-end"><div style="display:flex;align-items:baseline;gap:6px">'
        '<span style="font-size:22px;font-weight:300" class=m>Ø</span><span class=n style="font-size:48px;font-weight:300;line-height:1">28</span><span style="font-size:20px">Tage</span></div>'
        '<div class=mb>' + mb + '</div></div>'
        '<div class=m style="margin-top:10px">Spanne 27–30 · 6 abgeschlossene Zyklen</div></div>'
        '<div class=c style="margin:12px 16px 0;padding:16px 20px 2px">' + tbl +
        '<div class=row style="border-top:1px solid var(--line);padding:11px 0;gap:4px;color:var(--ac);font-weight:600">Alle 7 Zyklen' + ic("r", 16) + '</div></div>'
        '<div class=c style="margin:12px 16px 0;padding:16px 20px">'
        '<div class=row style="justify-content:space-between"><b style="font-size:17px;font-weight:600">Beschwerden vor der Periode</b>' + ic("d", 18, "transform:rotate(180deg);color:var(--mute)") + '</div>'
        '<div class=row style="justify-content:space-between;margin-top:12px"><span>Brustspannen</span><span class="row m" style="gap:10px;font-size:13px">in 4 von 6 Zyklen' + dd(4) + '</span></div>'
        '<div class=row style="justify-content:space-between;margin-top:8px"><span>Kopfschmerz</span><span class="row m" style="gap:10px;font-size:13px">in 3 von 6 Zyklen' + dd(3) + '</span></div></div>'
        '<div class="c row" style="margin:12px 16px 0;padding:14px 20px">' + ic("doc", 22, "color:var(--ac)") + '<span style="flex:1;font-weight:500">Bericht für die Frauenärztin (PDF)</span>' + ic("r", 18, "color:var(--mute)") + '</div>'
        + tabbar("Verlauf"))
    return page(css, body)


def verlauf_b():
    css = (".cy{display:flex;align-items:center;gap:12px;padding:10px 0;border-top:1px solid var(--line)}.cy>span{width:60px;flex:none;font-size:13px;color:var(--mute);white-space:nowrap}"
           ".tr{position:relative;height:10px;border-radius:5px;background:var(--ac-tint)}.tr i{position:absolute;left:0;top:0;bottom:0;border-radius:5px;background:var(--ac)}"
           ".cy b{margin-left:auto;font:500 16px var(--font-num)}"
           ".k{flex:1;padding:14px 16px}.k b{display:block;font:300 30px/1.2 var(--font-num);white-space:nowrap}.k span{font-size:13px;color:var(--mute)}")
    W = 210
    h = ""
    for a, L, p in [("24. Okt", 28, 5), ("27. Sep", 27, 5), ("28. Aug", 30, 6), ("30. Jul", 29, 4), ("3. Jul", 27, 5), ("5. Jun", 28, 5)]:
        h += '<div class=cy><span>%s</span><div class=tr style="width:%dpx"><i style="width:%dpx"></i></div><b>%d</b></div>' % (a, W * L / 30, W * p / 30, L)
    body = SB + (
        '<div style="padding:12px 24px 0"><div class=h1>Verlauf</div><div class=m style="margin-top:4px">6 abgeschlossene Zyklen, der laufende zählt nicht mit.</div></div>'
        '<div style="display:flex;gap:10px;margin:18px 16px 0">'
        '<div class="c k"><span>Ø Zyklus</span><b>28</b><span>Tage</span></div><div class="c k" style="flex:1.3"><span>Spanne</span><b>27–30</b><span>Tage</span></div>'
        '<div class="c k"><span>Ø Periode</span><b>5</b><span>Tage</span></div></div>'
        '<div class=c style="margin:12px 16px 0;padding:14px 20px 6px"><div class=row style="justify-content:space-between;margin-bottom:8px"><b style="font-weight:600;font-size:17px">Zyklen</b><span class=m style="font-size:13px">Periode · Länge in Tagen</span></div>' + h + '</div>'
        '<div class=row style="margin:16px 24px 0;justify-content:space-between"><span class=m style="font-size:13px">Vor der Periode: Brustspannen in 4 von 6 Zyklen</span>' + ic("r", 16, "color:var(--mute)") + '</div>'
        '<div class=btn style="position:absolute;left:24px;right:24px;bottom:104px">' + ic("doc", 20) + 'Bericht für die Frauenärztin</div>'
        + tabbar("Verlauf"))
    return page(css, body)


# ---------------------------------------------------------------- Ich
def ich_rows(rows):
    h = ""
    for k, (icn, t, sub, val, kind) in enumerate(rows):
        right = ('<span class=sw><i></i></span>' if kind == "sw" else '<span class=m>%s</span>%s' % (val, ic("r", 16, "color:var(--mute)")))
        h += ('<div class=li%s>%s<div style="flex:1"><div>%s</div>%s</div>%s</div>' % (
            "" if k == 0 else " style=\"border-top:1px solid var(--line)\"", ic(icn, 22, "color:var(--mute)") if icn else "", t,
            '<div class=m style="font-size:12px">%s</div>' % sub if sub else "", right))
    return '<div class=c style="margin:12px 16px 0;padding:0 16px">%s</div>' % h


ICSS = (".li{display:flex;align-items:center;gap:12px;min-height:52px;padding:8px 0}"
        ".sw{width:51px;height:31px;border-radius:16px;background:var(--ac);position:relative}.sw i{position:absolute;right:2px;top:2px;width:27px;height:27px;border-radius:14px;background:var(--on-ac);box-shadow:var(--shadow)}")


def ich_a():
    body = SB + (
        '<div style="padding:12px 24px 0"><div class=h1>Ich</div></div>'
        + ich_rows([("target", "Ziel", "", "Schwanger werden", ""), ("cal", "Zyklus", "berechnet aus 6 Zyklen", "28 Tage", ""),
                    ("drop", "Periode", "berechnet aus 6 Zyklen", "5 Tage", ""), ("spark", "Fruchtbare Tage (geschätzt)", "", "", "sw")]).replace("margin:12px", "margin:18px", 1)
        + ich_rows([("bell", "Erinnerungen", "", "2 aktiv", ""), ("doc", "Bericht für die Frauenärztin", "", "PDF", ""), ("globe", "Sprache", "", "Deutsch", "")])
        + ich_rows([("sync", "Sichern und übertragen", "", "", "")])
        + '<div class="c row" style="margin:12px 16px 0;padding:0 16px;min-height:52px;color:var(--ac)">' + ic("trash", 22) + '<span>Alle Daten löschen</span></div>'
        '<div class=row style="margin:20px 24px 0;align-items:flex-start;gap:10px">' + ic("lock", 18, "color:var(--mute);margin-top:1px") +
        '<span class=m style="font-size:13px">Kein Konto, keine Cloud: deine Einträge liegen auf diesem iPhone und in deiner eigenen Geräte-Sicherung.</span></div>'
        + tabbar("Ich"))
    return page(ICSS, body)


def ich_b():
    css = ICSS + ".li{min-height:48px;padding:6px 0}.k{flex:1;text-align:center}.k b{display:block;font:300 30px/1.15 var(--font-num)}.k span{font-size:12px;color:var(--mute)}"
    body = SB + (
        '<div style="padding:12px 24px 0"><div class=h1>Ich</div></div>'
        '<div class=c style="margin:18px 16px 0;padding:20px">'
        '<div class=row style="gap:10px">' + '<span style="width:40px;height:40px;border-radius:20px;background:var(--ac-tint);color:var(--ac);display:flex;align-items:center;justify-content:center">' + ic("lock", 20) + '</span>'
        '<div><div style="font-weight:600;font-size:17px">Nur auf diesem iPhone</div><div class=m style="font-size:13px">Kein Konto, keine Cloud, nur deine Geräte-Sicherung.</div></div></div>'
        '<div class=row style="margin-top:18px;padding-top:16px;border-top:1px solid var(--line)">'
        '<div class=k><b>28</b><span>Tage Zyklus</span></div><div class=k><b>5</b><span>Tage Periode</span></div><div class=k><b>6</b><span>Zyklen erfasst</span></div></div>'
        '</div>'
        + ich_rows([("target", "Ziel", "", "Schwanger werden", ""), ("cal", "Zyklus und Periode", "berechnet", "28 / 5 Tage", ""), ("spark", "Fruchtbare Tage (geschätzt)", "", "", "sw")])
        + ich_rows([("bell", "Erinnerungen", "", "2 aktiv", ""), ("doc", "Bericht für die Frauenärztin", "", "PDF", ""), ("globe", "Sprache", "", "Deutsch", ""), ("sync", "Sichern und übertragen", "", "", "")])
        + '<div style="margin:16px 0 0;text-align:center;color:var(--ac);font-weight:500">Alle Daten löschen</div>'
        + tabbar("Ich"))
    return page(css, body)


SCREENS = [
    ("Heute", heute_a, "Die geschriebene Vorausschau mit Spanne und das feine Zyklus-Band zeigen auf einen Blick, wo du stehst und was geschätzt ist.",
     heute_b, "Wochenstreifen oben und eine Verteilung der möglichen Starttage statt eines einzelnen Datums machen die Unsicherheit sichtbar."),
    ("Eintragen", eintragen_a, "Blutung zuerst, dann große Auswahlfelder; nichts gewählt heißt nicht erfasst, „keine“ heißt bewusst nein.",
     eintragen_b, "Blutung als Tropfen-Stufen und weitere Angaben als ruhige Kacheln, die man einzeln öffnet."),
    ("Kalender", kalender_a, "Monatsansicht mit durchgehenden Bändern, die auch ohne Farbe an ihrer Form erkennbar sind, darunter der gewählte Tag und was kommt.",
     kalender_b, "Alle Zyklen untereinander ab Tag 1 ausgerichtet, so dass Muster und Abweichungen sofort auffallen."),
    ("Verlauf", verlauf_a, "Oben der ehrliche Schnitt mit Spanne, darunter die Zyklen als klare Liste, die Beschwerden-Zählung und der Bericht.",
     verlauf_b, "Jeder Zyklus als kurzer Balken mit Periode, drei Kennzahlen oben und der Bericht als Hauptknopf."),
    ("Ich", ich_a, "Einstellungen in ruhigen Gruppen wie in iOS, berechnete Werte gekennzeichnet und das Löschen deutlich getrennt.",
     ich_b, "Oben eine Datenschutz-Karte mit den drei berechneten Werten, darunter die Einstellungen."),
]

out = []
for name, fa, ta, fb, tb in SCREENS:
    for v, f, t, m in (("a", fa, ta, "empfehlung"), ("b", fb, tb, "")):
        html = f()
        out.append({"name": "%s-%s" % (name, v), "screen": name, "variante": v, "text": t, "html": html, "marke": m})
        n = len(html.encode())
        print("%-12s %5d B%s" % (name + "-" + v, n, "  ZU GROSS" if n > 8192 else ""))
json.dump(STIL, open(os.path.join(HERE, "stil.json"), "w"), ensure_ascii=False, indent=1)
json.dump(out, open(os.path.join(HERE, "bildschirme.json"), "w"), ensure_ascii=False, indent=1)
