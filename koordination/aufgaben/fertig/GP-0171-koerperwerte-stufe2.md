# GP-0171 GainPlate: Körperwerte (Taille, Körperfett) auf „Fortschritt“ der Stufe 2

| Feld | Inhalt |
| --- | --- |
| Ziel | Körperfett und Körpermaße (gebaut 29.11., `BodyFatCard`, `MeasuresCard`) haben in der neuen Oberfläche keinen Weg mehr (nur alte `ProgressScreen`, Bereich „Körper“). Stufe 2 bekommt auf „Fortschritt“ eine ruhige Karte „Körper“ mit letzter Taille (Veränderung seit erster Messung) und letztem Körperfett mit Messweg; „Alle Körperwerte“ öffnet den vorhandenen Bereich „Körper“ (`ProgressArea.body`). Grundlage: Regel „keine Funktion fällt weg“, SOLL Zeile 12, Empfehlung `docs/branche/zugang2/GainPlate-fortschritt-koerperfett.md` Abschnitt 5 (Taille als Nebenmaßstab, Körperfett optional, Schutzmodus ohne Zahlen). |
| Abnahmekriterien | Nur Stufe 2 über `SurfaceStyle.isStage2(defaults:)`; Stufe 1 unverändert; im Schutzfall und zahlenarm keine Taillen- und Körperfettzahl und keine Veränderung (nur Weg zum Eintragen); DE+EN, check_strings grün; Kern, Bezahlseite, Estimate.swift unberührt; Werte nur aus `SurfaceStyle` (D276); Tests mit festem Zeitpunkt. |
| Eingaben | `Sources/Views/NewProgressView.swift`, `Sources/BodyData.swift`, `Sources/Views/ProgressAreas.swift` (`ProgressArea.body`), rszyxa |
| Klasse und Modell | S |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 07.12.2026 22:55 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 07.12. 23:13 UTC; PR https://github.com/nielspiter/Neue-App/pull/309 (Zweig `claude/gp-0171-koerperwerte`), 7 Tests `Z2Gp0171BodyValuesTests`; CI grün (PR-Lauf 2066 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 07.12.2026 aus SOLL/AUFGABEN (Befund bei GP-0168: Körperwerte ohne Weg in der neuen Oberfläche). Zweig `claude/gp-0171-koerperwerte`, PR nach `claude/project-thread-rszyxa`.
