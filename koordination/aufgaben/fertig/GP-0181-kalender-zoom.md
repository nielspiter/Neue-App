# GP-0181 GainPlate: Kalender Woche ↔ Monat ↔ Jahr auf Heute (Masterplan Nr. 1, E11)

| Feld | Inhalt |
| --- | --- |
| Ziel | E11: nicht nur eine Woche; hin und her bewegen und zoomen Woche, Monat, Jahr; ganzer Kalender leicht einblenden. Stufe 2: Wochenleiste folgt dem gewählten Tag und blättert per Wischen (VoiceOver: einstellbar) wochenweise; Kalender-Knopf im Kopf öffnet Blatt mit Woche/Monat/Jahr, Tage mit Einträgen als ruhiger Punkt, Antippen wählt den Tag, Monat im Jahr öffnet den Monat. |
| Abnahmekriterien | Nur Stufe 2 über `SurfaceStyle.isStage2`; nie in die Zukunft; keine Wertung, keine Ziele (gleich im Schutzfall); Bewegung nur über `Z2Motion` (D283); Werte nur aus `SurfaceStyle` (D276); DE+EN; Tests mit fester Zeit und Zeitzone. |
| Eingaben | `Sources/Views/NewTodayView.swift`, `Sources/Z2MonthDots.swift`, `Sources/NewTodaySummary.swift` (`NewTodayWeek`), rszyxa |
| Klasse und Modell | M |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 08.12.2026 00:20 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 08.12. 01:12 UTC; PR https://github.com/nielspiter/Neue-App/pull/327 (Zweig `claude/gp-0181-kalender-zoom`); CI grün (2100 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 08.12.2026 aus dem Masterplan Nr. 1 (Neubau E11).
