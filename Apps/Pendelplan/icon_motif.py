# HINWEIS 15.12.2026: Das AppIcon stammt jetzt aus marke/symbole-claude/lochrand.svg (vorläufig, Astra-Abstimmung nachholen); dieses Motiv ist veraltet.
"""App-Symbol-Motiv für Pendelplan (Zeitkarte): Pendel-Band in zwei Farben mit Kerbe (Übergabe) und Lochung.
Aufruf: python3 scripts/make_icon.py Apps/Pendelplan/Resources/Assets.xcassets/AppIcon.appiconset/icon.png "#EDEFF5" "#EDEFF5" Apps/Pendelplan/icon_motif.py"""


def draw(d, S, W):
    ink = (18, 21, 33, 255)
    coral = (242, 81, 45, 255)
    cobalt = (47, 69, 201, 255)
    paper = (237, 239, 245, 255)
    # Fahrkarte
    d.rounded_rectangle((150, 250, 874, 774), radius=24, fill=(255, 255, 255, 255), outline=ink, width=22)
    # Lochung am linken Rand
    for y in (360, 512, 664):
        d.ellipse((150 - 34, y - 34, 150 + 34, y + 34), fill=paper, outline=ink, width=14)
    # Pendel-Band: links Zuhause A, rechts Zuhause B
    d.rectangle((250, 440, 560, 584), fill=coral)
    d.rectangle((560, 440, 790, 584), fill=cobalt)
    # Kerbe = Übergabe
    d.rectangle((548, 400, 576, 624), fill=ink)
