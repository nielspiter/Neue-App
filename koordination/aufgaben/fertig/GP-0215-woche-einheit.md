# GP-0215 GainPlate: Wochenkarte in der gewählten Energie-Einheit

| Feld | Inhalt |
| --- | --- |
| Ziel | Prüfung Robustheit 8.12., Befund 2: In Stufe 2 mit kJ zeigten Balken und Achse kJ, der Satz „Ø … kcal“ und die gesprochene Tageszeile aber kcal. |
| Umsetzung | `Z2Units.weekAverageText`; `NewProgressSummary.a11yDayLine(…, energy:)`; `NewProgressView` nutzt beides nur mit `Z2Units.isOn()`. Test `Z2Gp0215WeekEnergyUnitTests`. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0215-woche-einheit` (auf GP-0213 aufgebaut) |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/444, CI grün (Lauf 48052468828), zusammengeführt 11:52 UTC (nach `-X theirs` die Änderung an `NewProgressSummary` wieder eingesetzt) |
