# GP-0011 GainPlate: Hilfe-Artikel der neuen Oberfläche kürzen (D184)

| Feld | Inhalt |
| --- | --- |
| Ziel | Jeder Hilfe-Artikel der neuen Oberfläche (ns.help3.*) hat höchstens 4 kurze Sätze, auf Deutsch und Englisch. |
| Abnahmekriterien | Alle ns.help3.*-Texte DE+EN ≤ 4 Sätze, Sinn unverändert; `scripts/check_strings.py` grün; Test, der die Satzzahl prüft; Liste der gekürzten Schlüssel im PR. Nur eigene Dateien der App, Kern nicht ändern; CI grün. |
| Eingaben | Text-Dateien der App (Localizable / T()), Hilfe-Quellen in `Apps/GainPlate/Sources/`. Aufgabenzeile in `Apps/GainPlate/AUFGABEN.md` auf `claude/project-thread-rszyxa`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2, seit 6.12.2026 04:16 UTC |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 04:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-gp-0011`, Pull Request nach `claude/project-thread-rszyxa`; Zusammenführen macht Zugang 1. Im PR die Aufgabennummer nennen und in AUFGABEN.md abhaken.
