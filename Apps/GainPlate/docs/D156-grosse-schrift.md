# D156: Neue Oberfläche bei größter Schrift

5.12.2026, Zugang 2, Opus 5.5. Quelle: AUFGABEN.md D156 (Muster D113, Commit 4258b262; erster Teil von Zugang 1 in 23dfddc5:
Eingabefelder Strichcode-Menge und Training-kcal). Gesucht: feste Breiten/Höhen und `lineLimit(1)` in allen `New*.swift`.

## Geändert

| Datei:Zeile | vorher | nachher | Grund |
|---|---|---|---|
| Views/NewSearchSheet.swift:385 | Symbol „Beschreiben“ `.frame(width: 32)` | `@ScaledMetric(relativeTo: .title3)` 32 | Symbol `.title3` wächst, feste Breite schnitt es ab / verschob Text |
| Views/NewSearchSheet.swift:538 | Merken-Knopf `44 × 44` | `@ScaledMetric(relativeTo: .title3)` 44 | Symbol wächst, Tipp-Fläche bleibt ≥ 44 |
| Views/NewQuickSheets.swift:295 | Gewicht −/+ `46 × 46` | `@ScaledMetric(relativeTo: .title3)` 46 | Symbol im Kreis wächst mit |
| Views/NewEntrySheet.swift:71 | Symbol je Zeile `.frame(width: 36)` | `@ScaledMetric(relativeTo: .title2)` 36 | Symbol `.title2` neben Text |
| Views/NewProfileView.swift:209 | Symbol je Zeile `.frame(width: 28)` | `@ScaledMetric(relativeTo: .body)` 28 | Symbol `.body` neben Text |
| Views/NewPersonalDataView.swift:159 | Symbol je Zeile `.frame(width: 28)` | `@ScaledMetric(relativeTo: .body)` 28 | Symbol neben Text |
| Views/NewTodayView.swift:132 | Leer-Karte Symbol `44 × 44` | `@ScaledMetric(relativeTo: .title2)` 44 | Symbol `.title2` ragte aus dem Kästchen |
| Views/NewTodayView.swift:90 | Schließen „x“ (abgelaufene Fotos) `32 × 32` | `44 × 44` | Tipp-Fläche mindestens 44 pt |
| Views/NewTodayView.swift:398 | Schließen „x“ (wartendes Foto) `32 × 32` | `44 × 44` | Tipp-Fläche mindestens 44 pt |
| Views/NewBarcodeFlowView.swift:446 | Mengen-Knöpfe `minHeight: 40` | `minHeight: 44` | Tipp-Fläche mindestens 44 pt |
| Views/NewBarcodeFlowView.swift:382 | drei Nährwert-Kacheln ohne Grenze | `.dynamicTypeSize(...accessibility2)` | drei Spalten nebeneinander, Zahlen sonst abgeschnitten (wie D113) |
| Views/NewMealSummaryHeader.swift:56 | drei Nährwert-Spalten ohne Grenze | `.dynamicTypeSize(...accessibility2)` | wie oben |
| Views/NewMealSummaryHeader.swift:71 | Titel `lineLimit(1)` ohne Verkleinern | `+ .minimumScaleFactor(0.7)` | „Kohlenhydrate“ wurde mit „…“ abgeschnitten; wie Kacheln auf Heute |

## Nicht geändert

- Views/NewProgressView.swift (Paket D72 offen, nur genannt): :163 Gewichts-Diagramm `height: 140`, :373 Wochen-Diagramm
  `height: 160` (Diagramme, Beschriftung skaliert innen; bei Bedarf in D72 mit ScaledMetric), :405 Leer-Symbol `44 × 44` mit
  `.title2` (gleicher Fall wie NewTodayView:132 → ScaledMetric empfohlen), :286 Balken `height: 6`, :329 Farbpunkt 8.
  NewProgressSummary.swift: keine festen Größen (nur Rechnung).
- NewTodayView: Wochenleiste Tageskreise `36 × 36` (schon Obergrenze `xxxLarge`), Kalorienring `84`, Makro-Ringe `28`,
  Fotos `56 × 56`, Farbpunkte – rein dekorativ bzw. Bild, kein Text darin. Makro-Kacheln `lineLimit(1)`: bei größter Schrift
  untereinander (D158).
- NewTodayPages: schon D113 (Höhe ScaledMetric, Obergrenze accessibility1); Minus-Symbol `width: 24` im Knopf mit eigener Höhe.
- NewQuickSheets: Gespeichert-Ringe `150 × 150` mit Symbol `size: 52`, kein Text darin. Trainingsart-Knöpfe nur `minWidth`/`minHeight`.
- NewBarcodeFlowView: Kamera-Fläche `height: 300` (Kamerabild, kein Text), Ersatz-Hinweis nur `minHeight`.
- NewRingsExplainedView `32 × 32`, NewNutritionGoalsSection `32 × 32`: dekorative Ringe neben Text, nichts abgeschnitten.
- NewDaySheet Fortschrittsbalken `height: 8`: dekorativ.
- NewSearchSheet `minHeight: 44` (Zeilen): bereits richtig.
