"""App-Symbol-Motiv für Lächelcheck: ein weißes Blatt neben einem Lächeln, so wie die Fotos der App."""


def draw(d, S, W):
    # Lächeln als eine runde Linie
    n, r = 240, 33
    for i in range(n + 1):
        u = -1 + 2 * i / n
        x, y = 672 + 210 * u, 446 + 158 * (1 - abs(u) ** 2.2)
        d.ellipse((x - r, y - r, x + r, y + r), fill=W)
    # Blatt: randlos an der linken Seite, leicht schräg
    d.polygon([(0, 0), (392, 0), (318, S), (0, S)], fill=W)
