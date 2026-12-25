"""App-Symbol-Motiv für Fundwert: Amphoren-Vase mit Lupe davor."""


def draw(d, S, W):
    # Vase: Hals, Schultern, bauchiger Körper, Fuß
    d.rounded_rectangle((372, 190, 572, 240), radius=20, fill=W)          # Lippe
    d.rectangle((410, 230, 534, 330), fill=W)                           # Hals
    d.ellipse((282, 280, 662, 760), fill=W)                             # Körper
    d.polygon([(392, 730), (552, 730), (592, 830), (352, 830)], fill=W)  # Fuß
    # Ziermuster (ausgestanzt)
    cut = (110, 36, 51, 255)
    d.rounded_rectangle((300, 470, 644, 500), radius=12, fill=cut)
    d.rounded_rectangle((316, 560, 628, 580), radius=10, fill=cut)
    # Lupe rechts unten
    d.ellipse((560, 520, 860, 820), fill=(184, 134, 46, 255), outline=W, width=46)
    d.ellipse((620, 580, 800, 760), fill=(255, 255, 255, 70))
    d.polygon([(800, 790), (840, 750), (940, 850), (900, 890)], fill=W)
