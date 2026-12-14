"""App-Symbol-Motiv für Satzbuch (Grunddesign „Nachtstudio“): signalgelbe Figur in der Kniebeuge auf Graphit, Winkel-Bogen am Knie.
Erzeugen: python3 scripts/make_icon.py Apps/Haltungscheck/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#26262D" "#0E0E11" Apps/Haltungscheck/icon_motif.py"""


def draw(d, S, W):
    W = (250, 204, 21, 255)  # Signalgelb #FACC15 statt Weiß
    soft = (250, 204, 21, 90)
    # Gelenkpunkte einer seitlichen Kniebeuge (Blick nach rechts).
    head = (470, 250)
    shoulder = (430, 360)
    hip = (330, 600)
    knee = (600, 620)
    ankle = (520, 830)
    hand = (690, 420)
    elbow = (560, 400)
    # Winkel-Bogen am Knie (zwischen Oberschenkel und Schienbein).
    d.pieslice((knee[0] - 150, knee[1] - 150, knee[0] + 150, knee[1] + 150), start=112, end=182, fill=soft)
    # Boden-Linie
    d.rounded_rectangle((210, 850, 814, 880), radius=15, fill=soft)
    line = 54
    for a, b in [(shoulder, hip), (hip, knee), (knee, ankle), (shoulder, elbow), (elbow, hand)]:
        d.line([a, b], fill=W, width=line)
    for p in [shoulder, hip, knee, ankle, elbow, hand]:
        r = 40
        d.ellipse((p[0] - r, p[1] - r, p[0] + r, p[1] + r), fill=W)
    r = 74
    d.ellipse((head[0] - r, head[1] - r, head[0] + r, head[1] + r), fill=W)
