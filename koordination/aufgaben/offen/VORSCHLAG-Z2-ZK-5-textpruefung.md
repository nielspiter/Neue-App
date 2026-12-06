# ZK-5 Zutatenklar: Textprüfung „nie ähnlich“ als Test (SOLL F7, F8)

| Feld | Inhalt |
| --- | --- |
| Ziel | Ein Test stellt sicher, dass kein Text der App Stufenwörter des Leitbilds oder Gesundheits-, Giftigkeits- oder Nährwert-Urteile enthält. |
| Abnahmekriterien | `testNoReligiousRulingInTexts` (`Apps/Zutatenklar/Tests/ZutatenklarTests.swift`, Zeile 280) oder ein neuer Test prüft DE + EN zusätzlich auf „mushbooh“, „toxisch“/„toxic“, „giftig“/„poisonous“, „gesund“/„healthy“, „nährwert“/„nutri-score“ (genaue Liste im Paket festlegen, ohne echte Zutatennamen zu treffen); grün auf heutigem Stand oder Fund gemeldet; CI grün. |
| Eingaben | `Apps/Zutatenklar/Tests/ZutatenklarTests.swift`, `Resources/*/Localizable.strings` (nur lesen); SOLL Abschnitt 12 (PR 24); Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | |
| Ergebnis | |

Vorgeschlagen von Zugang 2 am 6.12.2026. Passt für beide Leitbilder (auch Yuka/CodeCheck-Punkteskalen fallen unter F8).
