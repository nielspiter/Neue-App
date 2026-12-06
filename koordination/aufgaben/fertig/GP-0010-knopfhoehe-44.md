# GP-0010 GainPlate: Schnellwahl-Knöpfe mindestens 44 pt (D188)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Schnellwahl-Knöpfe in FoodLookupSection und OwnFoodViews sind auf der neuen Oberfläche mindestens 44 pt hoch (Apple-Richtwert), heute 36. |
| Abnahmekriterien | Höhe ≥ 44 nur hinter dem Schalter der neuen Oberfläche, alte Oberfläche unverändert; Test, der die Mindesthöhe als Konstante prüft, oder Fotolauf-Fall n31 vorbereitet. Nur eigene Dateien der App, Kern nicht ändern; CI grün. |
| Eingaben | `Apps/GainPlate/Sources/` (FoodLookupSection, OwnFoodViews). Aufgabenzeile in `Apps/GainPlate/AUFGABEN.md` auf `claude/project-thread-rszyxa`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:23 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/59 (an rszyxa, CI grün, Kopf 82211529). Neue Konstante `QuickPickMetrics.minHeight = 44` in `OwnFoodViews.swift`; Schnellwahl-Knöpfe (OwnFoodViews) und Mengen-Chip (FoodLookupSection) nutzen sie nur bei `NewSurface.isOn`, alte Oberfläche unverändert (`nil`). Etikett-Scan-Knopf (36) bewusst nicht geändert, keine Schnellwahl. Test `Z2CoverageButtonHeightTests` prüft die Konstante ≥ 44; CI „Executed 1051 tests … 0 failures“, Testname nur über die Summe belegt. Fotolauf-Fall n31 nicht vorbereitet. |

Angelegt von Zugang 1 am 6.12.2026 04:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-gp-0010`, Pull Request nach `claude/project-thread-rszyxa`; Zusammenführen macht Zugang 1. Im PR die Aufgabennummer nennen und in AUFGABEN.md abhaken.

Zusammengeführt von Zugang 1 nach rszyxa, 6.12. 04:42 UTC.
