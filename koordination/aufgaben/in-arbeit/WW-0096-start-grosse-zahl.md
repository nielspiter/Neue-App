# WW-0096 Wiederwert: Start mit einer großen Zahl „liegen bereit“ (Soll Fassung 3, Fahrplan „Neues Aussehen“)

| Feld | Inhalt |
| --- | --- |
| Ziel | Oben im Stapel groß die Summe der selbst bestätigten Preise unverkaufter Teile („135 € liegen bereit“), darunter die antippbaren Zahl-Filter (WW-0079). Nur bestätigte Preise, kein Marktwert (Messlatte Nr. 37). |
| Abnahmekriterien | Tests; nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Texte DE + EN; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | Zweig `claude/konto1-ww-0096` (auf WW-0079 aufgebaut); `docs/branche/zugang2/Wiederwert-soll-vermittler.html`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | WW-0079 (PR erst nach dessen Zusammenführen) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~23:30 UTC); Wiederwert-Strang |
| Ergebnis | PR 331 (https://github.com/nielspiter/Neue-App/pull/331), Zweig claude/konto1-ww-0096, Opus. Wegwerf-Lauf 47951063166 grün, 567 Tests, 0 Fehler; neu WW0096BigNumberTests (2). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 07.12.2026 ~23:30 UTC (Auftrag Koordinator: Pakete aus Fahrplan und Soll ableiten).
