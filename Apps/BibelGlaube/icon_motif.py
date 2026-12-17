"""Altes App-Symbol Bibel & Glaube: offenes Buch mit Lesebändchen und kleinem Licht darüber (eigenes Motiv).

Nicht mehr in Gebrauch (17.12.2026): Das App-Symbol stammt jetzt aus marke/logo-gewaehlt-lucevia-hell.png
(Öllampe, Marke Lucevia; Formen in werkzeuge/gen_marke.py). Nicht mit scripts/make_icon.py überschreiben."""
def draw(d, S, W):
    cream = (255, 250, 238, 255)
    gold = (224, 180, 94, 255)
    # Licht: Kreis mit kurzen Strahlen
    cx, cy = S // 2, 300
    d.ellipse((cx - 62, cy - 62, cx + 62, cy + 62), fill=gold)
    for dx, dy in [(0, -120), (-100, -70), (100, -70), (-130, 20), (130, 20)]:
        d.line((cx + dx * 0.62, cy + dy * 0.62, cx + dx, cy + dy), fill=gold, width=22)
    # Buch: zwei geschwungene Seiten
    d.polygon([(512, 470), (300, 430), (190, 450), (190, 790), (300, 770), (512, 812)], fill=cream)
    d.polygon([(512, 470), (724, 430), (834, 450), (834, 790), (724, 770), (512, 812)], fill=cream)
    d.line((512, 470, 512, 812), fill=(29, 90, 74, 255), width=10)
    # Lesebändchen
    d.polygon([(560, 470), (600, 470), (600, 880), (580, 850), (560, 880)], fill=gold)
