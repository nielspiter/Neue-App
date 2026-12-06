# GP-0012 GainPlate: Tests Profil-Zeilen und Hilfe oben (D185)

| Feld | Inhalt |
| --- | --- |
| Ziel | Tests sichern die Reihenfolge der Profil-Zeilen der neuen Oberfläche (NewProfileRows.order) und den Schutz-Fall „Hilfe oben“ passend zum Hilfe-Text D172. |
| Abnahmekriterien | Neue Testdatei unter `Apps/GainPlate/Tests/` (Name mit Präfix Z2Coverage), prüft Reihenfolge und dass der Hilfe-Text die Zeilen so nennt, wie sie stehen; nur Tests, kein App-Code (Abweichungen als Befund im PR melden). Nur eigene Dateien der App, Kern nicht ändern; CI grün. |
| Eingaben | `NewProfileRows` und Hilfe-Text D172 in `Apps/GainPlate/Sources/`. Aufgabenzeile in `Apps/GainPlate/AUFGABEN.md` auf `claude/project-thread-rszyxa`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:38 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/61 (an rszyxa, Kopf d8036d8e, CI grün: „Executed 1060 tests, with 1 test skipped and 0 failures“). Nur neue Datei `Tests/Z2CoverageProfileRowsTests.swift` (9 Tests): `NewProfileRows.order` fest (angaben … legal, deleteAll zuletzt), Zeilennamen gefüllt/eindeutig, Normalfall behält Reihenfolge, im Schutz-Fall „Hilfe“ zuerst und genau einmal; Hilfe-Text D172 (`ns.help3.protection.where`/`.body`) wird robust gegen die Kürzung aus GP-0011 geprüft (Namen über `T()`, DE+EN; „Profil“ vor „Hilfe“; „oben“/„top“; jede genannte Zeile existiert). Befund: keine Abweichung; ungeprüft nur der „Heute“-Teil (kein Schlüssel für den Tab-Namen „Heute“). |

Angelegt von Zugang 1 am 6.12.2026 04:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-gp-0012`, Pull Request nach `claude/project-thread-rszyxa`; Zusammenführen macht Zugang 1. Im PR die Aufgabennummer nennen und in AUFGABEN.md abhaken.

Zusammengeführt von Zugang 1 nach rszyxa, 6.12. 04:42 UTC.
