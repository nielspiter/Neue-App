# GP-0014 GainPlate: UI-Rundgang vorbereiten (D150)

| Feld | Inhalt |
| --- | --- |
| Ziel | Der UI-Rundgang (Schema GainPlateUITests) ist so vorbereitet, dass er in einem Lauf ohne Mac in der CI oder einmal auf Niels' Mac starten kann; Anleitung, wie Zugang 1 ihn auslöst. |
| Abnahmekriterien | Liste, welche UI-Tests es gibt und was sie prüfen; Schema und `project.yml` laufen lassen sich durch einen Weg wie `screenshots.yml` (nur vorschlagen, Workflow-Datei als Entwurf unter `Apps/GainPlate/docs/ui-rundgang.md`, keine Workflow-Datei im Repo ändern); nur Doku. Kern (`Packages/PhotoCore`) nicht ändern. |
| Eingaben | `Apps/GainPlate/UITests/`, `Apps/GainPlate/project.yml`, `.github/workflows/screenshots.yml` (nur lesen). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:37 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/74 (an rszyxa, Kopf a4e86c83), nur neue Datei `Apps/GainPlate/docs/ui-rundgang.md`: Liste der 8 UI-Tests in `UITests/NewSurfaceTourUITests.swift` (3 prüfen echt, 5 mit `XCTSkip`, erwartet 3 bestanden/5 übersprungen); Schema `GainPlateUITests` ist nicht im Schema `GainPlate`, wurde in der CI also nie übersetzt; Workflow-Entwurf (nur `workflow_dispatch`, ein Mac-Job, Ergebnis als Download) als Code-Block; Auslösen per `gh workflow run`, Kosten geschätzt ca. 8–17 Mac-Minuten (nicht gemessen). Risiken: erster Lauf kann Übersetzungsfehler zeigen; „Run workflow“-Knopf nur auf dem Standardzweig. Ergänzt `D150-ui-rundgang.md`. Hinweis: Testname `testEintragenBlattHatFuenfWege` prüft sechs Wege (Name veraltet). Übersetzungen-Prüfung grün, nur Doku. |

Angelegt von Zugang 1 am 6.12.2026 04:27 UTC (Vorrat). Eigener Zweig `claude/zugang2-gp-0014`, PR nach `claude/project-thread-rszyxa`. Zusammenführen macht Zugang 1.

Zusammengeführt von Zugang 1 nach rszyxa, 6.12. 04:42 UTC.
