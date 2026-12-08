# GP-0214 GainPlate: Große Anzeigezahlen wachsen mit der Schriftgröße

| Feld | Inhalt |
| --- | --- |
| Ziel | Prüfung Barrierefreiheit 8.12., Befund 3: sieben feste Schriftgrößen (40/44/60 pt) für die wichtigsten Zahlen der neuen Oberfläche. |
| Umsetzung | `@ScaledMetric(relativeTo: .largeTitle)` in `NewTodayView`, `NewProgressView`, `NewMealSummaryHeader`, `NewBarcodeFlowView`, `NewQuickSheets` (2×), dazu `z2NumberLine(minScale: 0.6)`; sechs D276-Ausnahmen entfernt. Test `Z2Gp0214BigNumbersScaleTests`. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0214-grosse-zahlen` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/443, CI grün (Lauf 48050309806), zusammengeführt 11:43 UTC |
