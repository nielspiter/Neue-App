"""App-Symbol-Motiv für Notenpult: fünf Notenlinien mit Taktstrichen, Abschnitte als Kästchen
(gefüllt, schraffiert, leer) wie der Takt-Streifen auf dem Pult, darüber die Kante des Notenpults."""


def draw(d, S, W):
    left, right = 170, 854
    top, gap = 360, 64
    # Pult-Kante
    d.rectangle((left, 250, right, 282), fill=W)
    # Fünf Notenlinien
    for i in range(5):
        y = top + i * gap
        d.rectangle((left, y - 5, right, y + 5), fill=W)
    bottom = top + 4 * gap
    # Taktstriche: Anfang, zwei Trennstriche, Schlussstrich (dünn + dick)
    for x in (left, 398, 626):
        d.rectangle((x - 6, top - 5, x + 6, bottom + 5), fill=W)
    d.rectangle((right - 44, top - 5, right - 32, bottom + 5), fill=W)
    d.rectangle((right - 22, top - 5, right, bottom + 5), fill=W)
    box_top, box_bottom = top + gap // 2, bottom - gap // 2
    # Abschnitt 1: sauber (gefüllt)
    d.rectangle((left + 24, box_top, 398 - 24, box_bottom), fill=W)
    # Abschnitt 2: wackelig (schraffiert)
    x0, x1 = 398 + 24, 626 - 24
    d.rectangle((x0, box_top, x1, box_bottom), outline=W, width=10)
    for x in range(x0 - (box_bottom - box_top), x1, 34):
        a = (max(x, x0), box_bottom - max(0, x0 - x))
        b_x = min(x + (box_bottom - box_top), x1)
        b = (b_x, box_bottom - (b_x - x))
        d.line([a, b], fill=W, width=9)
    # Abschnitt 3: offen (nur Rahmen)
    d.rectangle((626 + 24, box_top, right - 60, box_bottom), outline=W, width=10)
