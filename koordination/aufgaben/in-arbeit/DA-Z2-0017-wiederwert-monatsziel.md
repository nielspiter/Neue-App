# DA-Z2-0017 Wiederwert: Geld-Ziel wirklich je Monat

| Feld | Inhalt |
| --- | --- |
| Ziel | Befund aus DA-Z2-0015 (PR 270): Die Frage „Wie viel möchtest du im Monat einnehmen?“ schreibt in das Gesamt-Sparziel `wiederwert.goal`, der Ring in „Einnahmen“ zählt alle Einnahmen. In der neuen Oberfläche Ring/Ziel auf den laufenden Kalendermonat beziehen (Zeitraum-Logik aus DA-Z2-0011/PR 269 nutzen, keine zweite Wahrheit) und Beschriftung „diesen Monat“; alte Oberfläche unverändert. |
| Abnahmekriterien | Nur Apps/Wiederwert; hinter NewSurface.isOn; Tests (Monatswechsel, kein Ziel); Wegwerf-Lauf grün. |
| Eingaben | e4wcma; PR 269 und PR 270 (erst nach deren Zusammenführung bauen) |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | PR 269, PR 270 zusammengeführt |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~00:25 UTC; Zweig claude/konto1-da-z2-0017 auf PR 270 aufgebaut, PR erst nach dessen Zusammenführen); Wiederwert-Strang |
| Ergebnis | PR 346 (https://github.com/nielspiter/Neue-App/pull/346), Zweig claude/konto1-da-z2-0017, Opus. Lauf 47972964408 grün, 609 Tests; nach Einmischen 341/342 Nachweis-Lauf neu. |
