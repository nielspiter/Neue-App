"""App-Symbol-Motiv für Formwerk: V-förmige Silhouette in einem Vergleichs-Rahmen (vorher | nachher)."""


def draw(d, S, W):
    # Rahmen mit Trennlinie: steht für den Vorher-Nachher-Vergleich.
    d.rounded_rectangle((212, 172, 812, 852), radius=80, outline=(255, 255, 255, 120), width=26)
    d.rounded_rectangle((500, 200, 524, 824), radius=12, fill=(255, 255, 255, 120))
    # Kopf
    d.ellipse((452, 250, 572, 370), fill=W)
    # Oberkörper als V-Form
    d.polygon([(322, 400), (702, 400), (600, 640), (424, 640)], fill=W)
    # Arme
    d.rounded_rectangle((262, 410, 322, 640), radius=30, fill=W)
    d.rounded_rectangle((702, 410, 762, 640), radius=30, fill=W)
    # Beine
    d.rounded_rectangle((424, 650, 500, 800), radius=34, fill=W)
    d.rounded_rectangle((524, 650, 600, 800), radius=34, fill=W)
