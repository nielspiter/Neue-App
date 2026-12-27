# Restlos · Richtung B „Frischeregal“
Klar und hochwertig wie die besten App-Store-Apps: Weiß, Schwarz, viel Luft. Farbe kommt nur aus den „Studio-Fotos“ der Lebensmittel.

## Farben (hell / dunkel)
| Rolle | Hell | Dunkel |
|---|---|---|
| Hintergrund | #F4F4F1 | #000000 |
| Karte / Blatt | #FFFFFF | #1A1A19 |
| Feld (Werte-Kacheln) | #F4F4F1 | #262624 |
| Linie | #ECECE8 | #2E2E2C |
| Text 1 / 2 / 3 | #0E0E0E / #5E5E5B / #9C9C98 | #FFFFFF / #B5B5B0 / #7C7C78 |
| Hauptknopf (Fläche/Schrift) | #0E0E0E / #FFFFFF | #FFFFFF / #0E0E0E (weiß, volle Deckkraft) |
| Dringend Text / Fläche | #E5484D / #FDECEC | #FF6B6F / #3A1A1C |
| Fehlt Text / Fläche | #6E56CF / #EFEBFB | #A593F2 / #26203F |
| Gerettet Text / Fläche | #14A05A / #E3F5EA | #3DD68C / #0F2E1E |
Studio-Hintergründe je Lebensmittel (Verlauf radial, oben hell → unten satt), z. B. Tomate #FFEDE6→#FFC9BA, Spinat #EDF7E7→#CFE8C4,
Joghurt #EEF4FC→#CCDCF1, Eier #FCF4E7→#EFDBBD, Feta #F5F3EC→#E0DBCC. Dunkel: dieselben Töne, Helligkeit −55 %, Sättigung +10 %.
Rezept-Bildfläche: Leinen-Verlauf #F2E3CF→#C9AA84 (dunkel #3A2E22→#1E1712).
## Schrift (SF Pro Display / Text)
- Seitentitel 34 heavy (800), Laufweite −1.1; Blatt-Titel 27–28 heavy, −0.9; Abschnitt 20 bold, −0.5.
- Große Zahl im Ring 42 heavy, −1.5; Kachelwerte 19 heavy.
- Name 16 semibold, Zusatz 13 regular Text 3, Pills 12.5 semibold.
- Keine Silbentrennung; lange Namen einzeilig (Raster so bemessen, dass „Frühlingszwiebeln“ bei 13.5 passt).
## Maße
- Rand 20, Kartenabstand 10, Karten-Innenrand 14–16.
- Radien: Karte 26, große Kachel 20, kleine Kachel 14, Mini-Kachel 11, Pill 13, Blatt oben 30, Knopf 29 (Kapsel).
- Hauptknopf 58 hoch, schwarz, Schatten 0/10/24 22 %; schwebt 14 über der Menüleiste.
- Glas-Knöpfe auf Bildern: 40 rund, `.ultraThinMaterial`.
- Kein Rahmen um Karten, nur Flächenkontrast; Menüleiste mit Material.
## Bildsprache
„Foto-Anmutung“ ohne Fotos: Lebensmittel als weiche Vektor-Bilder mit Glanzlicht (Weichzeichnung) und Bodenschatten,
immer auf einer eigenen getönten Studio-Kachel mit Verlauf und leichtem Licht von oben (weißer Verlauf 35 %→0).
Ergebnis: Kühlschrank-Innenraum (kühler Verlauf #FFFFFF→#B3C3CA, Glasboden), Erkennungs-Marken = weißer Ring + weiße Kapsel mit Namen.
## Als Vektor-Bild (PDF) anlegen
- Lebensmittel (Stil „photo“, 100×100 inkl. Schatten): spinat, reis, cherrytomaten, feta, zucchini, eier, joghurt, haferflocken,
  fruehlingszwiebeln, sojasauce, knoblauch (+ je weitere Zutat). Glanz-Weichzeichner im PDF vorab rastern (@3x PNG), falls Xcode ihn verliert.
- Gerichte (200×150, mit weichem Schatten): omelett, reis, ofentomaten.
- Kühlschrank-Innenraum (390×340) als Hintergrund; Lebensmittel und Marken in SwiftUI darüberlegen (Marken bewegen sich je Ergebnis).
- Studio-Kacheln und Ring nicht als Bild: SwiftUI `RadialGradient` + `Circle().trim`.
