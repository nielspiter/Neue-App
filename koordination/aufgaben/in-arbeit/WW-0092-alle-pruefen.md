# WW-0092 Wiederwert: Stapel „Alle prüfen“ (Voller Umfang DE, Fahrplan 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Im Stapel ein Ablauf „Alle prüfen“: die Teile mit offenen Angaben nacheinander, je Teil nur die unsicheren Angaben (Marke, Größe, Material, Zustand) mit Ja/Ändern, dann automatisch das nächste; am Ende Zusammenfassung. Nutzt `Selling.factsToConfirm`/`confirmedFacts`, keine zweite Wahrheit. „Alle inserieren“ gehört zu WW-0082. |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Nutzerdaten nur lokal. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Fahrplan To-do „Stapel: „Alle prüfen“, „Alle inserieren““. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | nach WW-0079 (Stapel-Kopf geändert, sonst Konflikte in StackView) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~23:25 UTC, Einstieg nur über „Mehr“, daher ohne Konflikt mit WW-0079); Wiederwert-Strang |
| Ergebnis | PR 320 (https://github.com/nielspiter/Neue-App/pull/320), Zweig claude/konto1-ww-0092, Opus. Wegwerf-Lauf 47945941136 grün, 539 Tests, 0 Fehler; neu WW0092AllCheckTests (5). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 07.12.2026 ~23:20 UTC (Auftrag Koordinator: Pakete aus Fahrplan und Soll ableiten).
