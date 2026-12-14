"""App-Symbol-Motiv für Setfolio (Grundstil „Limette“, Motiv C aus der Abstimmung Claude + Astra, frage-name-satzbuch-2):
drei Hantelscheiben wie Buchrücken auf einer feinen Stange; die dritte Scheibe ist ein Lesezeichen in Limette (gespeicherter Satz).
Hell und leicht: tiefes Schwarz auf Weiß, runde Formen, ein Akzent.
Erzeugen: python3 scripts/make_icon.py Apps/Haltungscheck/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#FFFFFF" "#EEF0EC" Apps/Haltungscheck/icon_motif.py"""

INK = (17, 19, 21, 255)
LIME = (185, 232, 47, 255)


def draw(d, S, W):
    # Stange (fein, durchgehend)
    d.rounded_rectangle((150, 494, 874, 530), radius=18, fill=INK)
    # zwei Scheiben/Buchrücken in Schwarz
    for x in (262, 432):
        d.rounded_rectangle((x, 236, x + 130, 788), radius=65, fill=INK)
    # Lesezeichen in Limette mit Kerbe unten, feiner schwarzer Rand für Lesbarkeit auf Weiß
    x0, x1, top, bot, notch = 602, 762, 216, 830, 92
    poly = [(x0, top + 60), (x0 + 20, top + 14), (x0 + 60, top), (x1 - 60, top), (x1 - 20, top + 14), (x1, top + 60),
            (x1, bot), ((x0 + x1) / 2, bot - notch), (x0, bot)]
    d.polygon(poly, fill=LIME, outline=INK, width=14)
