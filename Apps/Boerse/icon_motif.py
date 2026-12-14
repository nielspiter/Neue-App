"""Motiv für das App-Symbol von Belego: weißes „b“, dessen Bauch ein Beleg mit zwei Buchungszeilen ist.
Hintergrund Petrol einfarbig: make_icon.py <ziel.png> "#005C6F" "#005C6F" Apps/Boerse/icon_motif.py
(Das eingecheckte icon.png ist ohne Schatten gezeichnet: marke/icon_belego.py.)"""


def draw(d, S, W):
    petrol = (0, 92, 111, 255)
    zeile = (159, 220, 230, 255)
    d.rounded_rectangle((292, 404, 752, 828), radius=132, fill=W)
    d.rectangle((292, 404, 440, 828), fill=W)
    d.rounded_rectangle((372, 484, 672, 748), radius=52, fill=petrol)
    d.rounded_rectangle((292, 188, 372, 500), radius=40, fill=W)
    d.rectangle((292, 240, 372, 828), fill=W)
    d.rounded_rectangle((422, 560, 622, 594), radius=17, fill=zeile)
    d.rounded_rectangle((422, 640, 564, 674), radius=17, fill=zeile)
