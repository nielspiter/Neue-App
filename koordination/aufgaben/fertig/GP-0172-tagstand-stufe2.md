# GP-0172 GainPlate: Erfassungsstand vergangener Tage in der neuen Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | „Vollständig / unvollständig / nichts gegessen“ (`DayStatusSheet`, früher Fastentag; zählt für den Wochen-Abgleich) war nur im Tagebuch-Reiter erreichbar, der in der neuen Oberfläche aus ist (Befund GP-0168, Vorschlag 3). Stufe 2: an vergangenen Tagen (Wochenleiste) eine ruhige Zeile „Erfassungsstand: …“ unter der Liste, öffnet das vorhandene Blatt. |
| Abnahmekriterien | Nur Stufe 2 über `SurfaceStyle.isStage2`; nie heute/Zukunft (Kaskade: nur bei Bedarf); Regeln des Blatts unverändert (Schutzfall ohne „nichts gegessen“); DE+EN; Werte nur aus `SurfaceStyle`; Tests mit festem Zeitpunkt und fester Zeitzone. |
| Eingaben | `Sources/Views/NewTodayView.swift`, `Sources/Views/BookingViews.swift` (`DayStatusSheet`), `Sources/Booking.swift` (`DayStatusRules`), rszyxa |
| Klasse und Modell | S |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 07.12.2026 23:10 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 08.12. 00:37 UTC; PR https://github.com/nielspiter/Neue-App/pull/310 (Zweig `claude/gp-0172-tagstand`), 4 Tests `Z2Gp0172DayStatusTests`; CI grün (2065 Tests, 0 Fehler), danach rszyxa eingemischt (Textkonflikt), Lauf neu; Push-Lauf grün (2083 Tests, 0 Fehler); nach Einmischen GP-0175 beide Läufe grün (2090 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 07.12.2026 (Befund aus GP-0168). Zweig `claude/gp-0172-tagstand`, PR nach `claude/project-thread-rszyxa`.
