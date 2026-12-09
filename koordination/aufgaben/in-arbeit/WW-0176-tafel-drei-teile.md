# WW-0176 Wiederwert: Tafel-Rundgang mit drei abgelegten Teilen

| Feld | Inhalt |
| --- | --- |
| Ziel | Im UI-Rundgang `testDreiTeileZweitesTeilUndTafel` bot die Tafel 2 statt 3 Teile an. Ursache (kein App-Fehler): Ein Beispiel-Ergebnis (ohne Vermittler, `isDemo`) legt die App beim Schließen bewusst nicht ab. Teil 3 geht jetzt auch über „Inserat weitergeben“, die Börsen-Einrichtung beim dritten Teil wird übernommen; Prüfung „Weiter (3)“. |
| Abnahmekriterien | Nur `Apps/Wiederwert/UITests`; App, Kern und CI unverändert; Nachweis-Lauf mit UI-Ziel grün. |
| Eingaben | PR 541 |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | WW-0175 (eingemischt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 09.12.); Wiederwert-Strang |
| Ergebnis | Zweig `claude/konto1-ww-0176`; Nachweis-Lauf nach dem Fotolauf |

Angelegt von Konto 1 Dauerlauf Wiederwert am 09.12.2026.
