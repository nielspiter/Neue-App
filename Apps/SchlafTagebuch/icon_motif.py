"""Motiv für das App-Symbol von Nachtbuch: Mondsichel über einer aufgeschlagenen Tagebuchseite."""

def draw(d, S, W):
    # Mondsichel: heller Kreis, davon ein versetzter Kreis in Hintergrundfarbe abgezogen (über Transparenz)
    d.ellipse((300, 170, 700, 570), fill=W)
    d.ellipse((400, 120, 800, 520), fill=(0, 0, 0, 0))
    # Aufgeschlagenes Buch unten
    d.polygon([(200, 650), (512, 700), (512, 880), (200, 830)], fill=W)
    d.polygon([(824, 650), (512, 700), (512, 880), (824, 830)], fill=(255, 255, 255, 200))
    # Zeilen auf der linken Seite
    for i, y in enumerate((715, 760, 805)):
        d.line((250, y - 5 + i * 2, 460, y + 25 + i * 2), fill=(196, 85, 43, 255), width=12)
