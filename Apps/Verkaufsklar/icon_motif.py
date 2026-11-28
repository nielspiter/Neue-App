"""App-Symbol-Motiv für Verkaufsklar: Inserat-Karte mit Foto und Textzeilen, Haken unten rechts."""


def draw(d, S, W):
    # Karte
    d.rounded_rectangle((232, 190, 792, 834), radius=70, fill=W)
    cut = (35, 72, 214, 255)
    # Fotofeld mit Bergen und Sonne
    d.rounded_rectangle((292, 250, 732, 540), radius=40, fill=(35, 72, 214, 60))
    d.polygon([(312, 520), (440, 370), (540, 480), (600, 420), (712, 520)], fill=cut)
    d.ellipse((620, 290, 690, 360), fill=cut)
    # Textzeilen
    d.rounded_rectangle((292, 590, 652, 630), radius=20, fill=cut)
    d.rounded_rectangle((292, 660, 552, 694), radius=17, fill=(35, 72, 214, 140))
    # Haken-Plakette
    d.ellipse((600, 640, 820, 860), fill=(0, 166, 200, 255), outline=W, width=18)
    d.line([(660, 752), (700, 792), (770, 712)], fill=W, width=30, joint="curve")
