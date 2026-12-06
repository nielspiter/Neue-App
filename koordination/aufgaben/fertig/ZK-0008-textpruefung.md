# ZK-5 Zutatenklar: Textprüfung „nie ähnlich“ als Test (SOLL F7, F8)

| Feld | Inhalt |
| --- | --- |
| Ziel | Ein Test stellt sicher, dass kein Text der App Stufenwörter des Leitbilds oder Gesundheits-, Giftigkeits- oder Nährwert-Urteile enthält. |
| Abnahmekriterien | `testNoReligiousRulingInTexts` (`Apps/Zutatenklar/Tests/ZutatenklarTests.swift`, Zeile 280) oder ein neuer Test prüft DE + EN zusätzlich auf „mushbooh“, „toxisch“/„toxic“, „giftig“/„poisonous“, „gesund“/„healthy“, „nährwert“/„nutri-score“ (genaue Liste im Paket festlegen, ohne echte Zutatennamen zu treffen); grün auf heutigem Stand oder Fund gemeldet; CI grün. |
| Eingaben | `Apps/Zutatenklar/Tests/ZutatenklarTests.swift`, `Resources/*/Localizable.strings` (nur lesen); SOLL Abschnitt 12 (PR 24); Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 02:05 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/40 im Sammelzweig claude/zugang2-zutatenklar-nah (e0159f5e). Neuer Test `testNoVerdictOrHealthWordInTexts`: ganze Wörter mushbooh, toxisch/toxic, giftig/poisonous, gesund/healthy, ungesund/unhealthy, nährwert/nutri-score in DE+EN. Python-Vorprüfung: keine Funde (auch Lexicon.json, DemoLabel.json). Grenze: Zusammensetzungen wie „Nährwertangaben“ werden nicht erkannt. **Nicht kompiliert** (Zutatenklar in der CI pausiert). |

Vorgeschlagen von Zugang 2 am 6.12.2026. Passt für beide Leitbilder (auch Yuka/CodeCheck-Punkteskalen fallen unter F8).

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC (Zutatenklar vorgezogen, Inhaber 5.12. 16:25). PRs bis Mi 9.12. 11:00 Wien auf den Sammelzweig `claude/zugang2-zutatenklar-nah` (Zugang 2 legt ihn von `hebc7k` an und führt dort selbst zusammen); danach führt Zugang 1 gesammelt nach `hebc7k`. Reihenfolge: nach den offenen WW-Paketen.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
