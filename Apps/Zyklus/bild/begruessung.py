#!/usr/bin/env python3
"""Zeichnet das Begrüßungsbild (Zyklus-Bogen wie auf „Heute“ mit der Ringelblume in der Mitte) hell und dunkel als PNG
ins Asset-Paket. Aufruf: python3 Apps/Zyklus/bild/begruessung.py

Blindtest v10 (18./19.12.): Die Eisprung-Raute saß hier am rechten Ende des blauen Stücks, auf „Heute“ bei etwa zwei
Dritteln. Jetzt rechnet das Bild mit denselben Anteilen wie `CycleArc` (Sources/Views/Leicht.swift) und denselben Tagen
wie das Beispiel auf „Heute“ (Zyklus 29 Tage, Periode Tag 1–5, fruchtbar Tag 11–17, Eisprung Tag 16, heute Tag 24):
Stück = (erster Tag − 1)/29 + 0,006 bis letzter Tag/29 − 0,006, Raute in der Tagesmitte (16 − 0,5)/29, heute bei 24/29.
Die Ringelblume hat dieselben Maße wie das App-Symbol (icon_motif.py) und `CalendulaMark`.

Blindtest v11 (19.12.): Heute ist wie in der App ein Punkt mit Ring in Tinte auf einem Hof in Grundfarbe statt eines
Strichs. Die Spanne des Beginns (Beispiel 23.–25. Dez. = Tag 29–31, erwartet Tag 30 = rundes Ende) ist ein gepunkteter
Abschnitt außen neben dem Bogenende wie in der App: vom Anfang von Tag 29 (28/29) bis zum Anfang von Tag 31 (30/29, ein
kurzes Stück unter der Waagrechten)."""
import math, os, json, sys
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
from icon_motif import flower  # noqa: E402

OUT = os.path.join(HERE, "..", "Resources", "Assets.xcassets", "Begruessung.imageset")
os.makedirs(OUT, exist_ok=True)
W, H, S = 1080, 480, 3  # Endgröße, Überabtastung

# Beispiel-Zyklus wie auf „Heute“ (Fotolauf 18.12.: Tag 24 von ca. 29).
DAYS, PERIOD, FERTILE, OVULATION, TODAY = 29, (1, 5), (11, 17), 16, 24
WINDOW = (29, 31)  # möglicher Beginn 23.–25. Dez. als Tage des Zyklus (wie `ArcDays.window`)
GAP = 0.006  # Abstand an den Enden eines Stücks wie `span` in CycleArc


def hexrgb(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))


def span(lo, hi):
    """Anteile (0 … 1) des Bogens für die Tage lo…hi, wie `span` in CycleArc."""
    t0 = (lo - 1) / DAYS + GAP
    return t0, max(hi / DAYS - GAP, t0 + 0.001)


def draw(bg, track, today, period, fertile, ovul, petal, core):
    """Farben wie `Palette` in Sources/Recipe.swift (hell bzw. dunkel)."""
    w, h = W * S, H * S
    im = Image.new("RGB", (w, h), hexrgb(bg))
    d = ImageDraw.Draw(im)
    cx, cy, r, lw = w / 2, h * 0.90, h * 0.76, int(h * 0.075)
    rm = r - lw / 2  # Mitte des Strichs (PIL zeichnet die Breite nach innen)
    box = (cx - r, cy - r, cx + r, cy + r)
    def ang(t): return 180 + 180 * t  # t = 0 links unten, 0,5 oben, 1 rechts unten (wie `point` in CycleArc)
    def point(a, rad=rm):
        a = math.radians(a); return cx + rad * math.cos(a), cy + rad * math.sin(a)
    def disc(a, rad, col):
        x, y = point(a); d.ellipse((x - rad, y - rad, x + rad, y + rad), fill=hexrgb(col))
    def seg(t0, t1, col):
        # Bogenstück mit runden Enden.
        a0, a1 = ang(t0), ang(t1)
        d.arc(box, a0, a1, fill=hexrgb(col), width=lw)
        disc(a0, lw / 2, col); disc(a1, lw / 2, col)
    t_win0, t_win1 = (WINDOW[0] - 1) / DAYS, (WINDOW[1] - 1) / DAYS
    seg(0, 1, track)
    seg(*span(*FERTILE), fertile)
    seg(*span(*PERIOD), period)
    # Möglicher Beginn: eigene Punkt-Spur außen neben dem Bogen (App: 4 pt Punkte alle 7 pt, 6 pt neben dem Bogen,
    # Bogenbreite 14 pt).
    k = lw / 14
    lane = rm + lw / 2 + 6 * k
    dot_r, step = 2 * k, 7 * k
    length = math.radians(180 * (t_win1 - t_win0)) * lane
    for i in range(int(length // step) + 1):
        a = math.radians(ang(t_win0)) + i * step / lane
        x, y = cx + lane * math.cos(a), cy + lane * math.sin(a)
        d.ellipse((x - dot_r, y - dot_r, x + dot_r, y + dot_r), fill=hexrgb(period))
    # Rechtes Ende: rund und hohl mit orangem Rand = hier beginnt die nächste Periode (wie in der App).
    disc(ang(1), lw / 2 + 2 * S, period); disc(ang(1), lw / 2 - 1.5 * S, bg)
    # Eisprung als Raute in der Mitte seines Tages (wie `middle` in CycleArc).
    def diamond(t, rad, col):
        x, y = point(ang(t))
        d.polygon([(x, y - rad), (x + rad, y), (x, y + rad), (x - rad, y)], fill=hexrgb(col))
    t_ov = (OVULATION - 0.5) / DAYS
    diamond(t_ov, lw * 0.62 + lw * 0.16, bg)
    diamond(t_ov, lw * 0.62, ovul)
    # Heute als Punkt mit Ring bei Tag/Länge wie in der App (Hof 24, Ring 17 mit 2,5 Strich, Punkt 8 bei Bogen 14).
    a = ang(TODAY / DAYS)
    disc(a, 12 * k, bg)
    disc(a, (17 + 2.5) / 2 * k, today)
    disc(a, (17 - 2.5) / 2 * k, bg)
    disc(a, 4 * k, today)
    # Ringelblume in der Mitte des Bogens (dort steht auf „Heute“ die Zahl): Markenzeichen statt leerem Kreis.
    flower(d, cx, cy - r * 0.40, r * 0.36, petal=hexrgb(petal), core=hexrgb(core))
    return im.resize((W, H), Image.LANCZOS)

# Orange seit Blindtest v12 gelblicher: hell #E27900, dunkel #F39320 (Palette.marigold).
draw("FFFFFF", "E6E7EB", "111114", "E27900", "3B8FE8", "1D5FAF", "E27900", "7A3608").save(os.path.join(OUT, "begruessung.png"))
draw("1C1C1E", "3A3C45", "F4F4F6", "F39320", "5AA8F5", "8CC4FA", "F39320", "8E4410").save(os.path.join(OUT, "begruessung-dunkel.png"))
json.dump({"images": [
    {"filename": "begruessung.png", "idiom": "universal"},
    {"filename": "begruessung-dunkel.png", "idiom": "universal", "appearances": [{"appearance": "luminosity", "value": "dark"}]}],
    "info": {"author": "xcode", "version": 1}}, open(os.path.join(OUT, "Contents.json"), "w"), indent=1)
print("ok")
