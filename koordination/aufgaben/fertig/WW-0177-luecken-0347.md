# WW-0177 Wiederwert: Lücken der Bewertung 03:47

| Feld | Inhalt |
| --- | --- |
| Ziel | Aus `docs/branche/zugang2/Wiederwert-messlatte-2026-12-09-0347.md`: Nr. 1 Häkchen-Tafel wählt nichts vor, was über „Ist online? Ja“ schon bei der Börse online ist (`ClosetItem.isAlreadyOn`, auf der ganzen Tafel); Nr. 4 `-qaReset` löscht auch Schlüsselbund-Einträge der App und lädt Abzeichen erst danach; Nr. 6 Doku (SOLL-Kopf, §11 mit Simulator-Messung, APP.md). |
| Abnahmekriterien | Tests `WW0177TafelSchonDaTests`; nur `Apps/Wiederwert`; Kern und CI unverändert. |
| Eingaben | Bewertung 03:47 |
| Klasse und Modell | S (Opus); eingemischt (09.12.) |
| Abhängigkeiten | keine (von e4wcma); eingemischt (09.12.) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 09.12.); Wiederwert-Strang |
| Ergebnis | PR 546, Nachweis-Lauf 48225539007 grün (mit 0176, TEST SUCCEEDED, 4 UI-Wege grün); eingemischt (09.12.) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 09.12.2026.
