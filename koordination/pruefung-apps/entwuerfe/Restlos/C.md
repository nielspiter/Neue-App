# Restlos · Richtung C „Stickerheft“
Fröhlich und griffig: Butter-Gelb, kräftige Konturen, harte Versatz-Schatten, Lebensmittel als Aufkleber, Vorrat als echte Kühlschrank-Fächer.

## Farben (hell / dunkel)
| Rolle | Hell | Dunkel |
|---|---|---|
| Hintergrund | #FFF4DC | #1C1813 |
| Karte / Kühlschrank-Innen | #FFFFFF / #FFFDF8 | #2A241C / #2F281F |
| Kontur + harter Schatten | #1F1A14 | #000000 (Kontur), Schatten #000000 |
| Regalbrett | #F3E6CC | #4A3E2E |
| Text 1 / 2 / 3 | #1F1A14 / #5D5346 / #9A8D7B | #FFF4DC / #D6C8B0 / #9A8D7B |
| Hauptknopf (Fläche/Schrift) | #FFC83A / #1F1A14 | #FFC83A / #1F1A14 (bleibt Sonnengelb, kräftig) |
| Dringend Fläche / Fach-Tönung | #F0386B (Schrift weiß) / #FFE0E8 | #FF5C88 / #3A1C26 |
| Fehlt Text / Fläche | #2D7FF0 / #DCEBFF | #6FA8FF / #182A45 |
| Gerettet Text / Fläche | #0E7A47 (Haken-Fläche #16A864) / #D3F4E2 | #4BE08F / #133524 |
Bildflächen ohne Bedeutung: Pfirsich #FFD9B8, Vanille #FFE9A8, Apricot #FFE0D2 (dunkel −60 % Helligkeit).
## Schrift
- SF Pro Rounded (`design: .rounded`), Bild zeigt Inter Display als Ersatz.
- Titel 34 black (900), −1; Rezepttitel 28 black; Abschnitt 21 heavy; Kartentitel 16.5 heavy.
- Fach-Etiketten 12.5 heavy VERSALIEN +0.3 (nur „HEUTE“, „MORGEN & ÜBERMORGEN“, „HAT ZEIT“); Status-Pills 12.5 heavy normal geschrieben.
- Name unter Aufkleber 14 heavy, Tage 12 semibold. Keine Silbentrennung.
## Maße
- Rand 20, Karten-Innenrand 10–14, Kartenabstand 12.
- Kontur 2.5 (Karten, Knöpfe), 2 (Pills, Bildflächen); harter Schatten x4 y4 ohne Weichzeichnung (Pills/Badges x2–3).
- Radien: Karte 24, Rezeptkarte 22, Bildfläche 16, Pill 13–15, Knopf 20, runde Knöpfe 42.
- Hauptknopf 60 hoch; Abzeichen 66 rund; Wochen-Kreise 34.
- Aufkleber leicht gedreht (−8° … +7°), nie mehr als 8°.
## Bildsprache
Lebensmittel und Gerichte mit dunkler Kontur (3.2 auf 100er Raster), flache Farben, ein Glanzlicht; weißer Aufkleber-Rand 2.5 + kleiner weicher Schatten.
Kühlschrank-Start: drei Fächer mit Regalbrett (Kontur oben/unten), „Heute“-Fach rosa getönt. Gerettet: Glas, das sich mit Aufklebern füllt.
Rezept-Kopf: Pfirsich-Fläche mit Punkt-Raster (1.6 pt Punkte, 18 pt Abstand, 10 % Schwarz).
## Als Vektor-Bild (PDF) anlegen
- Lebensmittel-Aufkleber (Stil „sticker“, 100×100, weißer Rand im PDF enthalten): spinat, reis, cherrytomaten, feta, zucchini, eier,
  joghurt, haferflocken, fruehlingszwiebeln, sojasauce, knoblauch (+ je weitere Zutat).
- Gerichte-Aufkleber (200×150): omelett, reis, ofentomaten.
- Glas (leer, 150×250) als PDF; Füllung = kleine Aufkleber, in SwiftUI je nach Zahl gestapelt.
- Fächer, Konturen, harte Schatten, Punkt-Raster: reines SwiftUI (`.overlay(stroke)`, `.background(offset(4,4))`, `Canvas`).
