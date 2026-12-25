"""App-Symbol von Haarbild: fünf Haare, die nach oben dünner werden, eines in der Signalfarbe.
Aufruf: python3 scripts/make_icon.py Apps/Haarbild/Resources/Assets.xcassets/AppIcon.appiconset/icon.png \
        '#1C1F26' '#1C1F26' Apps/Haarbild/icon_motif.py"""
SIGNAL = (0, 163, 224, 255)


def strand(d, foot, bend, tip, width, color):
    """Ein Haar vom Ansatz zur Spitze, läuft nach oben dünn aus."""
    for i in range(901):
        t = i / 900
        x = (1 - t) ** 2 * foot[0] + 2 * t * (1 - t) * bend[0] + t * t * tip[0]
        y = (1 - t) ** 2 * foot[1] + 2 * t * (1 - t) * bend[1] + t * t * tip[1]
        r = width / 2 * (1 - 0.82 * t ** 1.4)
        d.ellipse((x - r, y - r, x + r, y + r), fill=color)


def draw(d, S, W):
    white = (246, 247, 249, 255)
    # Fuß, Biegung und Spitze je Haar; das vierte ist das neue.
    hairs = [((250, 760), (238, 500), (330, 300)), ((381, 780), (366, 470), (478, 236)),
             ((512, 786), (498, 450), (622, 206)), ((643, 780), (634, 480), (752, 262)),
             ((774, 760), (772, 540), (862, 372))]
    for i, (foot, bend, tip) in enumerate(hairs):
        strand(d, foot, bend, tip, 46, SIGNAL if i == 3 else white)
