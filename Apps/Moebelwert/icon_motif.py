"""App-Symbol-Motiv für Möbelwert: Sessel auf Beinen, darüber ein schräger Gutachten-Stempel."""


def draw(d, S, W):
    soft = (255, 255, 255, 120)
    # Rückenlehne
    d.rounded_rectangle((300, 250, 724, 560), radius=90, fill=W)
    # Armlehnen
    d.rounded_rectangle((220, 470, 340, 720), radius=55, fill=W)
    d.rounded_rectangle((684, 470, 804, 720), radius=55, fill=W)
    # Sitzpolster
    d.rounded_rectangle((300, 560, 724, 700), radius=40, fill=soft)
    # Beine, schräg wie bei Möbeln der 1960er
    d.polygon([(280, 700), (330, 700), (280, 840), (240, 840)], fill=W)
    d.polygon([(694, 700), (744, 700), (784, 840), (744, 840)], fill=W)
    # Stempel-Kreis oben rechts
    d.ellipse((640, 150, 860, 370), outline=W, width=26)
    d.line([(700, 262), (742, 302), (810, 220)], fill=W, width=26, joint="curve")
