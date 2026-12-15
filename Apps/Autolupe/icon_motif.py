# ÜBERHOLT 15.12.2026: App-Symbol ist jetzt marke/symbol-rondaro.svg (Einigung Claude + Astra), nicht dieses Motiv.
"""App-Symbol Autolupe: Auto in der Draufsicht (Linien wie im Prüfbericht), ein Befund-Punkt in Zinnober
und ein Lupenring um ihn (eigenes Motiv, keine Marke). Aufruf über scripts/make_icon.py (Funktion draw)."""
def draw(d, S, W):
    ink = (238, 240, 242, 255)
    red = (217, 56, 30, 255)
    # Karosserie (Draufsicht), Fahrtrichtung nach oben
    d.rounded_rectangle((352, 170, 672, 860), radius=120, outline=ink, width=30)
    # Frontscheibe und Heckscheibe
    d.polygon([(400, 380), (624, 380), (596, 450), (428, 450)], outline=ink, width=22)
    d.polygon([(420, 680), (604, 680), (628, 740), (396, 740)], outline=ink, width=22)
    # Räder
    for (x, y) in ((322, 300), (672, 300), (322, 690), (672, 690)):
        d.rounded_rectangle((x - 22, y - 60, x + 22, y + 60), radius=10, fill=ink)
    # Befund: Kotflügel vorn rechts
    d.ellipse((636, 214, 724, 302), fill=red)
    # Lupenring mit Griff
    d.ellipse((560, 138, 800, 378), outline=red, width=26)
    d.line((776, 356, 880, 460), fill=red, width=40)
