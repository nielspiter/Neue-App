# Restlos · Richtung A „Küchentisch“
Warm, ruhig, wie ein gutes Kochbuch: cremiges Papier, Serifen-Überschriften, gezeichnete Lebensmittel und Gerichte.

## Farben (hell / dunkel)
| Rolle | Hell | Dunkel |
|---|---|---|
| Hintergrund | #FBF6EE | #17130F |
| Karte | #FFFFFF | #241E18 |
| Bildfläche hinter Zeichnung | #F7ECDD | #33291F |
| Linie | #EFE6D7 | #3A3128 |
| Text 1 / 2 / 3 | #2A2119 / #6B5E50 / #9E907D | #F6EFE4 / #C2B5A3 / #8C7F6E |
| Hauptknopf (Fläche/Schrift) | #2A2119 / #FFF8EE | #F6EFE4 / #2A2119 (hell auf dunkel, nie blass) |
| Dringend (nur „Heute“) Text / Fläche | #C9402A / #FBE6DF | #FF7A5F / #3D211A |
| Fehlt (nur Einkauf) Text / Fläche | #3463AE / #E5EDF9 | #7FA8F0 / #1D2A40 |
| Gerettet Text / Fläche | #2C7A4B / #E2F0E6 | #5CC98A / #17301F |
Regel: Rot-Orange nur für „heute“, Blau nur für „fehlt“, Grün nur für „gerettet“. Knöpfe neutral (Espresso).
## Schrift
- Überschriften: New York (`.font(.system(size:, weight: .bold, design: .serif))`), Bild zeigt Caladea als Ersatz.
  Groß 32/36 bold (Start), 34 (Gerettet), Rezepttitel 27/31, Karten-Titel 18/21, Abschnitt 20–24.
- Fließtext SF Pro: Name 16 semibold, Liste 15.5 semibold, Zusatz 13 regular, Kleintext 12, Oberzeile 12 semibold VERSALIEN +0.9.
- Große Zahl Gerettet: New York 76 bold, -2 Laufweite, Grün.
- Silbentrennung aus (`.lineLimit` + `.minimumScaleFactor(0.9)` statt Trennung), lange Wörter einzeilig.
## Maße
- Rand 20, Abstand Karten 10–12, Abschnitt oben 22 / unten 10, Zeilenhöhe Liste 50.
- Radien: Karte 20, Bildfläche 14–16, Chip 12–17, Knopf 18, Rezept-Blatt oben 28.
- Schatten Karte: 0/1/2 5 % + 0/6/18 6 % (warmes Braun #3C2814). Hauptknopf 0/8/20 25 %.
- Hauptknopf 58 hoch, über der Menüleiste schwebend (16 Abstand).
## Bildsprache
Flache, warme Zeichnungen ohne Kontur, je ein Glanzlicht und eine dunklere Seite; Gerichte von oben (Pfanne, Schale, Auflaufform).
Große Bilder (ab 60 pt, Gerichte) stehen auf cremefarbener Bildfläche (#F7ECDD); kleine (≤ 50 pt) frei auf der weißen Karte.
Symbole: SF Symbols, Strich „regular“, Farbe Text 2; Menüleiste aktiv = Espresso.
## Als Vektor-Bild (PDF, „Preserve Vector Data“) anlegen
- Lebensmittel (je 1, 100×100): spinat, reis, cherrytomaten, feta, zucchini, eier, joghurt, haferflocken, fruehlingszwiebeln, sojasauce, knoblauch
  (+ weitere je Rezept-Zutat; Vorlage: src/common.js, Stil „warm“).
- Gerichte (200×150): omelett, reis (gebratener Reis), ofentomaten; je weiteres Rezept eins.
- Kühlschrank-Szene Ergebnis (350×176, Regal + Bodenleiste), Prüfhaken als SwiftUI-Kreis darübergelegt.
- Abzeichen: Kreis + Lebensmittel-Bild in SwiftUI zusammengesetzt, kein eigenes PDF nötig.
