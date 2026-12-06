# DA-0017 Habgut: Tests für Logik ohne Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Jede Logik-Datei von Habgut in `Apps/Habgut/Sources/` (ohne `View` im Namen) hat mindestens einen Test. |
| Abnahmekriterien | Liste der Dateien ohne Test im PR; nur neue Testdateien `Apps/Habgut/Tests/Z2Coverage*Tests.swift`; keine bestehende Datei ändern; Befunde nur als Liste. Kern nicht ändern. |
| Eingaben | Sammelzweig `claude/zugang2-habgut-nah`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 05:16 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/88 (an `claude/zugang2-habgut-nah`, nur neue Datei `Apps/Habgut/Tests/Z2CoverageLogicTests.swift`; Übersetzungen grün; Habgut pausiert: **nicht kompiliert**). Vorher ohne Test, jetzt abgedeckt: L10n.swift, Recipe.swift (Rezept, Bezahlseite, Abzeichen, Fragebogen, scanConfig, Household, Achievements.evaluate), Lock.swift (ohne Face-ID). Ohne Test: HabgutApp.swift (nur Einstieg/Ansicht), Face-ID-Teil von Lock.swift (Systemdienst). Befunde: `Valuables.isValuable` nutzt `unitHigh` nicht; `Household.adopt` liest Antwort „area“, die der Fragebogen nicht stellt; `AppRecipe.context(answers:)` ignoriert Antworten entgegen Kommentar; `AppLock.authenticate()` gibt ohne Gerätecode `true` zurück (Sperre schützt dann nichts); „seedDemo“ wird im Produktivcode aus UserDefaults gelesen; Abzeichen „checked“/„exported“ nicht in `evaluate`. Risiko: erster Build kann Kleinigkeiten zeigen. |

Angelegt von Zugang 1 am 6.12.2026 04:45 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0017`, PR in den Sammelzweig `claude/zugang2-habgut-nah`; erst nehmen, wenn keine GP-, WW- oder ZK-Pakete frei sind. Zusammenführen macht Zugang 1.

Zusammengeführt von Zugang 1, 6.12. 05:25 UTC.
