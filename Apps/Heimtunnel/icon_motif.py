"""Motiv des App-Symbols: die Strecke Handy · WLAN · Zuhause als Linie mit drei Stationen (Markenzeichen der Startseite)."""


def draw(d, S, W):
    y = S // 2 + 40
    d.rectangle((170, y - 14, 854, y + 14), fill=W)
    # Stationen: Handy (klein), WLAN (mittel), Zuhause (Haus-Umriss)
    d.rectangle((150, y - 60, 230, y + 60), fill=W)
    d.ellipse((462, y - 50, 562, y + 50), fill=W)
    d.polygon([(750, y - 40), (850, y - 130), (950, y - 40)], fill=W)
    d.rectangle((770, y - 40, 930, y + 70), fill=W)
