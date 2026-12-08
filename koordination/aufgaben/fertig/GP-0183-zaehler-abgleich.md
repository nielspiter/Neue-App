# GP-0183 GainPlate: Zähler bis zum ersten Wochen-Abgleich (Masterplan Nr. 1, E15)

| Feld | Inhalt |
| --- | --- |
| Ziel | E15: „Ein Zähler bis zum ersten Wochenabgleich“, Fortschritt schlank und motivierend. Karte „Erster Wochen-Abgleich“ auf Fortschritt (Stufe 2): startet mit der ersten Wiegung, zählt die Tage bis `WeeklyCheck.minSpanDays` herunter (Balken aus Tagesstücken), verschwindet, sobald der Abgleich möglich oder schon erledigt ist. Art der Anpassung selbst bleibt F2. |
| Abnahmekriterien | Nur Stufe 2; nie im Schutzfall/zahlenarm; dieselbe Schwelle wie der Abgleich (eine Wahrheit); DE+EN; Tests mit fester Zeit und Zeitzone. |
| Eingaben | `Sources/WeeklyCheck.swift`, `Sources/Views/NewProgressView.swift`, rszyxa |
| Klasse und Modell | S |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 08.12.2026 00:50 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 08.12. 01:31 UTC; PR https://github.com/nielspiter/Neue-App/pull/329 (Zweig `claude/gp-0183-zaehler-abgleich`); CI grün (2115 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 08.12.2026 aus dem Masterplan Nr. 1 (E15).
