"""App-Symbol-Motiv für Leichtraum: drei Zonen, zwei sind schon leer (nur noch eine Linie), eine ist noch da.
Aufruf: python3 scripts/make_icon.py <icon.png> "#F6EE2B" "#F6EE2B" Apps/Leichtraum/icon_motif.py"""


def draw(d, S, W):
    ink = (20, 21, 26, 255)
    d.rounded_rectangle((212, 250, 812, 306), radius=28, fill=ink)
    d.rounded_rectangle((212, 386, 812, 638), radius=36, fill=ink)
    d.rounded_rectangle((212, 718, 812, 774), radius=28, fill=ink)
