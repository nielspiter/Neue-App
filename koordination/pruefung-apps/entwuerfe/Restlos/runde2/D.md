# Restlos · Entwurf D „Ein Blick“
Ein einziger großer roter „Heute“-Block oben sagt, was heute weg muss, und bietet direkt das passende Rezept an; alles andere ist eine ruhige iOS-Liste in Schwarz/Weiß.
Rot gibt es auf dem Startbildschirm genau einmal – der Blick landet in unter einer Sekunde auf dem Wichtigen.

Bilder: D-1 Start · D-2 Ergebnis nach Foto · D-3 Rezept · D-4 Gerettet · D-5 Start dunkel (je 786×1704 px = 393×852 pt @2×).

## Farben (hell / dunkel)
| Rolle | Hell | Dunkel |
|---|---|---|
| Hintergrund | #F2F2EF | #0D0E0F |
| Karte / Liste | #FFFFFF | #1B1C1E |
| Bild-Kreis hinter Lebensmittel | #F0F0EC | #26282B |
| Trennlinie | #E3E3DF | #2C2E31 |
| Text 1 / 2 / 3 | #16181A / #4F5459 / #62676C | #F3F3F1 / #BFC3C7 / #A3A8AD |
| Heute-Block Fläche / Schrift | #C23B22 / #FFFFFF (5,3:1) | #B3361F / #FFFFFF (6,1:1) |
| Heute-Hinweis Fläche / Schrift (Rezept, Ergebnis) | #FBE9E4 / #A8321C | #3A1D17 / #FF8A70 |
| Bald (Schrift) | #8F5300 (6,2:1 auf Weiß) | #F2B24E |
| Gerettet | #1D7342 auf #E3F1E8 | #5ACB87 auf #16301F |
| Hauptknopf Fläche / Schrift | #16181A / #FFFFFF | #F3F3F1 / #16181A |
Kleinster Kontrast im Entwurf: Text 3 auf Hintergrund 5,1:1 (hell), 8,1:1 (dunkel). Automatisch geprüft: kein Text unter 4,5:1.
Regel: Rot nur „heute“, Braun-Orange nur „bald“, Grün nur „gerettet“. Menüleiste aktiv = Text 1 (kein Farbakzent).

## Schrift
- Nur SF (kein Serif – bewusster Gegensatz zu A). Große Titel SF Pro Display Bold 34/40, −0,6 Laufweite (`.largeTitle.bold()`).
- Heute-Block: Oberzeile 13 Bold Versalien +1; Lebensmittel 21 Bold; Zusatz 15 Medium; Rezeptzeile 15 Medium/Bold.
- Listen: Name 17 Semibold, Tage 15 Semibold (bald) / 15 Medium (hat Zeit). Abschnitt 20 Semibold. Fußnote 13 Regular.
- Gerettet-Zahl 64 Bold, −2 Laufweite, Grün. Feste Größen in Zeilen, nie `minimumScaleFactor` (AA4).

## Maße
- Rand 16 (Karten) / 20 (Text). Zeile 56 (Ergebnis 54). Bild-Kreis 36, Lebensmittel darin 26.
- Radien: Heute-Block 22, Karten 16, Knopf 16, Kapseln voll rund. Keine Schatten (flach, Listenstil `.insetGrouped`).
- Start: kein schwebender Knopf. Foto-Knopf als schwarze Kapsel „Foto“ oben rechts (36 hoch), Rezept-Knopf weiß im Heute-Block.
- Ergebnis/Rezept: Knopf in fester Leiste (`.safeAreaInset(edge: .bottom)`), Fläche = Hintergrund, Haarlinie oben; Inhalt endet darüber.

## Symbole (SF Symbols)
- Menüleiste: `refrigerator`, `book`, `cart`, Gerettet = `fork.knife.circle` („gegessen statt weggeworfen“, ersetzt Recycling-Pfeile).
- `camera`, `person.crop.circle`, `chevron.right`, `chevron.down` (Tage-Kapsel), `sparkles` (KI-Schätzung), `info.circle`, `clock`, `person.2`, `lock`, `checkmark`.
- Abzeichen geschafft = grüner Kreis mit `checkmark`, offen = `lock` auf grauem Kreis.

## Was sich an der heutigen App ändert
1. Start: Überschrift „Heute essen: 2 Sachen“ + Zähler „4 gerettet“ + „Gemerkt“-Zeile fallen weg; dafür ein roter Heute-Block mit den 2 Lebensmitteln und genau einem Rezeptvorschlag. Kein zweiter Zähler auf dem Start (AA2, P8).
2. „Morgen und übermorgen“ heißt „Bald“; drei Kacheln + verlorene Eier-Pille → eine Liste mit Tagen rechts, „Hat Zeit“ gleiche Zeilenform (AA6).
3. Kein schwebender Knopf mehr über der Liste auf dem Start → nichts unter Knopf/Verlauf angeschnitten (AA1, AA7). Auf Ergebnis/Rezept feste Knopfleiste ohne Verlauf.
4. Gerettet-Zeichen `fork.knife.circle` statt Recycling (AA3).
5. Ergebnis: eine Hinweiszeile „KI-Schätzung aus deinem Foto · bitte prüfen“ statt zwei Kennzeichen (AA16); Tage direkt in der Zeile per Kapsel änderbar.
6. Rezept: Schritte nicht mehr halb unter dem Knopf, sondern Knopf „Kochen starten · 4 Schritte“ öffnet Schrittansicht. Feta als „bis morgen“ (bald-Farbe), Reis/Spinat „heute verbrauchen“ (X7).
7. Gerettet: Abzeichen im 2×2-Raster statt angeschnittener Reihe (AA5); „Letzte 7 Tage“ als Balken, heute gestrichelt offen; Monatsziel „änderbar“.
8. Creme/Serif/Zeichnungen auf großen Flächen entfallen; Lebensmittel nur noch klein im Kreis (vorhandene Vektorbilder weiter nutzbar).

## Beispieldaten (in allen 5 Bildern gleich)
Vorrat: Reis vom Vortag (heute, gekocht Mo), Spinat (heute, offen seit Sa), Cherrytomaten (morgen), Feta (morgen), Zucchini (übermorgen), Eier (ca. 13 Tage).
Reispfanne mit Spinat: Reis, Spinat, Feta (+ 2 Eier) → verbraucht 3 Bald-Sachen. Gerettet Dezember 23 (letzte 7 Tage 0·3·2·4·3·2·offen = 14, Serie 5 Tage Do–Mo), ca. 41 €, Ziel 30.
