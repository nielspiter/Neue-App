# Restlos · Entwurf E „Zeitleiste“
Der Vorrat ist eine senkrechte Zeitleiste: Heute → Morgen → Do 31. → Später, jeder Tag mit Punkt auf einer Linie und einer Karte, darunter das Rezept, das genau diese Sachen nutzt.
Dieselbe Zeit-Idee trägt durch alle Bildschirme: Ergebnis sortiert die Fotofunde auf die Leiste, das Rezept zeigt die Schritte als Minuten-Leiste, Gerettet ist ein Monatskalender.

Bilder: E-1 Start · E-2 Ergebnis nach Foto · E-3 Rezept · E-4 Gerettet · E-5 Start dunkel (je 786×1704 px = 393×852 pt @2×).

## Farben (hell / dunkel)
| Rolle | Hell | Dunkel |
|---|---|---|
| Hintergrund | #EEF1F5 (kühles Grau-Blau) | #0B1220 |
| Karte | #FFFFFF | #172133 |
| Bildfeld hinter Lebensmittel | #F1F4F8 | #202B40 |
| Zeitlinie | #C3CCD8 | #33415C |
| Trennlinie | #DEE4EC | #26324A |
| Text 1 / 2 / 3 | #142033 / #45526A / #566277 | #EEF2F8 / #B7C2D2 / #9BA7B9 |
| Heute (Punkt, Tagname) / Rezept-Streifen | #B8361E / #FCE9E4 | #FF7C5E / #3A1F1C |
| Bald (Morgen, Do) / Rezept-Streifen | #9A5800 / #FCF0DC | #F2B24E / #33281A |
| Später | #566277 | #9BA7B9 |
| Gerettet (Kalender, Ring) | #1D7546, Weiß darauf 5,7:1; Ring-Grund #E1F1E8 | #55CD8E / #14301F |
| Hauptknopf Fläche / Schrift | #142033 / #FFFFFF | #EEF2F8 / #142033 |
Kleinster Kontrast: Bald-Braun auf Hintergrund 4,9:1; Text 3 5,4:1; Heute-Rot 5,2:1. Automatisch geprüft: kein Text unter 4,5:1.

## Schrift
- SF Pro (Titel Display Bold 30/36, −0,5). Für das fertige Produkt passt `.fontDesign(.rounded)` nur auf Titel und Tagnamen (im Bild Inter als Ersatz).
- Tagname 15 Bold farbig + Datum 12,5 Medium; Name 16 Semibold; Zusatz 13 Medium; Rezept-Streifen 14 (Titel Bold).
- Wochenstreifen: Wochentag 12 Medium, Zahl 17 Semibold (heute 17 Bold auf weißer Kapsel), Punkt 6 pt in Tagesfarbe.
- Rezept-Schritte: Minute 15 Bold links, Schritt 16,5 Semibold + 14 Medium.

## Maße
- Rand 16; Tagesspalte 82 breit, Linie 2 pt bei x = 87 (vom Rand 16 aus), Punkt 12 mit 2,5 pt Rand in Hintergrundfarbe; Karte beginnt 16 rechts der Linie.
- Zeile 50–58; Bildfeld 36 (Radius 11); Karten Radius 18, Schatten 0/1/2 5 % + 0/4/14 5 % (#142033).
- Abstand zwischen Tagen 12. Wochenstreifen 62 hoch, 7 Spalten.
- Start: Kamera-Knopf rund 46 oben rechts, kein schwebender Knopf. Ergebnis/Rezept: feste Knopfleiste, Knopf 54 voll rund.
- SwiftUI: Tag = `HStack { Tagesspalte; Karte }` mit `overlay(alignment: .leading)` für Linie + Punkt; Kalender = `LazyVGrid(columns: 7)`.

## Symbole (SF Symbols)
- Menüleiste: `refrigerator`, `book`, `cart`, Gerettet = `calendar.badge.checkmark` („rechtzeitig verbraucht“, passt zur Zeitleiste; ersetzt Recycling).
- `camera`, `book` (Rezept-Streifen), `chevron.right`, `xmark`, `sparkles`, `info.circle`, `checkmark`, `lock`, `person.crop.circle`.

## Was sich an der heutigen App ändert
1. Start: Fächer-Raster (Heute-Kacheln, 3er-Reihe, Eier-Pille) → eine Zeitleiste in gleichem Kartenformat für alle Tage (AA6). Überschrift „Was wann weg muss“ ohne Zahl (AA2, P8), kein „gerettet“-Zähler, keine „Gemerkt“-Zeile.
2. Rezeptvorschlag hängt direkt am Tag: Heute → Reispfanne, Morgen → Zucchini-Omelett. Keine Doppelzählung „Rettet n“ zwischen Rezepten (AA15).
3. „Morgen und übermorgen“ wird zu echten Tagen „Morgen (Mi 30.)“ und „Do 31. (in 2 Tagen)“ – keine Vier-Fächer-Verwechslung (X3).
4. Kein schwebender Knopf über Inhalt; alles endet über Menüleiste bzw. Knopfleiste (AA1, AA7).
5. Ergebnis: Funde mit Namensschild am Foto, darunter sofort einsortiert in die Zeitleiste; eine Hinweiszeile „Tage geschätzt, bitte prüfen“ (AA16).
6. Rezept: Zutaten als 2×2-Kacheln mit Dringlichkeit („heute · 1 Schale“), Schritte als Minuten-Leiste vollständig sichtbar; Knopf „Gekocht – Vorrat abhaken“.
7. Gerettet: Glas + angeschnittene Abzeichen-Reihe → Fortschrittsring 23/30 + Dezember-Kalender (Zahl im grünen Kreis = an dem Tag gerettet, heute umrandet) + Serie und nächstes Abzeichen als Liste (AA5).
8. Grundton wechselt von Creme zu kühlem Grau-Blau, Serifen entfallen.

## Beispieldaten (in allen 5 Bildern gleich)
Vorrat wie Vorgabe (Reis/Spinat heute, Cherrytomaten/Feta morgen, Zucchini Do 31., Eier ca. 13 Tage = ca. 11. Jan.).
Kalender Dezember: 3.:2 · 7.:1 · 10.:2 · 14.:1 · 17.:2 · 20.:1 · 24.:3 · 25.:2 · 26.:4 · 27.:3 · 28.:2 = 23; Serie Do 24.–Mo 28. = 5 Tage; ca. 41 €; Ziel 30.
