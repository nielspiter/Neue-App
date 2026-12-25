"""App-Symbol-Motiv für Ketoblick: die Dose von oben, zwei Mahlzeiten darin, rechts bleibt Platz.
Aufruf: scripts/make_icon.py <icon.png> 73346A 5B2350 Apps/Ketoblick/icon_motif.py"""


def draw(d, S, W):
    dark = (62, 21, 55, 255)
    # Scharniere, Rand, Boden, Verschluss
    for x in (330, 584):
        d.rounded_rectangle((x, 236, x + 110, 290), radius=16, fill=W)
    d.rounded_rectangle((172, 262, 852, 782), radius=130, fill=W)
    d.rounded_rectangle((216, 306, 808, 738), radius=88, fill=dark)
    d.rounded_rectangle((432, 752, 592, 808), radius=28, fill=W)
    # Zwei Fächer: Ei und Salatgrün
    d.rounded_rectangle((236, 326, 420, 516), radius=44, fill=(255, 250, 240, 255))
    d.ellipse((284, 377, 372, 465), fill=(246, 184, 56, 255))
    d.rounded_rectangle((236, 532, 420, 718), radius=44, fill=(126, 160, 78, 255))
