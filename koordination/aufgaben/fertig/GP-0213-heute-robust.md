# GP-0213 GainPlate: Heute robuster (Wisch-Seite, Tippflächen, „heute“ gesprochen)

| Feld | Inhalt |
| --- | --- |
| Ziel | Prüfung Robustheit/Barrierefreiheit 8.12. (Befunde 1, 4, 5): Wisch-Seite ins Leere nach Wegfall der 3. Seite; „X“-Knöpfe 32 pt; „heute“ nur über Deckkraft. |
| Umsetzung | `Sources/Z2TodayRobust.swift` (`clampedPage`, `minTap = 44`); `NewTodayPages` `onChange(of: showsThird)`; `NewTodayView` zwei X-Knöpfe mit 44-pt-Rahmen; `NewProgressSummary.a11yDayLine` mit `gp213.week.today`. Test `Z2Gp0213TodayRobustTests`. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0213-heute-robust` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/442, CI grün (Lauf 48050098690), zusammengeführt 11:42 UTC |
