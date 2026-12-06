# GP-0011 GainPlate: Hilfe-Artikel der neuen Oberfläche kürzen (D184)

| Feld | Inhalt |
| --- | --- |
| Ziel | Jeder Hilfe-Artikel der neuen Oberfläche (ns.help3.*) hat höchstens 4 kurze Sätze, auf Deutsch und Englisch. |
| Abnahmekriterien | Alle ns.help3.*-Texte DE+EN ≤ 4 Sätze, Sinn unverändert; `scripts/check_strings.py` grün; Test, der die Satzzahl prüft; Liste der gekürzten Schlüssel im PR. Nur eigene Dateien der App, Kern nicht ändern; CI grün. |
| Eingaben | Text-Dateien der App (Localizable / T()), Hilfe-Quellen in `Apps/GainPlate/Sources/`. Aufgabenzeile in `Apps/GainPlate/AUFGABEN.md` auf `claude/project-thread-rszyxa`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:45 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/62 (an rszyxa, Kopf ce168657, CI grün: „Executed 1053 tests, with 1 test skipped and 0 failures“). Gekürzt (DE+EN, Sinn gleich): `ns.help3.map.body` 6→4 Sätze, `ns.help3.diary.body` 5→4; alle anderen `ns.help3.*` hatten schon ≤ 4. Schutz-Text `ns.help3.protection.body` unverändert (Hilfe-Adressen, kein Ersatz für ärztliche Begleitung). Test `Z2CoverageHelpLengthTests` prüft ≤ 4 Sätze je `ns.help3.*` in DE und EN. **Befund:** im PR-Lauf schlugen zuerst 2 Kauf-Tests fehl (`qa/StoreTests/StoreFlowTests.swift`: `testPricesAndTrialAreShown`, `testPurchaseRestoreAndExpiry`), nach Wiederholung derselbe Commit grün – vermutlich wackeliger Test, nicht untersucht (hat mit Hilfe-Texten nichts zu tun). |

Angelegt von Zugang 1 am 6.12.2026 04:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-gp-0011`, Pull Request nach `claude/project-thread-rszyxa`; Zusammenführen macht Zugang 1. Im PR die Aufgabennummer nennen und in AUFGABEN.md abhaken.

Zusammengeführt von Zugang 1 nach rszyxa, 6.12. 05:04 UTC.
