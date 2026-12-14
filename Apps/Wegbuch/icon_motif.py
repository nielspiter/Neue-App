"""App-Symbol Wegbuch: geschwungener Weg mit Haken am Ende (eigenes Motiv, kein Auto, keine Marke)."""
def draw(d, S, W):
    road = (232, 238, 243, 255)
    yellow = (244, 180, 0, 255)
    # Weg als breite Kurve aus Segmenten
    pts = [(250, 860), (330, 740), (440, 640), (560, 560), (640, 470), (690, 360)]
    for (x1, y1), (x2, y2) in zip(pts, pts[1:]):
        d.line((x1, y1, x2, y2), fill=road, width=96)
    for (x, y) in pts:
        d.ellipse((x - 48, y - 48, x + 48, y + 48), fill=road)
    # Mittellinie gestrichelt
    for (x1, y1), (x2, y2) in zip(pts, pts[1:]):
        mx, my = (x1 + x2) / 2, (y1 + y2) / 2
        d.line((x1 + (mx - x1) * 0.4, y1 + (my - y1) * 0.4, mx, my), fill=(51, 65, 78, 255), width=14)
    # Haken (erledigt) oben rechts in Signalgelb
    d.line((610, 250, 690, 330), fill=yellow, width=44)
    d.line((690, 330, 840, 170), fill=yellow, width=44)
