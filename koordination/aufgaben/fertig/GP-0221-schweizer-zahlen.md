# GP-0221 GainPlate: Schweizer Tausendertrenner beim Umrechnen in kJ

| Feld | Inhalt |
| --- | --- |
| Ziel | Prüfung Robustheit Kernpfade 8.12., Befund 2: `de_CH` + kJ → „2’450 kcal“ wurde „2’1’883 kJ“. |
| Umsetzung | `Units`-Zahlenmuster und `Units.parse` kennen ’ und ' als Tausendertrenner. Test `Z2Gp0221SwissGroupingTests`. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0221-schweizer-zahlen` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/457, CI grün (Lauf 48068563022), zusammengeführt 13:54 UTC (nach dem Belegfoto-Lauf, ändert keinen Belegbildschirm) |
