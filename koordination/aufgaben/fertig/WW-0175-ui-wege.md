# WW-0175 Wiederwert: UI-Rundgänge für Erststart, Häkchen-Tafel und Übergabe

| Feld | Inhalt |
| --- | --- |
| Ziel | Bewertung 02:15 Nr. 3 und 4: UI-Rundgang erweitert um Erststart mit Fragebogen bis zum ersten Ergebnis, drei Teile im Stapel bis zur Häkchen-Tafel (mit dem zweiten Teil als Hauptaufgabe Nr. 33) und Übergabe an eine Börse bis zur Einstell-Hilfe; je Weg eine Zeile „QA-TIPPS <Weg> n/Grenze“ mit fester Grenze (Erststart 8, zweites Teil 4, Tafel 2, Übergabe 2; Herleitung im Kopf von `UITests/HauptwegeUITests.swift`). `-qaReset YES` (nur Debug) für frischen Start je Weg. |
| Abnahmekriterien | Eigenes Schema, normale CI unverändert; nur `Apps/Wiederwert`; Kern unverändert; Nachweis-Lauf mit UI-Ziel nur im Wegwerf-Zweig. |
| Eingaben | Auftrag Steuerung 9.12. 02:34 UTC; Bewertung 02:15 |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | WW-0172 (eingemischt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 09.12.); Wiederwert-Strang |
| Ergebnis | PR 541, Nachweis-Lauf 48218804912 grün: Erststart 7/8, ZweitesTeil 3/4, Tafel 3/3, UebergabeBoerse 2/2 (Messlatte will 1); dazu Vorauswahl in „Teile wählen“; eingemischt (09.12.). Rest (Tafel mit 2 statt 3 Teilen, Beispiel-Ergebnis wird beim Schließen nicht abgelegt) → WW-0176 |

Angelegt von Konto 1 Dauerlauf Wiederwert am 09.12.2026.
