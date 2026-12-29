# Restlos · Entwurf F „Marktplakat“
Jede Dringlichkeit ist eine kräftige Farbfläche (Orange = heute, Gelb = bald, Flieder = hat Zeit, Grün = gerettet) mit schwerer, schwarzer Schrift darauf – die App spricht laut und klar wie ein Marktplakat.
Lebensmittel stehen als freigestellte „Foto“-Bilder mit weichem Schatten auf den Flächen statt als flache Zeichnungen; die Überschrift sagt den Befund in einem Satz: „2 Sachen müssen heute weg.“

Bilder: F-1 Start · F-2 Ergebnis nach Foto · F-3 Rezept · F-4 Gerettet · F-5 Start dunkel (je 786×1704 px = 393×852 pt @2×).

## Farben (hell / dunkel)
| Rolle | Hell | Dunkel |
|---|---|---|
| Hintergrund | #FFFFFF | #0F0F0F |
| Neutrale Fläche (offen, „0“) | #F4F4F2 | #1E1E1E |
| Trennlinie | #E6E6E3 | #2C2C2C |
| Text 1 / 2 / 3 | #111111 / #4A4A48 / #5C5C59 | #FFFFFF / #C4C4C0 / #A8A8A4 |
| Heute-Fläche | #FF6B3D, Schrift #111111 (6,7:1) | gleich (Plakatfarben bleiben im Dunkeln gleich) |
| Bald-Fläche | #FFD43B, Schrift #111111 (13,2:1) | gleich |
| Hat-Zeit-Fläche | #D9D3FF, Schrift #111111 (13,2:1) | gleich |
| Gerettet-Fläche | #21C27A, Schrift #111111 (8,1:1) | gleich |
| Hauptknopf Fläche / Schrift | #111111 / #FFFFFF | #FFFFFF / #111111 |
| Rezept-Kapsel im Heute-Block | #111111 / Weiß, Pfeil-Kreis #FF6B3D | gleich |
Regel: Auf Farbflächen immer #111111, nie Weiß. Kleinster Kontrast: Text 3 auf Weiß 6,7:1. Automatisch geprüft: kein Text unter 4,5:1.

## Schrift
- SF Pro Display Black/Heavy für Plakatzeilen: Start-Satz 36/38 Black −1,2 (`.system(size: 36, weight: .black)`), Ergebnis 32, Rezepttitel 31, Gerettet-Zahl 120 Black −6.
- Oberzeilen 13 Heavy Versalien +1,1 („HEUTE“, „BALD“, „HAT ZEIT“). Namen auf Flächen 14–18 Bold/Heavy, Tage 13–14 Semibold.
- Fließtext SF Pro Text 15 Semibold/Medium; Fußnote 13 Medium.

## Maße
- Rand 16; Flächen Radius 22 (groß) / 20 (Kacheln) / 16–18 (Zeilen); keine Schatten auf Flächen, nur unter den Lebensmittel-Bildern.
- Start: Heute-Fläche 258 hoch, Lebensmittel 92 pt; Bald-Kacheln 3 × 134 hoch, Bild 58; Hat-Zeit-Zeile volle Breite 62 hoch (nie halbe Pille).
- Kamera-Knopf schwarz rund 56 neben der Überschrift; kein schwebender Knopf über Inhalt.
- Ergebnis/Rezept: feste Knopfleiste, Knopf 56 voll rund; Inhalt endet ≥ 16 pt darüber.

## Bildsprache
Freigestellte Lebensmittel mit Glanzlicht und weichem Bodenschatten (im Bild nachgezeichnet, Stil „photo“). Im Produkt: eigene Studiofotos/3D-Renderings je Lebensmittel als PNG mit Transparenz (Asset-Katalog), einheitlich von leicht oben, Licht von links oben. Gerichte von oben auf Heute-Orange.

## Symbole (SF Symbols)
- Menüleiste: `refrigerator`, `book`, `cart`, Gerettet = `carrot` (Lebensmittel, nicht Müll; ersetzt Recycling); Abzeichen geschafft = `carrot.fill`.
- `camera`, `chevron.right`, `xmark`, `pencil`, `sparkles`, `info.circle`, `lock`, `person.crop.circle`.

## Was sich an der heutigen App ändert
1. Creme + Serife + Zeichnungen → Weiß/Schwarz + vier Plakatfarben + Foto-Freisteller. Stärkster Bruch mit A, höchster Wiedererkennungswert.
2. Überschrift „2 Sachen müssen heute weg.“ mit geschütztem Leerzeichen (kein Umbruch „2 / Sachen“, kein Diät-Klang; AA2). Kein weiterer Zähler auf dem Start (P8).
3. Heute-Fläche enthält genau ein Rezept als schwarze Kapsel; „Gemerkt“-Zeile und schwebender Knopf entfallen → nichts angeschnitten (AA1).
4. Hat Zeit: volle Breite statt verlorener Pille (AA6). Bald-Namen fest 14 pt, nicht geschrumpft (AA4).
5. Ergebnis: Foto groß, Namensschilder mit Farbpunkt der Dringlichkeit; darunter drei Farbzeilen Heute/Bald/Hat Zeit mit Stift. Eine Hinweiszeile „KI-Schätzung · Tage bitte kurz prüfen“ (AA16).
6. Rezept: Zutaten-Kacheln in Dringlichkeitsfarbe, grüne Kapsel „Rettet 3, die bald weg müssen“, 4 kurze Schritte vollständig sichtbar.
7. Gerettet: grüne Plakatfläche mit Riesenzahl 23, „ca. 41 € gespart (geschätzt)“, Ziel „änderbar“; letzte 7 Tage als Zahlenkacheln; Abzeichen 2×2 (AA5).

## Beispieldaten (in allen 5 Bildern gleich)
Vorrat wie Vorgabe; Reispfanne mit Spinat verbraucht Reis, Spinat, Feta (+ 2 Eier). Gerettet Dezember 23, letzte 7 Tage 0·3·2·4·3·2·offen, Serie 5 Tage, Abzeichen 2 von 4.
