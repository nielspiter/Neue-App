# Baut v2/bildschirme.json (Zyklusbuch, Entwurfssatz 2). Aufruf: python3 bauen.py
# Jedes html nutzt Farben/Schriften/Radien nur über die CSS-Variablen aus stile.json.
import json, datetime as dt, os

HERE = os.path.dirname(os.path.abspath(__file__))

BASE = ("*{box-sizing:border-box;margin:0;padding:0}"
        ".zb{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.3 var(--font)}"
        ".h{font-family:var(--font-head)}.m{color:var(--mute)}"
        ".k{font-size:11px;letter-spacing:.12em;text-transform:uppercase;font-weight:700}"
        ".sb{height:44px;padding:15px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between}")

# Eigene Menüleiste: Linie mit Register-Reiter, breiter Eintragen-Block
OT_CSS = (".tb{position:absolute;left:0;right:0;bottom:0;height:82px;background:var(--bg);border-top:2px solid var(--line);display:flex;padding:0 8px}"
          ".tb b{flex:1;text-align:center;font-size:11px;font-weight:600;letter-spacing:.06em;text-transform:uppercase;color:var(--mute);padding-top:15px}"
          ".tb .on{color:var(--fg);box-shadow:inset 0 5px 0 var(--ac)}"
          ".tb .pl{flex:1.6;margin:-16px 4px 0;height:50px;padding-top:16px;background:var(--fg);color:var(--bg);border-radius:var(--radius);font-size:13px;letter-spacing:.02em;text-transform:none;font-weight:800}")
# Menüleiste im Stil des Marktführers: Symbole + rundes Plus
FT_CSS = (".ft{position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);border-top:1px solid var(--line);display:flex;padding-top:9px}"
          ".ft b{flex:1;text-align:center;font-size:10px;font-weight:500;color:var(--mute);position:relative}"
          ".ft b:before{content:'';display:block;width:20px;height:20px;margin:0 auto 4px;border:2px solid currentColor;border-radius:7px}"
          ".ft .on{color:var(--ac)}.ft .pl:before{width:52px;height:52px;margin-top:-22px;border:0;border-radius:50%;background:var(--ac)}"
          ".ft .pl:after{content:'+';position:absolute;top:-24px;left:0;right:0;font-size:36px;font-weight:300;color:var(--on-ac)}")

NAMES = ["Heute", "Kalender", "Eintragen", "Verlauf", "Ich"]


def ot(on):
    out = []
    for n in NAMES:
        if n == "Eintragen":
            out.append("<b class=pl>+ Eintragen</b>")
        else:
            out.append("<b%s>%s</b>" % (" class=on" if n == on else "", n))
    return "<nav class=tb>" + "".join(out) + "</nav>"


def ft(on):
    out = []
    for n in NAMES:
        c = "pl" if n == "Eintragen" else ("on" if n == on else "")
        out.append("<b%s>%s</b>" % (" class=" + c if c else "", n))
    return "<nav class=ft>" + "".join(out) + "</nav>"


def page(css, body, tab=None, flo=False):
    t = ""
    if tab:
        css += FT_CSS if flo else OT_CSS
        t = ft(tab) if flo else ot(tab)
    return "<div class=zb><style>" + BASE + css + "</style><div class=sb><span>9:41</span><span>●●● ▮</span></div>" + body + t + "</div>"


HATCH = "repeating-linear-gradient(135deg,var(--ac) 0 2px,transparent 2px 6px)"

# ---------------------------------------------------------------- HEUTE
heute = []

wk = "".join('<div class="%s">%s<i>%d</i></div>' % ("t" if d == 14 else ("p" if d >= 18 else ""), l, d)
             for l, d in zip("MDMDFSS", range(14, 21)))
heute.append(dict(
    name="So macht es der Marktführer: Kreis mit Vorausschau",
    text="Nachzeichnung: Wochenleiste oben, großer gefüllter Kreis „Periode in 4 Tagen“ mit Knopf darin, darunter Geschichten-Kacheln.",
    marke="marktfuehrer",
    html=page(
        ".top{display:flex;justify-content:space-between;align-items:center;padding:4px 20px}"
        ".av{width:36px;height:36px;border-radius:50%;background:var(--card);border:1px solid var(--line)}"
        ".wk{display:flex;justify-content:space-between;padding:12px 16px 0}.wk div{width:46px;text-align:center;font-size:12px;color:var(--mute)}"
        ".wk i{display:block;font-style:normal;width:38px;height:38px;line-height:36px;margin:6px auto 0;border-radius:50%;font-size:15px;color:var(--fg);font-weight:600}"
        ".wk .t i{background:var(--fg);color:var(--bg)}.wk .p i{border:2px dashed var(--ac);color:var(--ac)}"
        ".ci{width:318px;height:318px;border-radius:50%;background:var(--ac);color:var(--on-ac);margin:22px auto 0;text-align:center;padding-top:70px;font-size:17px}"
        ".ci .b{font-size:54px;font-weight:800;line-height:1.05}.ci .bt{display:inline-block;margin-top:24px;background:var(--card);color:var(--fg);padding:13px 30px;border-radius:30px;font-weight:700;font-size:15px}"
        ".ins{padding:24px 18px 0}.st{display:flex;gap:10px;margin-top:12px}"
        ".st div{width:110px;height:132px;border-radius:14px;padding:10px;font-size:13px;font-weight:700;background:var(--card);border:1px solid var(--line)}.st .a{background:var(--ac2);color:var(--bg);border:0}",
        '<div class=top><div class=av></div><b>Dezember</b><svg width=24 height=24 fill=none stroke=currentColor stroke-width=2><rect x=3 y=5 width=18 height=16 rx=3 /><path d="M3 10h18M8 2v5M16 2v5"/></svg></div>'
        '<div class=wk>' + wk + '</div>'
        '<div class=ci>Periode in<div class=b>4 Tagen</div><div style="font-size:14px;margin-top:8px">Geringe Chance,<br>schwanger zu werden</div><span class=bt>Periode eintragen</span></div>'
        '<div class=ins><b>Meine täglichen Einblicke · Heute</b><div class=st><div class=a>Symptome eintragen<span style="display:block;font-size:30px;margin-top:30px">+</span></div><div>Zyklustag 24: was im Körper passiert</div><div>PMS: was wirklich hilft</div></div></div>',
        "Heute", flo=True)))

# Zyklus-Band (SVG-Linealleiste)
W = 11.6
ticks = "".join("M%.1f %dV40" % ((d - 1) * W + W / 2, 24 if d % 7 == 1 else 31) for d in range(1, 31))
band = ('<svg width=350 height=84 style="display:block;margin-top:8px;font:600 11px var(--font)">'
        '<defs><pattern id=hf width=5 height=5 patternUnits=userSpaceOnUse patternTransform="rotate(45)"><path d="M0 0V5" style="stroke:var(--ac2)" stroke-width=2.4 /></pattern>'
        '<pattern id=hp width=5 height=5 patternUnits=userSpaceOnUse patternTransform="rotate(45)"><path d="M0 0V5" style="stroke:var(--ac)" stroke-width=2.4 /></pattern></defs>'
        '<rect x=0 y=16 width=%.1f height=24 style="fill:var(--ac)"/>' % (5 * W) +
        '<rect x=%.1f y=16 width=%.1f height=24 fill=url(#hf) style="stroke:var(--ac2)" stroke-width=1.5 />' % (8 * W, 6 * W) +
        '<circle cx=%.1f cy=8 r=6 style="fill:var(--ac3)"/>' % (13 * W + W / 2) +
        '<rect x=%.1f y=16 width=%.1f height=24 fill=url(#hp) style="stroke:var(--ac)" stroke-width=1.5 stroke-dasharray="3 2"/>' % (27 * W, 3 * W - 1) +
        '<path d="M0 40H350" style="stroke:var(--fg)" stroke-width=2 /><path d="' + ticks + '" style="stroke:var(--fg)" stroke-width=1.2 />'
        '<path d="M%.1f 2V54" style="stroke:var(--fg)" stroke-width=3 />' % (23 * W + W / 2) +
        '<g style="fill:var(--fg)"><text x=0 y=58>21.11.</text><text x=%.1f y=58 text-anchor=middle>4.12.</text>' % (13 * W + W / 2) +
        '<text x=%.1f y=70 text-anchor=middle font-weight=800>HEUTE</text><text x=350 y=58 text-anchor=end>ca. 18.12.</text></g></svg>' % (23 * W + W / 2))

heute.append(dict(
    name="Zyklus-Band mit Vorausschau in Worten",
    text="Statt Kreis ein waagrechtes Zyklus-Band wie ein Lineal, die Vorausschau als großer geschriebener Satz und ein Tagesstempel; Knopf „Periode hat begonnen“ als breite Leiste unten statt im Kreis.",
    marke="empfehlung",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    html=page(
        ".hd{display:flex;justify-content:space-between;padding:6px 22px 0;font-size:13px;font-weight:600}.hd b{display:block;font-size:20px;font-weight:800}"
        ".stp{position:absolute;right:16px;top:100px;width:88px;height:88px;border:3px solid var(--ac);border-radius:50%;outline:1.5px solid var(--ac);outline-offset:-10px;color:var(--ac);text-align:center;transform:rotate(-12deg);padding-top:16px;font-size:10px;font-weight:800;letter-spacing:.14em}"
        ".stp span{display:block;font:900 44px/1 var(--font-head);letter-spacing:0}"
        ".fc{padding:24px 22px 0}.fc h1{font:900 94px/.84 var(--font-head);margin-top:10px}.fc h1 em{font-style:normal;color:var(--ac)}"
        ".fc p{font-size:17px;margin-top:14px;max-width:320px}.bd{margin:26px 20px 0}.bd .k{display:flex;justify-content:space-between}"
        ".lg{display:flex;gap:12px;font-size:12px;margin:8px 20px 0;color:var(--mute)}.lg i{display:inline-block;width:12px;height:10px;margin-right:4px;vertical-align:-1px}"
        ".nt{margin:20px 20px 0;border-top:2px solid var(--line)}.nt div{display:flex;gap:12px;padding:10px 0;border-bottom:1px solid var(--line)}.nt b{width:64px}.nt .ad{margin-left:auto;color:var(--ac);font-weight:800}"
        ".pb{position:absolute;left:20px;right:20px;bottom:98px;border:2px solid var(--fg);border-radius:var(--radius);padding:13px 16px;font-weight:800;display:flex;justify-content:space-between}",
        '<div class=hd><div>Montag<b>14. Dezember</b></div><div class=m style="text-align:right">Zyklusbuch<br>Seite 24</div></div>'
        '<div class=stp>ZYKLUSTAG<span>24</span></div>'
        '<div class=fc><div class="k m">Vorausschau · geschätzt</div><h1>Periode<br>in <em>4</em> Tagen</h1>'
        '<p>ca. 18.–20. Dezember. Gerechnet aus deinen letzten 6 Zyklen (27–30 Tage).</p></div>'
        '<div class=bd><div class=k><span>Dieser Zyklus</span><span class=m>Tag 1–30</span></div>' + band + '</div>'
        '<div class=lg><span><i style="background:var(--ac)"></i>Periode</span><span><i style="border:1.5px solid var(--ac2)"></i>fruchtbar, geschätzt</span><span><i style="background:var(--ac3);border-radius:50%;width:10px"></i>Eisprung</span></div>'
        '<div class=nt><div><b>Heute</b><span>Brustspannen · gereizt</span><span class=ad>+ mehr</span></div><div><b>So 13.</b><span class=m>Kopfschmerz · 36,61 °C</span></div></div>'
        '<div class="m" style="margin:12px 20px 0;font-size:12px">Nur eine Schätzung nach dem Kalender – nicht zur Verhütung.</div><div class=pb><span>Periode hat heute begonnen</span><span class=m>1 Tipp</span></div>',
        "Heute")))

rows = [(14, "Mo", "t", "<b>Zyklustag 24 · heute</b><br>Brustspannen, gereizt <span style='color:var(--ac);font-weight:800'>+ eintragen</span>"),
        (15, "Di", "", "<span class=m>ZT 25</span>"),
        (16, "Mi", "", "<span class=m>ZT 26 · bei dir oft Kopfschmerz (4 von 6 Zyklen)</span>"),
        (17, "Do", "", "<span class=m>ZT 27 · Erinnerung: Periode kommt bald</span>"),
        (18, "Fr", "p", "<b>Periode erwartet</b> · geschätzt"),
        (19, "Sa", "q", "Periode, geschätzt"),
        (20, "So", "q", "Periode, geschätzt")]
rh = "".join('<div class="r %s"><div class=n>%d<small>%s</small></div><div class=c>%s</div></div>' % (c, d, w, t) for d, w, c, t in rows)
heute.append(dict(
    name="Wochenseite wie im Taschenkalender",
    text="Statt Kreis eine ganze Kalenderwoche als linierte Seite: die Vorausschau steht direkt an den Tagen, an denen sie gilt, und heute ist hervorgehoben.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    html=page(
        ".hd{padding:6px 18px 10px;display:flex;justify-content:space-between;align-items:end;border-bottom:3px solid var(--line)}.hd h1{font:900 46px/1 var(--font-head)}"
        ".r{display:flex;border-bottom:1px solid var(--line);height:79px}.n{width:76px;padding:10px 0 0 18px;font:900 40px/1 var(--font-head)}"
        ".n small{display:block;font:700 11px var(--font);letter-spacing:.12em;color:var(--mute);margin-top:3px}.c{flex:1;padding:14px 16px 0 12px;border-left:1px solid var(--line);font-size:14px}"
        ".t{background:var(--card)}.t .n{color:var(--ac)}.p .c{box-shadow:inset 8px 0 0 var(--ac);padding-left:24px}.q .c{background:" + HATCH + ";background-size:14px 100%;background-repeat:no-repeat;padding-left:24px}"
        ".ft2{padding:12px 18px;font-size:12px}",
        '<div class=hd><h1>KW 51</h1><span class=m>14.–20. Dezember 2026</span></div>' + rh +
        '<div class="ft2 m">Vorausschau nach dem Kalender, geschätzt. Nicht zur Verhütung.</div>',
        "Heute")))

heute.append(dict(
    name="Eine große Zahl und die Phase daneben",
    text="Statt Kreis eine sehr große Zahl der Tage bis zur Periode, die Zyklusphase als senkrechte Leiste rechts und darunter, was bei dir in diesen Tagen oft vorkommt.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    html=page(
        ".bg{font:900 270px/.8 var(--font-head);padding:36px 0 0 16px;color:var(--ac)}.lb{padding:10px 22px 0;font-size:24px;font-weight:800;max-width:230px;line-height:1.1}"
        ".lb span{display:block;font-size:14px;font-weight:400;color:var(--mute);margin-top:6px}"
        ".ph{position:absolute;right:18px;top:96px;width:112px;border-left:2px solid var(--line)}.ph div{padding:10px 0 10px 12px;font-size:13px;color:var(--mute);height:62px}"
        ".ph .on{color:var(--fg);font-weight:800;box-shadow:inset 6px 0 0 var(--ac2);margin-left:-2px;padding-left:14px}"
        ".ls{margin:30px 22px 0;border-top:2px solid var(--line)}.ls div{padding:11px 0;border-bottom:1px solid var(--line);display:flex;justify-content:space-between}"
        ".go{position:absolute;left:22px;right:22px;bottom:100px;background:var(--fg);color:var(--bg);border-radius:var(--radius);padding:16px;font-weight:800;text-align:center}",
        '<div class=bg>4</div><div class=lb>Tage bis zur Periode<span>geschätzt: ca. 18.–20. Dez.</span></div>'
        '<div class=ph><div>Periode<br>Tag 1–5</div><div>Aufbau<br>Tag 6–12</div><div>fruchtbar<br>geschätzt</div><div class=on>Vor der Periode<br>Tag 24 – heute</div></div>'
        '<div class=ls><div class="k m" style="border:0">Bei dir oft in diesen Tagen</div><div><span>Kopfschmerz</span><b>4 von 6</b></div><div><span>Brustspannen</span><b>4 von 6</b></div><div><span>Heißhunger</span><b>3 von 6</b></div></div>'
        '<div class=go>Heute eintragen</div>',
        "Heute")))

pts = [36.42, 36.38, 36.45, 36.40, 36.36, 36.41, 36.39, 36.44, 36.37, 36.40, 36.43, 36.35, 36.33, 36.38, 36.62, 36.70, 36.68, 36.74, 36.71, 36.69, 36.75, 36.72, 36.66, 36.58]
poly = " ".join("%.0f,%.0f" % (8 + i * 14.5, 120 - (v - 36.2) * 180) for i, v in enumerate(pts))
cells = "".join('<div style="height:%dpx"><span>%s</span></div>' % (h, l) for h, l in [(26, "26."), (40, "27."), (58, "28."), (76, "29."), (76, "30."), (50, "31.")])
heute.append(dict(
    name="Kinderwunsch-Tafel",
    text="Für das Ziel „schwanger werden“: statt Kreis das nächste fruchtbare Fenster als Stufenbalken, die eigene Temperaturkurve und der LH-Test direkt auf der Startseite.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
    html=page(
        ".w{padding:6px 22px 0}.w h1{font:900 46px/.95 var(--font-head);margin-top:8px}.w h1 em{font-style:normal;color:var(--ac2)}"
        ".fw{display:flex;align-items:flex-end;gap:4px;height:96px;margin:18px 22px 0;border-bottom:2px solid var(--line)}"
        ".fw div{flex:1;background:var(--ac2);position:relative;border-radius:var(--radius) var(--radius) 0 0}.fw span{position:absolute;bottom:-22px;left:0;right:0;text-align:center;font-size:12px}"
        ".nt{margin:30px 22px 0;font-size:12px}.tc{margin:6px 20px 0;border:1.5px solid var(--line);border-radius:var(--radius)}"
        ".lh{margin:18px 22px 0}.sg{display:flex;margin-top:8px;border:2px solid var(--line);border-radius:var(--radius)}.sg span{flex:1;text-align:center;padding:11px 0;font-weight:700;font-size:14px}.sg span+span{border-left:2px solid var(--line)}.sg .x{background:var(--fg);color:var(--bg)}",
        '<div class=w><div class="k m">Ziel: schwanger werden</div><h1>Fruchtbare Tage<br>in <em>12 Tagen</em></h1></div>'
        '<div class=fw>' + cells + '</div><div class="nt m">Chance je Tag, geschätzt aus deinen Zyklen · ca. 26.–31. Dez.</div>'
        '<div class=lh><div class="k">Temperatur · dieser Zyklus</div></div>'
        '<svg class=tc width=350 height=132><path d="M0 66H350" style="stroke:var(--mute)" stroke-dasharray="4 4"/><polyline points="' + poly + '" fill=none style="stroke:var(--fg)" stroke-width=2 /><circle cx=341 cy=113 r=5 style="fill:var(--ac)"/><text x=8 y=60 style="fill:var(--mute);font:11px var(--font)">36,5 °C</text></svg>'
        '<div class=lh><div class=k>LH-Test heute</div><div class=sg><span class=x>keiner</span><span>negativ</span><span>positiv</span></div></div>',
        "Heute")))

# ---------------------------------------------------------------- EINTRAGEN
ein = []


def grid(items):
    return "<div class=gr>" + "".join('<div%s><i class=%s></i>%s</div>' % (" class=s" if s else "", c, t) for t, c, s in items) + "</div>"


ein.append(dict(
    name="So macht es der Marktführer: runde Symbol-Knöpfe je Gruppe",
    text="Nachzeichnung: Suchfeld, Gruppen mit runden farbigen Symbol-Knöpfen nebeneinander, Knopf „Anwenden“ unten.",
    marke="marktfuehrer",
    html=page(
        ".hdr{display:flex;justify-content:space-between;padding:4px 20px;font-size:17px;font-weight:700}"
        ".sr{margin:8px 18px 4px;padding:10px 14px;border-radius:12px;background:var(--card);color:var(--mute);font-size:14px}"
        ".sec{padding:12px 18px 0}.sec b{font-size:16px}.gr{display:flex;gap:4px;margin-top:10px}.gr div{width:84px;text-align:center;font-size:11.5px}"
        ".gr i{display:block;width:58px;height:58px;border-radius:50%;margin:0 auto 5px;background:var(--card);border:1px solid var(--line);position:relative}"
        ".gr i:after{content:'';position:absolute;inset:18px;border-radius:50%}.a:after{background:var(--ac)}.b:after{background:var(--ac2)}.c:after{background:var(--ac3)}.d:after{background:var(--mute)}"
        ".s i{border:3px solid var(--ac2)}.ap{position:absolute;left:20px;right:20px;bottom:34px;background:var(--ac);color:var(--on-ac);text-align:center;padding:16px;border-radius:30px;font-weight:700}",
        '<div class=hdr><span>✕</span><span>Heute, 14. Dez.</span><span></span></div><div class=sr>Suchen</div>'
        '<div class=sec><b>Periode</b>' + grid([("Leicht", "a", 0), ("Mittel", "a", 0), ("Stark", "a", 0), ("Gerinnsel", "a", 0)]) + '</div>'
        '<div class=sec><b>Symptome</b>' + grid([("Alles gut", "b", 0), ("Krämpfe", "b", 0), ("Brustspannen", "b", 1), ("Kopfschmerz", "b", 1)]) + '</div>'
        '<div class=sec><b>Stimmung</b>' + grid([("Ruhig", "c", 0), ("Glücklich", "c", 0), ("Gereizt", "c", 1), ("Traurig", "c", 0)]) + '</div>'
        '<div class=sec><b>Ausfluss</b>' + grid([("Kein", "d", 0), ("Cremig", "d", 1), ("Wässrig", "d", 0), ("Eiweißartig", "d", 0)]) + '</div>'
        '<div class=sec><b>Sex und Lust</b>' + grid([("Kein Sex", "a", 1), ("Geschützt", "a", 0), ("Ungeschützt", "a", 0), ("Hohe Lust", "a", 0)]) + '</div>'
        '<div class=ap>Anwenden</div>')))


def frow(label, opts, extra=""):
    o = "".join('<span%s>%s</span>' % ((" class=" + c) if c else "", t) for t, c in opts)
    return '<div class=row><div class=l>%s</div><div class=o>%s%s</div></div>' % (label, o, extra)


rul = "".join("M%d %dV34" % (8 + i * 9, 20 if i % 5 == 0 else 26) for i in range(27))
ein.append(dict(
    name="Tagesformular zum Ankreuzen",
    text="Statt runder Symbol-Knöpfe ein liniertes Formular: links die Frage, rechts Kästchen zum Ankreuzen, Temperatur auf einer Skala, alles auf einem Blatt und unten ein breiter Speichern-Streifen mit Zahl der Angaben.",
    marke="empfehlung",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    html=page(
        ".dh{display:flex;align-items:flex-end;justify-content:space-between;padding:2px 18px 10px;border-bottom:3px solid var(--line)}.dh h1{font:900 40px/1 var(--font-head)}"
        ".dh .a{font-size:13px;color:var(--mute);padding-bottom:4px}.dh .z{border:2px solid var(--ac);color:var(--ac);font-weight:800;font-size:12px;padding:4px 7px;transform:rotate(-6deg);border-radius:var(--radius)}"
        ".row{display:flex;border-bottom:1px solid var(--line);min-height:54px}.l{width:96px;padding:17px 0 0 18px;font-size:10.5px;font-weight:800;letter-spacing:.1em;text-transform:uppercase}"
        ".o{flex:1;display:flex;flex-wrap:wrap;gap:6px;padding:11px 12px 9px 4px;align-items:center}.o span{border:1.5px solid var(--line);border-radius:var(--radius);padding:5px 8px;font-size:14px}"
        ".o .x{background:var(--fg);color:var(--bg)}.o .r{background:var(--ac);border-color:var(--ac);color:var(--on-ac)}"
        ".o .tv{font:900 34px/1 var(--font-head)}.tv small{font:600 12px var(--font);color:var(--mute)}"
        ".sv{position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--fg);color:var(--bg);padding:20px 22px;display:flex;justify-content:space-between;font-weight:800;font-size:17px}",
        '<div class=dh><span class=a>‹ So 13.</span><h1>Mo 14. Dez.</h1><span class=z>ZT 24</span><span class=a>Di 15. ›</span></div>' +
        frow("Blutung", [("keine", "x"), ("Schmier", ""), ("leicht", ""), ("mittel", ""), ("stark", "")]) +
        frow("Schmerz", [("Unterleib", ""), ("Kopf", "x"), ("Rücken", ""), ("Brust", "x")]) +
        frow("Stimmung", [("ruhig", ""), ("gereizt", "x"), ("traurig", ""), ("ängstlich", "")]) +
        frow("Körper", [("Blähbauch", "x"), ("Pickel", ""), ("Heißhunger", "")]) +
        frow("Ausfluss", [("trocken", ""), ("cremig", "x"), ("wässrig", ""), ("Eiweiß", "")]) +
        '<div class=row><div class=l>Temp.</div><div class=o style="gap:14px"><span class=tv style="border:0;padding:0">36,58 <small>°C · 6:40</small></span>'
        '<svg width=150 height=40><path d="' + rul + '" style="stroke:var(--fg)"/><path d="M8 34H242" style="stroke:var(--fg)"/><path d="M80 6V38" style="stroke:var(--ac)" stroke-width=3 /></svg></div></div>' +
        frow("LH-Test", [("keiner", "x"), ("negativ", ""), ("positiv", "")]) +
        frow("Sex", [("nein", "x"), ("ja", "")]) +
        '<div class=row><div class=l>Notiz</div><div class="o m">schlecht geschlafen …</div></div>'
        '<div class=m style="padding:10px 18px;font-size:13px">+ weitere Merkmale (36) · Gruppen sortieren</div>'
        '<div class=sv><span>Eintrag speichern</span><span>6 Angaben ✓</span></div>')))

tiles = "".join('<div class="%s">%s</div>' % (c, t) for t, c in [("Unterleib", ""), ("Kopf", "x"), ("Rücken", ""), ("Brust", "x"), ("Gelenke", ""), ("Nichts", "")])
ein.append(dict(
    name="Eine Frage pro Seite",
    text="Statt alle Gruppen auf einem Bildschirm eine Frage pro Seite mit sehr großen Feldern und Fortschrittsstrichen; gut für Einsteigerinnen und große Schrift.",
    marke="",
    abstand=dict(a="anders", b="anders", c="gleich", d="anders", e="anders", f="anders"),
    html=page(
        ".pr{display:flex;gap:6px;padding:8px 22px}.pr i{flex:1;height:5px;background:var(--line);opacity:.25}.pr .d{opacity:1;background:var(--ac)}"
        ".q{padding:14px 22px 0}.q h1{font:900 64px/.9 var(--font-head);margin-top:6px}.q p{margin-top:12px;color:var(--mute)}"
        ".tl{display:grid;grid-template-columns:1fr 1fr;gap:10px;padding:26px 22px 0}.tl div{height:104px;border:2px solid var(--line);border-radius:var(--radius);padding:14px;font-size:19px;font-weight:800}"
        ".tl .x{background:var(--fg);color:var(--bg)}.ft3{position:absolute;left:22px;right:22px;bottom:40px;display:flex;align-items:center;justify-content:space-between}"
        ".ft3 b{background:var(--ac);color:var(--on-ac);padding:18px 34px;border-radius:var(--radius);font-size:17px}",
        '<div class=pr><i class=d></i><i class=d></i><i></i><i></i><i></i></div>'
        '<div class=q><div class="k m">Mo 14. Dez. · Frage 2 von 5</div><h1>Tut dir heute etwas weh?</h1><p>Mehrere möglich.</p></div>'
        '<div class=tl>' + tiles + '</div>'
        '<div class=ft3><span class=m>Überspringen</span><b>Weiter →</b></div>')))

fav = [("Brustspannen", 1, "14×"), ("Kopfschmerz", 1, "11×"), ("Unterleibsschmerz", 0, "9×"), ("gereizt", 1, "9×"), ("müde", 0, "8×"), ("Heißhunger", 0, "6×"), ("Blähbauch", 1, "5×"), ("Pickel", 0, "4×")]
fl = "".join('<div><i class=%s></i><span>%s</span><span class=m>%s</span></div>' % ("x" if s else "", t, n) for t, s, n in fav)
ein.append(dict(
    name="Deine Häufigsten als Abhakliste",
    text="Statt aller Gruppen zuerst nur die eigenen 8 häufigsten Merkmale als Abhakliste mit Zählung, Temperatur mit Plus/Minus, der Rest über eine Suche.",
    marke="",
    abstand=dict(a="anders", b="anders", c="gleich", d="anders", e="anders", f="gleich"),
    html=page(
        ".t{padding:6px 22px 0}.t h1{font:900 44px/1 var(--font-head)}.ls{margin:14px 22px 0;border-top:2px solid var(--line)}"
        ".ls div{display:flex;align-items:center;gap:14px;padding:11px 0;border-bottom:1px solid var(--line);font-size:17px}.ls span:nth-child(2){flex:1}"
        ".ls i{width:24px;height:24px;border:2px solid var(--line);border-radius:var(--radius)}.ls .x{background:var(--ac);border-color:var(--ac)}"
        ".tp{display:flex;align-items:center;justify-content:space-between;margin:18px 22px 0}.tp b{font:900 40px/1 var(--font-head)}.tp span{width:48px;height:48px;border:2px solid var(--line);border-radius:var(--radius);text-align:center;font-size:26px;line-height:42px}"
        ".al{margin:14px 22px;color:var(--ac2);font-weight:700}.sv{position:absolute;left:22px;right:22px;bottom:34px;background:var(--fg);color:var(--bg);text-align:center;padding:17px;border-radius:var(--radius);font-weight:800}",
        '<div class=t><div class="k m">Heute · Mo 14. Dez.</div><h1>Was stimmt heute?</h1></div><div class=ls>' + fl + '</div>'
        '<div class=tp><span>−</span><div style="text-align:center"><b>36,58 °C</b><div class="m" style="font-size:12px">Temperatur, 6:40</div></div><span>+</span></div>'
        '<div class=al>Alle 42 Merkmale durchsuchen →</div><div class=sv>Speichern (4)</div>')))

ein.append(dict(
    name="Messwerte für den Kinderwunsch",
    text="Statt Symbol-Knöpfen ein Messblatt: Temperatur groß mit Plus/Minus, LH-Test als gezeichneter Teststreifen, Zervixschleim als vierstufige Skala.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
    html=page(
        ".t{padding:6px 22px 14px;border-bottom:3px solid var(--line)}.t h1{font:900 40px/1 var(--font-head)}.s{padding:16px 22px;border-bottom:1px solid var(--line)}"
        ".tv{display:flex;align-items:center;justify-content:space-between;margin-top:8px}.tv b{font:900 66px/1 var(--font-head)}.tv span{width:54px;height:54px;border:2px solid var(--line);border-radius:var(--radius);text-align:center;font-size:30px;line-height:48px}"
        ".st{display:flex;gap:10px;margin-top:10px}.st div{flex:1;border:2px solid var(--line);border-radius:var(--radius);padding:10px 8px;font-size:13px;text-align:center}"
        ".st i{display:block;height:16px;margin:0 auto 8px;width:70px;border:1.5px solid var(--line);position:relative}.st .x{background:var(--fg);color:var(--bg)}"
        ".sc{display:flex;margin-top:12px}.sc span{flex:1;font-size:12px;text-align:center;padding-top:22px;position:relative}"
        ".sc span:before{content:'';position:absolute;top:6px;left:0;right:0;height:3px;background:var(--line)}.sc span:after{content:'';position:absolute;top:0;left:50%;width:14px;height:14px;margin-left:-7px;border-radius:50%;background:var(--bg);border:2px solid var(--line)}"
        ".sc .x:after{background:var(--ac2);border-color:var(--ac2)}.sv{position:absolute;left:22px;right:22px;bottom:34px;background:var(--fg);color:var(--bg);text-align:center;padding:17px;border-radius:var(--radius);font-weight:800}",
        '<div class=t><div class="k m">Kinderwunsch · Mo 14. Dez. · ZT 24</div><h1>Messwerte</h1></div>'
        '<div class=s><div class=k>Aufwachtemperatur</div><div class=tv><span>−</span><b>36,58°</b><span>+</span></div><div class=m style="font-size:12px;text-align:center">gemessen 6:40 · vor dem Aufstehen</div></div>'
        '<div class=s><div class=k>LH-Test</div><div class=st><div class=x><i></i>keiner</div><div><i style="box-shadow:inset 46px 0 0 -42px var(--fg)"></i>negativ</div><div><i style="box-shadow:inset 46px 0 0 -42px var(--fg),inset 26px 0 0 -22px var(--fg)"></i>positiv</div></div></div>'
        '<div class=s><div class=k>Zervixschleim</div><div class=sc><span>trocken</span><span class=x>cremig</span><span>wässrig</span><span>wie Eiweiß</span></div></div>'
        '<div class=s><div class=k>Sex</div><div class=st><div class=x>nein</div><div>ja</div></div></div>'
        '<div class=sv>Messwerte speichern</div>')))

# ---------------------------------------------------------------- KALENDER
kal = []
days = [dt.date(2026, 11, 30) + dt.timedelta(i) for i in range(35)]


def kind(d):
    if d.month != 12:
        return "x"
    n = d.day
    if n == 14:
        return "t"
    if n in (4, 31):
        return "o"
    if 1 <= n <= 3 or 26 <= n <= 30:
        return "f"
    if 18 <= n <= 22:
        return "pp"
    return ""


g = "".join('<div class=%s><i>%d</i></div>' % (kind(d) or "n", d.day) for d in days)
kal.append(dict(
    name="So macht es der Marktführer: Monatsraster mit Punkten",
    text="Nachzeichnung: Monatsraster mit runden Tagen, Periode gestrichelt rot, fruchtbare Tage farbig, Eisprung umrandet, runder Knopf „Periode bearbeiten“ darunter, Tageskarte unten.",
    marke="marktfuehrer",
    html=page(
        ".mh{display:flex;justify-content:space-between;padding:6px 22px;font-size:19px;font-weight:700}"
        ".wd,.gd{display:grid;grid-template-columns:repeat(7,1fr);padding:0 12px;text-align:center}.wd{font-size:12px;color:var(--mute);margin-top:10px}"
        ".gd div{height:54px;display:flex;align-items:center;justify-content:center}.gd i{font-style:normal;width:40px;height:40px;line-height:38px;border-radius:50%;font-size:16px}"
        ".pp i{border:2px dashed var(--ac);color:var(--ac)}.f i{color:var(--ac2);font-weight:700}.o i{border:2px solid var(--ac2);color:var(--ac2);font-weight:700}.t i{background:var(--fg);color:var(--bg)}.x i{color:var(--mute);opacity:.5}"
        ".eb{margin:16px auto 0;width:230px;text-align:center;background:var(--ac);color:var(--on-ac);border-radius:30px;padding:14px;font-weight:700}"
        ".cd{margin:20px 16px 0;background:var(--card);border:1px solid var(--line);border-radius:16px;padding:16px}.cd b{font-size:17px}",
        '<div class=mh><span>‹</span><span>Dezember 2026</span><span>›</span></div><div class=wd><span>Mo</span><span>Di</span><span>Mi</span><span>Do</span><span>Fr</span><span>Sa</span><span>So</span></div>'
        '<div class=gd>' + g + '</div><div class=eb>Periode bearbeiten</div>'
        '<div class=cd><b>14. Dezember · Zyklustag 24</b><div class=m style="margin-top:6px">Geringe Chance, schwanger zu werden</div><div style="margin-top:12px;color:var(--ac);font-weight:700">+ Symptome eintragen</div></div>',
        "Kalender", flo=True)))


def kc(d):
    k = kind(d)
    cls = {"pp": "c p", "f": "c f", "o": "c f o", "t": "c t", "x": "c x"}.get(k, "c")
    if d.day in (2, 8, 12, 13) and d.month == 12:
        cls += " e"
    return '<div class="%s"><b>%d</b></div>' % (cls, d.day)


kw = ""
for w in range(5):
    kw += '<div class=wr><span class=kn>%d</span>%s</div>' % (49 + w, "".join(kc(d) for d in days[w * 7:w * 7 + 7]))
kal.append(dict(
    name="Wochenzeilen mit durchgehenden Bändern",
    text="Statt runder Punkte zeigt jede Kalenderwoche durchgehende Bänder (Periode schraffiert, fruchtbar als Linie), Monatsreiter am Rand, Vorausschau als Tabelle darunter und „Periode ändern“ als Textknopf oben.",
    marke="empfehlung",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    html=page(
        ".hd{display:flex;justify-content:space-between;align-items:flex-end;padding:0 18px 8px}.hd h1{font:900 66px/.9 var(--font-head)}.hd a{color:var(--ac);font-weight:800;text-decoration:underline;font-size:14px;padding-bottom:6px}"
        ".rg{position:absolute;right:0;top:146px;width:24px}.rg span{display:block;height:84px;writing-mode:vertical-rl;text-align:center;font-size:10px;font-weight:800;letter-spacing:.14em;border:1.5px solid var(--line);border-right:0;margin-bottom:4px;color:var(--mute)}.rg .on{background:var(--fg);color:var(--bg)}"
        ".wd{display:flex;padding-left:34px;font-size:10px;font-weight:800;letter-spacing:.1em;color:var(--mute)}.wd span{width:44px;padding-left:5px}"
        ".wr{display:flex;border-top:1px solid var(--line);height:68px;margin-right:30px}.wr:last-child{border-bottom:2px solid var(--line)}.kn{width:34px;padding:8px 0 0 16px;font-size:10px;color:var(--mute);font-weight:700}"
        ".c{width:44px;position:relative;border-left:1px solid var(--line);padding:5px 0 0 5px}.c b{font:800 22px/1 var(--font-head)}.x b{opacity:.3}"
        ".t b{background:var(--fg);color:var(--bg);padding:1px 4px}.f:after{content:'';position:absolute;left:0;right:0;bottom:12px;height:6px;background:var(--ac2)}"
        ".p:after{content:'';position:absolute;left:0;right:0;bottom:8px;height:18px;background:" + HATCH + ";border-top:2px solid var(--ac);border-bottom:2px solid var(--ac)}"
        ".o:before{content:'';position:absolute;right:5px;top:6px;width:10px;height:10px;border-radius:50%;background:var(--ac3)}.e b:after{content:'·';color:var(--ac)}"
        ".vs{margin:16px 48px 0 18px}.vs div{display:flex;justify-content:space-between;padding:8px 0;border-bottom:1px solid var(--line)}.vs i{display:inline-block;width:22px;height:10px;margin-right:8px}"
        ".nt{margin:12px 18px 0;font-size:13px}",
        '<div class=hd><div><div class="k m">2026</div><h1>Dezember</h1></div><a>Periode ändern</a></div>'
        '<div class=rg><span>NOV</span><span class=on>DEZ</span><span>JAN</span></div>'
        '<div class=wd><span>MO</span><span>DI</span><span>MI</span><span>DO</span><span>FR</span><span>SA</span><span>SO</span></div>' + kw +
        '<div class=vs><div class="k m" style="border:0;padding-bottom:2px">Vorausschau · geschätzt</div>'
        '<div><span><i style="background:' + HATCH + ';border:1.5px solid var(--ac)"></i>Periode</span><b>ca. 18.–22. Dez.</b></div>'
        '<div><span><i style="background:var(--ac2);height:5px"></i>fruchtbar</span><b>ca. 26.–31. Dez.</b></div>'
        '<div><span><i style="background:var(--ac3);border-radius:50%;width:10px;margin:0 20px 0 6px"></i>Eisprung</span><b>ca. 31. Dez.</b></div></div>'
        '<div class="nt m">Mo 14. · ZT 24 · Brustspannen, gereizt. Nicht zur Verhütung.</div>',
        "Kalender")))

# Halbjahr als Streifen
starts = [dt.date(2026, 7, 3), dt.date(2026, 7, 30), dt.date(2026, 8, 28), dt.date(2026, 9, 27), dt.date(2026, 10, 24), dt.date(2026, 11, 21), dt.date(2026, 12, 18)]
plen = [5, 4, 6, 5, 5, 5, 5]


def hk(d):
    for i, s in enumerate(starts):
        o = (d - s).days
        if 0 <= o < plen[i]:
            return "h" if i == 6 else "a"
        if o == 13:
            return "o"
        if 8 <= o <= 12 and d > dt.date(2026, 6, 1):
            return "f"
    return ""


hr = ""
for m, lab in zip(range(7, 13), ["Jul", "Aug", "Sep", "Okt", "Nov", "Dez"]):
    nd = (dt.date(2026 + (m == 12), m % 12 + 1, 1) - dt.date(2026, m, 1)).days
    cs = "".join('<i class="%s"></i>' % (hk(dt.date(2026, m, d)) + (" t" if (m, d) == (12, 14) else "")) for d in range(1, nd + 1))
    hr += '<div class=mr><b>%s</b><div class=cl>%s</div></div>' % (lab, cs)
kal.append(dict(
    name="Halbjahr als Monatsstreifen",
    text="Statt eines Monatsrasters sechs Monate als waagrechte Tagesstreifen untereinander: Regelmäßigkeit und Vorausschau sind auf einen Blick vergleichbar.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    html=page(
        ".hd{padding:4px 18px 12px}.hd h1{font:900 54px/.95 var(--font-head)}.mr{display:flex;align-items:center;height:54px;border-top:1px solid var(--line);padding:0 12px 0 18px}"
        ".mr b{width:40px;font-size:13px}.cl{display:flex;gap:1px}.cl i{width:9px;height:28px;background:var(--card);border:1px solid var(--line)}.cl .a{background:var(--ac);border-color:var(--ac)}"
        ".cl .h{background:" + HATCH + ";border-color:var(--ac)}.cl .f{background:var(--ac2);border-color:var(--ac2);height:14px}.cl .o{background:var(--ac3);border-color:var(--ac3)}.cl .t{outline:2px solid var(--fg);outline-offset:1px}"
        ".sc{display:flex;justify-content:space-between;padding:4px 12px 0 58px;font-size:10px;color:var(--mute)}"
        ".dt{margin:18px 18px 0;border-top:2px solid var(--line);padding-top:12px}.dt h2{font:900 30px/1 var(--font-head);margin-top:4px}",
        '<div class=hd><div class="k m">Juli – Dezember 2026</div><h1>Halbjahr</h1></div><div class=sc><span>1.</span><span>10.</span><span>20.</span><span>31.</span></div>' + hr +
        '<div class=dt><div class="k m">Ausgewählt</div><h2>Mo 14. Dez. · Zyklustag 24</h2><p class=m style="margin-top:6px">Periode ca. 18.–22. Dez. (schraffiert, geschätzt) · Brustspannen, gereizt</p></div>',
        "Kalender")))

ag = [("18", "Dez", "Periode erwartet", "ca. 18.–22. · geschätzt · Erinnerung am 16.", "a"),
      ("26", "Dez", "Fruchtbare Tage", "ca. 26.–31. · geschätzt", "b"),
      ("31", "Dez", "Eisprung", "geschätzt, nicht zur Verhütung", "c"),
      ("15", "Jan", "Periode erwartet", "ca. 15.–19. · unsicherer, 2 Zyklen voraus", "a")]
al = "".join('<div class=it><div class=dd><b>%s</b>%s</div><div class="tx %s"><b>%s</b><span class=m>%s</span></div></div>' % (x[0], x[1], x[4], x[2], x[3]) for x in ag)
kal.append(dict(
    name="Was kommt: Terminliste",
    text="Statt Monatsraster eine Terminliste der nächsten Ereignisse mit großen Datumsziffern und rückblickend die letzten Perioden; das Raster gibt es nur auf Wunsch.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
    html=page(
        ".hd{display:flex;justify-content:space-between;align-items:flex-end;padding:4px 18px 12px;border-bottom:3px solid var(--line)}.hd h1{font:900 54px/.9 var(--font-head)}"
        ".it{display:flex;border-bottom:1px solid var(--line);min-height:92px}.dd{width:92px;padding:12px 0 0 18px;font-size:12px;font-weight:700;color:var(--mute);text-transform:uppercase}.dd b{display:block;font:900 46px/1 var(--font-head);color:var(--fg)}"
        ".tx{flex:1;padding:16px 16px 0;border-left:6px solid}.tx b{display:block;font-size:18px}.tx span{font-size:14px}.a{border-color:var(--ac)}.b{border-color:var(--ac2)}.c{border-color:var(--ac3)}"
        ".pa{padding:16px 18px 6px}.pr{display:flex;justify-content:space-between;padding:8px 18px;font-size:14px;border-bottom:1px solid var(--line)}",
        '<div class=hd><h1>Was kommt</h1><span style="color:var(--ac2);font-weight:700">Monat ▦</span></div>' + al +
        '<div class="pa k m">Zurückliegend</div><div class=pr><span>21. Nov. · Periode</span><span class=m>5 Tage</span></div><div class=pr><span>24. Okt. · Periode</span><span class=m>5 Tage</span></div>',
        "Kalender")))

cols = ""
for i in range(14):
    d = 14 + i
    n = d if d <= 31 else d - 31
    c, h = "", 60
    if 18 <= n <= 22:
        c, h = "p", 250
    elif 26 <= n <= 30:
        c, h = "f", 90 + (n - 26) * 30
    elif n == 31:
        c, h = "o", 230
    cols += '<div class="cc %s%s"><i style="height:%dpx"></i><b>%d</b></div>' % (c, " t" if n == 14 else "", h, n)
kal.append(dict(
    name="Zwei Wochen als Säulen",
    text="Statt Monatsraster die nächsten 14 Tage als hohe Säulen wie bei einer Wettervorhersage, darunter der gewählte Tag mit seinen Einträgen.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
    html=page(
        ".hd{padding:4px 18px 0}.hd h1{font:900 50px/.95 var(--font-head)}.cw{display:flex;align-items:flex-end;gap:3px;height:300px;margin:18px 16px 0;border-bottom:2px solid var(--line)}"
        ".cc{flex:1;position:relative;height:100%;display:flex;align-items:flex-end}.cc i{display:block;width:100%;background:var(--card);border:1.5px solid var(--line);border-bottom:0;border-radius:var(--radius) var(--radius) 0 0}"
        ".cc b{position:absolute;bottom:-24px;left:0;right:0;text-align:center;font-size:12px}.p i{background:" + HATCH + ";border-color:var(--ac)}.f i{background:var(--ac2);border-color:var(--ac2)}.o i{background:var(--ac3);border-color:var(--ac3)}"
        ".t i{background:var(--fg)}.t b{font-weight:900}.lg{margin:34px 18px 0;font-size:12px}"
        ".dt{margin:16px 18px 0;border-top:2px solid var(--line);padding-top:12px}.dt b{font-size:20px}",
        '<div class=hd><div class="k m">Nächste 14 Tage · geschätzt</div><h1>14.–27. Dez.</h1></div><div class=cw>' + cols + '</div>'
        '<div class="lg m">hoch = Periode erwartet · Farbe = fruchtbar (Chance steigt) · nicht zur Verhütung</div>'
        '<div class=dt><b>Heute, Mo 14. · ZT 24</b><p class=m style="margin-top:6px">Brustspannen, gereizt · 36,58 °C</p></div>',
        "Kalender")))

# ---------------------------------------------------------------- VERLAUF
ver = []
cyc = [("Aktueller Zyklus: 24 Tage", "Beginn 21. Nov.", 24, 5), ("28 Tage", "24. Okt. – 20. Nov.", 28, 5), ("27 Tage", "27. Sep. – 23. Okt.", 27, 5),
       ("30 Tage", "28. Aug. – 26. Sep.", 30, 6), ("29 Tage", "30. Juli – 27. Aug.", 29, 4)]


def dots(n, p):
    return "".join('<i class=%s></i>' % ("a" if i < p else ("b" if 8 <= i <= 13 else "n")) for i in range(n))


vl = "".join('<div class=cy><b>%s</b><span class=m>%s</span><div class=dt>%s</div></div>' % (t, s, dots(n, p)) for t, s, n, p in cyc)
ver.append(dict(
    name="So macht es der Marktführer: Zyklusverlauf mit Punktreihen",
    text="Nachzeichnung: zwei Durchschnittswerte mit „Normal“ oben, darunter je Zyklus eine Punktreihe mit Länge und Datum.",
    marke="marktfuehrer",
    html=page(
        ".t{padding:6px 20px;font-size:26px;font-weight:800}.sm{display:flex;gap:10px;padding:6px 16px}.sm div{flex:1;background:var(--card);border:1px solid var(--line);border-radius:14px;padding:12px;font-size:12px;color:var(--mute)}"
        ".sm b{display:block;font-size:24px;color:var(--fg);margin:4px 0}.sm span{color:var(--ac2);font-weight:700}"
        ".cy{padding:14px 20px;border-bottom:1px solid var(--line)}.cy b{display:block;font-size:16px}.cy span{font-size:13px}.dt{display:flex;gap:3px;margin-top:8px}"
        ".dt i{width:8px;height:8px;border-radius:50%}.dt .a{background:var(--ac)}.dt .b{background:var(--ac2)}.dt .n{background:var(--mute);opacity:.35}",
        '<div class=t>Zyklusverlauf</div><div class=sm><div>Durchschnittliche Zykluslänge<b>28 Tage</b><span>✓ Normal</span></div><div>Durchschnittliche Periodenlänge<b>5 Tage</b><span>✓ Normal</span></div></div>' + vl,
        "Verlauf", flo=True)))

mx = ""
mrows = [("21. Nov.", 24, 5, True), ("24. Okt.", 28, 5, False), ("27. Sep.", 27, 5, False), ("28. Aug.", 30, 6, False), ("30. Juli", 29, 4, False), ("3. Juli", 27, 5, False)]
for lab, n, p, cur in mrows:
    cs = "".join('<i class=%s></i>' % ("a" if i < p else ("o" if i == 13 else ("f" if 8 <= i <= 12 else ("n" if i < n else "z")))) for i in range(30))
    mx += '<div class=mr><span class=ml>%s</span><div class=cl>%s</div><b>%s</b></div>' % (lab, cs, ("%d…" % n) if cur else n)


def tally(k):
    s = ""
    for i in range(k):
        g, j = divmod(i, 5)
        x = g * 34 + j * 6
        s += '<path d="M%d 2V22"/>' % x if j < 4 else '<path d="M%d 18L%d 6"/>' % (g * 34 - 3, g * 34 + 23)
    return '<svg width=80 height=24 style="stroke:var(--ac);stroke-width:2.4">' + s + '</svg>'


tl = "".join('<div class=tr><span>%s</span>%s<b>%d von 6</b></div>' % (t, tally(k), k) for t, k in [("Kopfschmerz", 5), ("Brustspannen", 4), ("Heißhunger", 3)])
ver.append(dict(
    name="Zyklen als Rapport mit Strichliste",
    text="Statt Punktreihen und „Normal“-Kacheln ein Satz in Worten, alle Zyklen bündig ab Tag 1 als Raster mit markierter üblicher Spanne, eine Strichliste wiederkehrender Beschwerden und der Bericht als Abrisszettel.",
    marke="empfehlung",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
    html=page(
        ".t{padding:4px 20px 0}.t h1{font:900 68px/.88 var(--font-head);margin-top:6px}.t p{font-size:16px;margin-top:10px;max-width:330px}"
        ".mx{position:relative;margin:34px 0 0;padding:0 14px 0 18px}.mr{display:flex;align-items:center;height:26px}.ml{width:64px;font-size:12px;color:var(--mute)}"
        ".cl{display:flex;gap:1px}.cl i{width:8px;height:16px}.cl .a{background:var(--ac)}.cl .f{background:var(--ac2)}.cl .o{background:var(--ac3)}.cl .n{background:var(--fg);opacity:.16}.cl .z{border:1px dashed var(--line);opacity:.4}"
        ".mr b{font:900 22px/1 var(--font-head);margin-left:12px}.sp{position:absolute;top:-16px;bottom:0;left:316px;width:36px;border-left:2px dashed var(--fg);border-right:2px dashed var(--fg)}"
        ".sp span{position:absolute;top:-2px;left:-80px;font-size:10px;font-weight:700;width:76px;text-align:right}"
        ".tb2{margin:22px 18px 0;border-top:2px solid var(--line);padding-top:10px}.tr{display:flex;align-items:center;gap:12px;padding:6px 0;font-size:15px}.tr span{width:120px}.tr b{margin-left:auto}"
        ".tk{position:absolute;left:18px;right:18px;bottom:100px;border:2px dashed var(--line);border-radius:var(--radius);padding:14px 18px;display:flex;justify-content:space-between;font-weight:800;font-size:15px;white-space:nowrap}"
        ".tk:before,.tk:after{content:'';position:absolute;top:50%;width:16px;height:16px;margin-top:-8px;border-radius:50%;background:var(--bg);border:2px dashed var(--line)}.tk:before{left:-10px}.tk:after{right:-10px}",
        '<div class=t><div class="k m">Verlauf · letzte 6 Zyklen</div><h1>Regelmäßig.</h1><p>Deine Zyklen dauern 27 bis 30 Tage, im Schnitt 28. Die Periode meist 5 Tage.</p></div>'
        '<div class=mx><div class=sp><span>üblich 27–30</span></div>' + mx + '</div>'
        '<div class=tb2><div class="k m">Notiert an Tag 24–28 vor der Periode</div>' + tl + '</div>'
        '<div class=tk><span>Bericht für die Frauenärztin</span><span class=m>PDF →</span></div>',
        "Verlauf")))

L = [29, 28, 31, 27, 28, 28, 27, 29, 30, 27, 28]
pt = "".join('<circle cx=%d cy=%d r=6 style="fill:var(--ac)"/>' % (24 + i * 30, 200 - (v - 24) * 20) for i, v in enumerate(L))
ln = " ".join("%d,%d" % (24 + i * 30, 200 - (v - 24) * 20) for i, v in enumerate(L))
ver.append(dict(
    name="Zykluslänge als Punktkurve über ein Jahr",
    text="Statt Punktreihen je Zyklus eine Jahreskurve der Zykluslänge mit schraffierter eigener Spanne und den Kennzahlen als Satz, Bericht als breiter Knopf.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    html=page(
        ".t{padding:4px 20px 0}.t h1{font:900 50px/.95 var(--font-head)}.ch{margin:16px 10px 0}"
        ".s{margin:10px 20px 0;font-size:16px;border-top:2px solid var(--line);padding-top:12px}.s b{font:900 30px/1 var(--font-head);color:var(--ac)}"
        ".bt{position:absolute;left:20px;right:20px;bottom:100px;border:2px solid var(--fg);border-radius:var(--radius);padding:15px;text-align:center;font-weight:800}",
        '<div class=t><div class="k m">Zykluslänge · Jan.–Nov. 2026</div><h1>Ein Jahr</h1></div>'
        '<svg class=ch width=370 height=230 style="font:11px var(--font)"><defs><pattern id=hh width=6 height=6 patternUnits=userSpaceOnUse patternTransform="rotate(45)"><path d="M0 0V6" style="stroke:var(--ac2)" stroke-width=1.5 /></pattern></defs>'
        '<rect x=0 y=60 width=370 height=80 fill=url(#hh) /><polyline points="' + ln + '" fill=none style="stroke:var(--fg)" stroke-width=1.5 />' + pt +
        '<g style="fill:var(--mute)"><text x=0 y=56>31 Tage</text><text x=0 y=154>27 Tage</text><text x=14 y=226>Jan</text><text x=320 y=226>Nov</text></g></svg>'
        '<div class=s><b>28</b> Tage im Schnitt · <b>27–31</b> Spanne<br><span class=m>Periode im Schnitt 5 Tage · 11 Zyklen</span></div>'
        '<div class=bt>Bericht für die Frauenärztin (PDF)</div>',
        "Verlauf")))

led = [("21.11.", "läuft · 24", "5", "Brustspannen"), ("24.10.", "28", "5", "Kopfschmerz"), ("27.09.", "27", "5", "–"), ("28.08.", "30", "6", "Krämpfe stark"),
       ("30.07.", "29", "4", "Urlaub"), ("03.07.", "27", "5", "–"), ("05.06.", "28", "5", "Kopfschmerz")]
lr = "".join('<tr><td>%s</td><td>%s</td><td>%s</td><td class=m>%s</td></tr>' % r for r in led)
ver.append(dict(
    name="Kontobuch-Tabelle",
    text="Statt Punktreihen eine nüchterne Tabelle wie ein Kontobuch (Beginn, Länge, Periode, Notiz) mit Summenzeile; der Bericht als Textknopf oben rechts.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="gleich"),
    html=page(
        ".hd{display:flex;justify-content:space-between;align-items:flex-end;padding:4px 18px 12px}.hd h1{font:900 54px/.9 var(--font-head)}.hd a{color:var(--ac2);font-weight:800}"
        "table{width:100%;border-collapse:collapse;font-size:15px}th{font-size:10px;letter-spacing:.1em;text-transform:uppercase;text-align:left;padding:8px 0 8px 18px;border-top:3px double var(--line);border-bottom:1px solid var(--line)}"
        "td{padding:13px 0 13px 18px;border-bottom:1px solid var(--line)}td:nth-child(2),td:nth-child(3){font-weight:700}"
        ".sm td{border-top:3px double var(--line);border-bottom:0;font:900 26px/1 var(--font-head)}",
        '<div class=hd><h1>Verlauf</h1><a>PDF für Ärztin ↗</a></div>'
        '<table><tr><th>Beginn</th><th>Zyklus</th><th>Periode</th><th>Notiz</th></tr>' + lr +
        '<tr class=sm><td>Ø</td><td>28</td><td>5</td><td></td></tr></table>',
        "Verlauf")))

tp = [36.42, 36.38, 36.45, 36.40, 36.36, 36.41, 36.39, 36.44, 36.37, 36.40, 36.43, 36.35, 36.33, 36.38, 36.62, 36.70, 36.68, 36.74, 36.71, 36.69, 36.75, 36.72, 36.66, 36.58]
tpl = " ".join("%.0f,%.0f" % (14 + i * 14.6, 240 - (v - 36.2) * 360) for i, v in enumerate(tp))
ver.append(dict(
    name="Temperaturkurve des laufenden Zyklus",
    text="Statt Zyklusliste die Aufwachtemperatur des laufenden Zyklus mit Hilfslinie, LH-Test-Markierung und dem vermuteten Eisprung, für Paare mit Kinderwunsch.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="gleich", e="anders", f="anders"),
    html=page(
        ".t{padding:4px 20px 0}.t h1{font:900 48px/.95 var(--font-head)}.ch{margin:14px 10px 0}.s{margin:6px 20px 0;font-size:15px}.s b{color:var(--ac2)}"
        ".li{margin:16px 20px 0;border-top:2px solid var(--line)}.li div{display:flex;justify-content:space-between;padding:9px 0;border-bottom:1px solid var(--line);font-size:14px}",
        '<div class=t><div class="k m">Zyklus seit 21. Nov. · Tag 1–24</div><h1>Temperatur</h1></div>'
        '<svg class=ch width=370 height=270 style="font:11px var(--font)"><path d="M0 132H370" style="stroke:var(--ac2)" stroke-dasharray="6 4" stroke-width=1.5 />'
        '<path d="M219 10V260" style="stroke:var(--ac3)" stroke-width=10 opacity=.35 /><polyline points="' + tpl + '" fill=none style="stroke:var(--fg)" stroke-width=2.2 />'
        '<path d="M190 262l6-12 6 12z" style="fill:var(--ac)"/><g style="fill:var(--mute)"><text x=4 y=126>36,50 °C Hilfslinie</text><text x=160 y=24>Eisprung vermutl. Tag 14</text><text x=150 y=258>LH+</text></g></svg>'
        '<div class=s>Anstieg seit <b>Tag 15</b> – passt zu einem Eisprung um Tag 14 (geschätzt, keine Diagnose).</div>'
        '<div class=li><div><span>Höchster Wert</span><b>36,75 °C · Tag 21</b></div><div><span>LH-Test positiv</span><b>Tag 13 · 3. Dez.</b></div></div>',
        "Verlauf")))

# ---------------------------------------------------------------- ICH
ich = []
fr = [("Mein Ziel", "Zyklus verfolgen", "a"), ("Erinnerungen", "", "b"), ("Grafiken und Berichte", "", "c"), ("Zyklus- und Periodenlänge", "28 · 5", "a"),
      ("Sprache", "Deutsch", "b"), ("Datenschutz", "", "c"), ("Hilfe", "", "d")]
fl2 = "".join('<div class=r><i class=%s></i><span>%s</span><span class=m>%s ›</span></div>' % (c, t, v) for t, v, c in fr)
ich.append(dict(
    name="So macht es der Marktführer: Profil mit Symbolzeilen",
    text="Nachzeichnung: Bild und Name oben, Premium-Werbefläche, dann Liste mit Symbol im farbigen Kreis vor jeder Zeile.",
    marke="marktfuehrer",
    html=page(
        ".pf{display:flex;align-items:center;gap:14px;padding:10px 20px}.pf i{width:64px;height:64px;border-radius:50%;background:var(--card);border:1px solid var(--line)}.pf b{font-size:22px;display:block}"
        ".pm{margin:10px 16px;background:var(--ac);color:var(--on-ac);border-radius:16px;padding:18px;font-weight:700;font-size:17px}.pm span{display:inline-block;margin-top:10px;background:var(--card);color:var(--fg);border-radius:20px;padding:8px 16px;font-size:14px}"
        ".r{display:flex;align-items:center;gap:14px;padding:12px 20px;border-bottom:1px solid var(--line)}.r span:nth-child(2){flex:1}.r i{width:34px;height:34px;border-radius:50%}"
        ".a{background:var(--ac)}.b{background:var(--ac2)}.c{background:var(--ac3)}.d{background:var(--mute)}",
        '<div class=pf><i></i><div><b>Anna</b><span class=m>Konto und Profil ›</span></div></div>'
        '<div class=pm>Premium 7 Tage kostenlos testen<br><span>Jetzt testen</span></div>' + fl2,
        "Ich", flo=True)))

SW = (".sw{width:48px;height:28px;border:2px solid var(--line);border-radius:var(--radius);position:relative;flex:none}"
      ".sw:after{content:'';position:absolute;top:3px;left:3px;width:18px;height:18px;background:var(--mute);border-radius:var(--radius)}"
      ".sw.on{background:var(--ac2);border-color:var(--ac2)}.sw.on:after{left:23px;background:var(--bg)}")
ich.append(dict(
    name="Karteikarte ohne Symbole",
    text="Statt Symbolzeilen und Werbefläche eine Karteikarte mit Fragen links und Einstellungen direkt rechts (Ziel, Längen, Schalter), ohne Unterseiten, und der Hinweis „nur auf diesem iPhone“ als Stempel.",
    marke="empfehlung",
    abstand=dict(a="anders", b="anders", c="gleich", d="anders", e="anders", f="anders"),
    html=page(
        SW + ".hd{display:flex;justify-content:space-between;align-items:flex-start;padding:0 18px 8px}.hd h1{font:900 78px/.85 var(--font-head)}"
        ".st{border:2px solid var(--ac2);color:var(--ac2);font-size:11px;font-weight:800;letter-spacing:.08em;padding:6px 8px;transform:rotate(4deg);margin-top:12px;text-align:center;border-radius:var(--radius)}"
        ".sc{display:flex;border-top:2px solid var(--line);padding:12px 18px 12px 0}.sc>.l{width:100px;padding-left:18px;font-size:10.5px;font-weight:800;letter-spacing:.1em;text-transform:uppercase;padding-top:3px}"
        ".sc>.c{flex:1}.ln{display:flex;align-items:center;justify-content:space-between;gap:10px;min-height:32px}.ln+.ln{margin-top:6px}"
        ".sg{display:flex;border:2px solid var(--line);border-radius:var(--radius)}.sg span{flex:1;text-align:center;padding:8px 2px;font-size:13px;font-weight:700}.sg .x{background:var(--fg);color:var(--bg)}"
        ".pm{display:flex;gap:4px}.pm span{width:32px;height:32px;border:1.5px solid var(--line);border-radius:var(--radius);text-align:center;line-height:28px;font-size:18px}"
        ".n{font:900 26px/1 var(--font-head)}.sm{font-size:12px;color:var(--mute)}.bt{border:2px solid var(--fg);border-radius:var(--radius);padding:8px 12px;font-weight:800;font-size:14px}",
        '<div class=hd><h1>Ich</h1><div class=st>NUR AUF<br>DIESEM IPHONE</div></div>'
        '<div class=sc><div class=l>Ziel</div><div class=c><div class=sg><span class=x>Zyklus verfolgen</span><span>Schwanger werden</span></div></div></div>'
        '<div class=sc><div class=l>Üblich</div><div class=c><div class=ln><span>Zyklus <b class=n>28</b> Tage</span><div class=pm><span>−</span><span>+</span></div></div><div class=ln><span>Periode <b class=n>5</b> Tage</span><div class=pm><span>−</span><span>+</span></div></div><div class=sm>aus 6 Zyklen berechnet</div></div></div>'
        '<div class=sc><div class=l>Anzeige</div><div class=c><div class=ln><span>Fruchtbare Tage (geschätzt)</span><i class="sw on"></i></div><div class=sm>Nur eine Schätzung. Nicht zur Verhütung.</div></div></div>'
        '<div class=sc><div class=l>Erinnern</div><div class=c><div class=ln><span>Periode kommt bald<br><span class=sm>2 Tage vorher · 9:00</span></span><i class="sw on"></i></div><div class=ln><span>Temperatur messen<br><span class=sm>täglich · 6:30</span></span><i class=sw></i></div></div></div>'
        '<div class=sc><div class=l>Bericht</div><div class=c><div class=ln><span>Für die Frauenärztin</span><span class=bt>PDF erstellen</span></div></div></div>'
        '<div class=sc><div class=l>Sprache</div><div class=c><div class=ln><span>Deutsch</span><span class=m>ändern ›</span></div></div></div>'
        '<div class=sc><div class=l>Daten</div><div class=c><div class=ln><span class=sm>Sichern · Übertragen · Alles löschen</span></div></div></div>',
        "Ich")))


def grp(title, rows):
    return '<div class=gt>%s</div><div class=g>%s</div>' % (title, "".join('<div class=r><span>%s</span>%s</div>' % r for r in rows))


ich.append(dict(
    name="Gruppierte Liste wie in den iPhone-Einstellungen",
    text="Statt Bild, Werbefläche und Symbolkreisen gruppierte Einstellungen wie in Apples eigener Einstellungen-App, Schalter direkt in der Zeile, keine Symbole.",
    marke="",
    abstand=dict(a="anders", b="anders", c="gleich", d="gleich", e="anders", f="gleich"),
    html=page(
        SW + ".t{padding:4px 20px 6px;font:900 44px/1 var(--font-head)}.gt{padding:14px 34px 6px;font-size:12px;color:var(--mute);text-transform:uppercase;letter-spacing:.06em}"
        ".g{margin:0 16px;background:var(--card);border-radius:var(--radius);border:1px solid var(--line)}.r{display:flex;justify-content:space-between;align-items:center;padding:0 16px;height:46px}.r+.r{border-top:1px solid var(--line)}",
        '<div class=t>Ich</div>' +
        grp("Zyklus", [("Ziel", "<span class=m>Zyklus verfolgen ›</span>"), ("Übliche Länge", "<span class=m>28 / 5 Tage ›</span>"), ("Fruchtbare Tage (geschätzt)", "<i class='sw on'></i>")]) +
        grp("Erinnerungen", [("Periode kommt bald", "<i class='sw on'></i>"), ("Temperatur messen", "<i class=sw></i>")]) +
        grp("Bericht und Daten", [("Bericht für die Frauenärztin", "<span class=m>PDF ›</span>"), ("Sichern und löschen", "<span class=m>›</span>")]) +
        grp("App", [("Sprache", "<span class=m>Deutsch ›</span>"), ("Zyklusbuch Plus", "<span class=m>›</span>")]) +
        '<div class=gt style="text-transform:none">Alle Daten bleiben auf diesem iPhone. Nicht zur Verhütung.</div>',
        "Ich")))

ich.append(dict(
    name="Reiter oben: Zyklus, Erinnern, Bericht, App",
    text="Statt einer langen Liste vier Reiter oben; der Reiter „Zyklus“ zeigt Ziel als große Auswahl und die Längen mit großen Plus/Minus-Knöpfen.",
    marke="",
    abstand=dict(a="anders", b="anders", c="gleich", d="anders", e="anders", f="anders"),
    html=page(
        SW + ".t{padding:4px 18px 10px;font:900 44px/1 var(--font-head)}.rt{display:flex;margin:0 18px;border-bottom:2px solid var(--line)}"
        ".rt span{flex:1;text-align:center;padding:10px 0;font-size:14px;font-weight:700;color:var(--mute)}.rt .on{color:var(--fg);border:2px solid var(--line);border-bottom:0;border-radius:var(--radius) var(--radius) 0 0;background:var(--card);margin-bottom:-2px}"
        ".b{padding:20px 18px 0}.op{border:2px solid var(--line);border-radius:var(--radius);padding:16px;margin-top:10px;font-size:18px;font-weight:800;display:flex;justify-content:space-between}"
        ".op.x{background:var(--fg);color:var(--bg)}.op small{font:400 13px var(--font);display:block;margin-top:4px;opacity:.75}"
        ".lv{display:flex;align-items:center;justify-content:space-between;padding:14px 0;border-bottom:1px solid var(--line)}.lv b{font:900 44px/1 var(--font-head)}"
        ".lv span.q{width:52px;height:52px;border:2px solid var(--line);border-radius:var(--radius);text-align:center;line-height:46px;font-size:26px}",
        '<div class=t>Ich</div><div class=rt><span class=on>Zyklus</span><span>Erinnern</span><span>Bericht</span><span>App</span></div>'
        '<div class=b><div class="k m">Mein Ziel</div><div class="op x"><span>Zyklus verfolgen<small>Periode und Beschwerden im Blick</small></span>✓</div>'
        '<div class=op><span>Schwanger werden<small>fruchtbare Tage, Temperatur, LH-Test</small></span></div>'
        '<div class="k m" style="margin-top:22px">Übliche Längen</div>'
        '<div class=lv><span class=q>−</span><div style="text-align:center"><b>28</b><div class=m>Tage Zyklus</div></div><span class=q>+</span></div>'
        '<div class=lv><span class=q>−</span><div style="text-align:center"><b>5</b><div class=m>Tage Periode</div></div><span class=q>+</span></div>'
        '<div class=lv style="border:0"><span>Fruchtbare Tage (geschätzt)</span><i class="sw on"></i></div></div>',
        "Ich")))

ich.append(dict(
    name="Steckbrief mit Bericht-Vorschau",
    text="Statt Symbolliste ein Steckbrief der eigenen Werte zum direkten Ändern und eine sichtbare Vorschau des Arztberichts als Hauptelement; Einstellungen als Textzeile unten.",
    marke="",
    abstand=dict(a="anders", b="anders", c="anders", d="anders", e="anders", f="anders"),
    html=page(
        ".t{padding:4px 18px 8px;font:900 44px/1 var(--font-head)}.dl{margin:0 18px;border-top:3px solid var(--line)}.dl div{display:flex;align-items:baseline;justify-content:space-between;padding:10px 0;border-bottom:1px solid var(--line)}"
        ".dl b{font:900 24px/1 var(--font-head)}.dl a{color:var(--ac2);font-size:13px;font-weight:700}"
        ".rp{margin:20px 18px 0;display:flex;gap:16px;align-items:flex-start}.sh{width:130px;height:176px;border:1.5px solid var(--line);background:var(--card);padding:10px;transform:rotate(-3deg)}"
        ".sh i{display:block;height:4px;background:var(--mute);opacity:.5;margin-bottom:6px}.sh .r{background:var(--ac);opacity:1;width:60%}"
        ".rp h2{font:900 30px/.95 var(--font-head)}.rp .bt{display:inline-block;margin-top:12px;background:var(--fg);color:var(--bg);padding:12px 16px;border-radius:var(--radius);font-weight:800}"
        ".ft4{position:absolute;left:18px;right:18px;bottom:100px;font-size:13px;color:var(--mute);border-top:1px solid var(--line);padding-top:10px}",
        '<div class=t>Mein Steckbrief</div><div class=dl>'
        '<div><span>Ziel</span><b>Zyklus verfolgen</b><a>ändern</a></div><div><span>Zyklus Ø</span><b>28 Tage</b><a>ändern</a></div>'
        '<div><span>Periode Ø</span><b>5 Tage</b><a>ändern</a></div><div><span>Letzte Periode</span><b>21. Nov.</b><a>ändern</a></div>'
        '<div><span>Fruchtbare Tage</span><b>angezeigt</b><a>aus</a></div></div>'
        '<div class=rp><div class=sh><i class=r></i><i></i><i></i><i style="width:70%"></i><i></i><i class=r style="width:40%"></i><i></i><i style="width:80%"></i></div>'
        '<div><div class="k m">Für die Frauenärztin</div><h2>Bericht der letzten 3 Zyklen</h2><span class=bt>PDF teilen</span></div></div>'
        '<div class=ft4>Erinnerungen · Sprache: Deutsch · Daten sichern · Nur auf diesem iPhone · Nicht zur Verhütung</div>',
        "Ich")))

out = [dict(titel="Heute", varianten=heute), dict(titel="Eintragen", varianten=ein), dict(titel="Kalender", varianten=kal),
       dict(titel="Verlauf", varianten=ver), dict(titel="Ich", varianten=ich)]
for s in out:
    for v in s["varianten"]:
        if v["marke"] == "marktfuehrer":
            v["abstand"] = dict(a="gleich", b="gleich", c="gleich", d="gleich", e="gleich", f="gleich")
        v = {k: v[k] for k in ("name", "text", "html", "marke", "abstand")}
    s["varianten"] = [{k: v[k] for k in ("name", "text", "html", "marke", "abstand")} for v in s["varianten"]]
import re
for s in out:
    for v in s["varianten"]:
        v["html"] = re.sub(r"font:900 (\d+)px/", lambda m: "font:900 calc(%spx*var(--hs,1))/" % m.group(1) if int(m.group(1)) >= 40 else m.group(0), v["html"])
json.dump(out, open(os.path.join(HERE, "bildschirme.json"), "w"), ensure_ascii=False, indent=1)
for s in out:
    print(s["titel"], [len(v["html"].encode()) for v in s["varianten"]], [v["marke"] for v in s["varianten"]])
